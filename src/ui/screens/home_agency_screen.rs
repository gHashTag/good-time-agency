// Good Time Agency home — the agency landing.
//
// The bot is built around leisure, events and community: quests, the events
// calendar, secret events, personal bookings and the agency profile.
// The legacy product screens stay reachable by their routes but are no longer
// part of the main user experience.

use crate::ui::api::context::api_base_url;
use crate::ui::api::http::fetch_text_full;
use crate::ui::assets::logo;

/// Три языка для строк главной (RU/EN/HE).
fn l3(
    lang: crate::trios::core::Lang,
    ru: &'static str,
    en: &'static str,
    he: &'static str,
) -> &'static str {
    match lang {
        crate::trios::core::Lang::Russian => ru,
        crate::trios::core::Lang::Hebrew => he,
        _ => en,
    }
}
use crate::ui::components::bottom_nav::BottomNav;
use crate::ui::components::skeleton::{Skeleton, SkeletonShape};
use crate::ui::lang::localized;
use crate::ui::routes::Route;
use crate::ui::telegram::use_telegram_init_data;
use chrono::{DateTime, FixedOffset, Utc};
use dioxus::prelude::*;

#[derive(Clone, PartialEq)]
struct HomeEvent {
    id: String,
    title: String,
    starts_label: String,
    sort_ts: i64,
    is_secret: bool,
}

fn bangkok_offset() -> FixedOffset {
    FixedOffset::east_opt(7 * 3600)
        .unwrap_or_else(|| FixedOffset::east_opt(0).unwrap_or_else(|| FixedOffset::east(0)))
}

fn event_from_value(v: &serde_json::Value, offset: FixedOffset) -> Option<HomeEvent> {
    let id = v.get("id")?.as_str()?.to_string();
    let title = v
        .get("title")
        .and_then(|x| x.as_str())
        .unwrap_or("")
        .trim()
        .to_string();
    if title.is_empty() {
        return None;
    }
    let raw = v.get("starts_at").and_then(|x| x.as_str()).unwrap_or("");
    let start = DateTime::parse_from_rfc3339(raw).ok();
    let sort_ts = start
        .map(|s| s.with_timezone(&Utc).timestamp())
        .unwrap_or(i64::MAX);
    let starts_label = start
        .map(|s| s.with_timezone(&offset).format("%d.%m · %H:%M").to_string())
        .unwrap_or_default();
    let is_secret = v
        .get("is_secret")
        .and_then(|x| x.as_bool())
        .unwrap_or(false);
    Some(HomeEvent {
        id,
        title,
        starts_label,
        sort_ts,
        is_secret,
    })
}

#[component]
pub fn AgencyHomeScreen() -> Element {
    let _init = use_telegram_init_data();
    let lang = crate::ui::lang::current_lang();

    let mut events: Signal<Vec<HomeEvent>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut failed = use_signal(|| false);
    let mut reload = use_signal(|| 0u32);
    let mut logo_taps = use_signal(|| 0u32);
    let nav = use_navigator();

    let quests_label = l3(lang, "Квесты", "Quests", "קווסטים");
    let quests_desc = l3(
        lang,
        "Приключения и маршруты по острову: квадры, тайные пляжи, охота за сокровищами",
        "Island adventures and routes: quads, secret beaches, treasure hunts",
        "הרפתקאות ומסלולים באי: טרקטורונים, חופים סודיים וציד אוצרות",
    );
    let calendar_label = l3(
        lang,
        "Календарь мероприятий",
        "Events calendar",
        "לוח אירועים",
    );
    let calendar_desc = l3(
        lang,
        "Встречи и ивенты в Woody Weedpecker и на других площадках",
        "Meetings and events at Woody Weedpecker and other venues",
        "מפגשים ואירועים ב-Woody Weedpecker ובמקומות נוספים",
    );
    let secret_label = l3(
        lang,
        "Секретные мероприятия",
        "Secret events",
        "אירועים סודיים",
    );
    let secret_desc = l3(
        lang,
        "Закрытые вечеринки на виллах — только для участников бота, подтверждение организатором",
        "Closed villa parties — bot members only, confirmed by the organizer",
        "מסיבות וילה סגורות — לחברי הבוט בלבד, באישור המארגן",
    );
    let bookings_label = l3(lang, "Мои бронирования", "My bookings", "ההזמנות שלי");
    let bookings_desc = l3(
        lang,
        "Ваши записи на квесты и мероприятия в одном месте",
        "Your quest and event bookings in one place",
        "כל ההזמנות שלך לקווסטים ואירועים במקום אחד",
    );
    let about_label = l3(lang, "Об агентстве", "About the agency", "על הסוכנות");
    let about_desc = l3(
        lang,
        "Кто мы, как работаем и как связаться",
        "Who we are, how we work and how to reach us",
        "מי אנחנו, איך זה עובד ואיך ליצור קשר",
    );
    let subtitle = l3(
        lang,
        "Доступ к приключениям, интересным людям и необычным мероприятиям на острове Панган",
        "Access to adventures, interesting people and unusual events on Koh Phangan",
        "גישה להרפתקאות, אנשים מעניינים ואירועים בלתי נשכחים באי קו פה נגן",
    );
    let upcoming_title = l3(
        lang,
        "Ближайшие события",
        "Upcoming events",
        "אירועים קרובים",
    );
    let soon_empty = l3(
        lang,
        "Анонсы скоро появятся — следите за календарём",
        "Announcements are coming soon — watch the calendar",
        "הכרזות בקרוב — עקבו אחר לוח האירועים",
    );
    let all_events = l3(lang, "Все события →", "All events →", "כל האירועים →");
    let secret_badge = l3(lang, "Секретное", "Secret", "סודי");
    let support_label = l3(lang, "💬 Связаться с нами", "💬 Contact us", "💬 צור קשר");
    let footer_line = l3(
        lang,
        "Good Time Agency · Панган, Таиланд",
        "Good Time Agency · Koh Phangan, Thailand",
        "Good Time Agency · קו פה נגן, תאילנד",
    );

    use_effect(move || {
        let _ = reload.read(); // re-run on retry button
        spawn(async move {
            let from = Utc::now() - chrono::Duration::hours(2);
            let to = from + chrono::Duration::days(60);
            // rfc3339 timestamps end in "+00:00"; a raw "+" inside a query
            // string is decoded as a space by the server (form encoding), so
            // parse_iso_timestamp rejects it with HTTP 400. Percent-encode.
            let url = format!(
                "{}/api/events?from={}&to={}",
                api_base_url(),
                urlencoding::encode(&from.to_rfc3339()),
                urlencoding::encode(&to.to_rfc3339())
            );
            match fetch_text_full(&url).await {
                Ok((status, body)) if (200..300).contains(&status) => {
                    let parsed: serde_json::Value = serde_json::from_str(&body).unwrap_or_default();
                    let offset = bangkok_offset();
                    let mut rows: Vec<HomeEvent> = parsed
                        .get("events")
                        .and_then(|v| v.as_array())
                        .map(|arr| {
                            arr.iter()
                                .filter_map(|v| event_from_value(v, offset))
                                .collect()
                        })
                        .unwrap_or_default();
                    rows.sort_by_key(|e| e.sort_ts);
                    let now_ts = Utc::now().timestamp();
                    let upcoming: Vec<HomeEvent> = rows
                        .iter()
                        .filter(|e| e.sort_ts >= now_ts)
                        .take(3)
                        .cloned()
                        .collect();
                    let chosen = if upcoming.is_empty() {
                        rows.into_iter().take(3).collect()
                    } else {
                        upcoming
                    };
                    events.set(chosen);
                    failed.set(false);
                }
                Ok(_) => failed.set(true),
                Err(_) => failed.set(true),
            }
            loading.set(false);
        });
    });

    let on_logo_tap = move |_| {
        let next = *logo_taps.read() + 1;
        if next >= 5 {
            logo_taps.set(0);
            nav.push(Route::Admin {});
        } else {
            logo_taps.set(next);
        }
    };

    let event_list = events.read().clone();
    let has_events = !event_list.is_empty();

    rsx! {
        div { class: "home-agency-scope", style: "padding:16px 16px 96px 16px; max-width: 640px; margin: 0 auto;",
            img {
                src: "{logo::MAIN}",
                alt: "Good Time Agency",
                onclick: on_logo_tap,
                style: "display:block;height:96px;width:auto;max-width:70%;margin:6px auto 10px auto;cursor:pointer;",
            }
            h1 { style: "font-size:24px;font-weight:800;color:#16a34a;text-align:center;letter-spacing:2px;margin:0 0 8px 0;",
                "GOOD TIME AGENCY"
            }
            p { style: "font-size:13px;color:var(--text2);text-align:center;margin:0 0 18px 0;line-height:1.6;",
                "{subtitle}"
            }

            // Карточки — геометрия один-в-один с GIVEL PHUKET (.card/.ico/h4/p/.single)
            div { class: "svc-grid home-grid",
                Link {
                    to: Route::Quests {},
                    class: "card c-ink svc-tap",
                    span { class: "serif-mark", "I" }
                    div { class: "ico", "{l3(lang, \"маршруты\", \"routes\", \"מסלולים\")}" }
                    h4 { "{quests_label}" }
                    p { "{quests_desc}" }
                    span { class: "single", "{l3(lang, \"Открыть\", \"Open\", \"פתח\")} →" }
                }
                Link {
                    to: Route::Calendar {},
                    class: "card svc-tap",
                    span { class: "serif-mark", "II" }
                    div { class: "ico", "{l3(lang, \"события\", \"events\", \"אירועים\")}" }
                    h4 { "{calendar_label}" }
                    p { "{calendar_desc}" }
                    span { class: "single", "{l3(lang, \"Открыть\", \"Open\", \"פתח\")} →" }
                }
                Link {
                    to: Route::SecretEvents {},
                    class: "card svc-tap",
                    span { class: "serif-mark", "III" }
                    div { class: "ico", "{l3(lang, \"закрытые\", \"closed\", \"סגורים\")}" }
                    h4 { "{secret_label}" }
                    p { "{secret_desc}" }
                    span { class: "single", "{l3(lang, \"Открыть\", \"Open\", \"פתח\")} →" }
                }
                Link {
                    to: Route::MyBookings {},
                    class: "card svc-tap",
                    span { class: "serif-mark", "IV" }
                    div { class: "ico", "{l3(lang, \"брони\", \"bookings\", \"הזמנות\")}" }
                    h4 { "{bookings_label}" }
                    p { "{bookings_desc}" }
                    span { class: "single", "{l3(lang, \"Открыть\", \"Open\", \"פתח\")} →" }
                }
                Link {
                    to: Route::AboutAgency {},
                    class: "card c-ink svc-tap",
                    span { class: "serif-mark", "V" }
                    div { class: "ico", "{l3(lang, \"агентство\", \"agency\", \"סוכנות\")}" }
                    h4 { "{about_label}" }
                    p { "{about_desc}" }
                    span { class: "single", "{l3(lang, \"Открыть\", \"Open\", \"פתח\")} →" }
                }
            }

            // Партнёр (config/partners.json): AvocadoVPN — реф-ссылка владельца.
            a { class: "home-partner-line",
                href: "https://t.me/avocadovpn_netbot?start=refh62XHcf5",
                target: "_blank",
                rel: "noopener",
                span { class: "hp-icon", "🥑" }
                span { class: "hp-name", "AvocadoVPN.net" }
                span { class: "hp-note",
                    { l3(lang, "VPN · 24 часа бесплатно", "VPN · 24h free", "VPN · 24 שעות בחינם") }
                }
            }

            div { style: "display:flex;align-items:baseline;justify-content:space-between;margin-bottom:10px;",
                h3 { style: "font-size:16px;font-weight:700;color:var(--text);margin:0;", "📅 {upcoming_title}" }
                Link { to: Route::Calendar {}, style: "font-size:12px;color:#16a34a;text-decoration:none;font-weight:600;", "{all_events}" }
            }

            if *loading.read() {
                div { style: "margin-bottom:18px;",
                    Skeleton { shape: SkeletonShape::Rectangle, width: Some("100%".into()), height: Some("64".into()) }
                    div { style: "height:8px;", "" }
                    Skeleton { shape: SkeletonShape::Rectangle, width: Some("100%".into()), height: Some("64".into()) }
                }
            } else if *failed.read() {
                let retry_label =
                    crate::trios::i18n::t(lang, crate::trios::i18n::T_EVENTS_RETRY).to_string();
                div { style: "padding:12px;background:#fee2e2;color:#b91c1c;border-radius:10px;font-size:13px;margin-bottom:18px;display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;",
                    span { "{t(lang, T_HOME_EVENTS_ERROR)}" }
                    button {
                        style: "min-height:44px;min-width:44px;padding:8px 14px;font-size:13px;font-weight:700;background:#b91c1c;color:#fff;border:none;border-radius:8px;cursor:pointer;",
                        "aria-label": "{retry_label}",
                        onclick: move |_| reload.set(reload() + 1),
                        "{retry_label}"
                    }
                }
            } else if !has_events {
                div { style: "padding:14px;background:#f8fafc;border:1px solid var(--border);border-radius:10px;font-size:13px;color:var(--text2);margin-bottom:18px;",
                    "{soon_empty}"
                }
            } else {
                div { style: "margin-bottom:18px;",
                    {
                        event_list.into_iter().map(|ev| {
                            let eid = ev.id.clone();
                            let eid_key = eid.clone();
                            let etitle = ev.title.clone();
                            let elabel = ev.starts_label.clone();
                            let secret = ev.is_secret;
                            rsx! {
                                Link {
                                    key: "{eid_key}",
                                    to: Route::EventDetail { id: eid },
                                    style: "display:flex;align-items:center;justify-content:space-between;gap:10px;background:var(--card);border:1px solid var(--border);border-radius:12px;padding:12px 14px;text-decoration:none;margin-bottom:8px;",
                                    div { style: "min-width:0;",
                                        div { style: "font-size:14px;font-weight:600;color:var(--text);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;", "{etitle}" }
                                        div { style: "font-size:12px;color:var(--text2);margin-top:2px;", "📅 {elabel}" }
                                    }
                                    if secret {
                                        span { style: "font-size: 12px;font-weight:700;color:#b45309;background:#fef3c7;border-radius:999px;padding:3px 8px;white-space:nowrap;", "🔒 {secret_badge}" }
                                    }
                                }
                            }
                        })
                    }
                }
            }

            div { style: "text-align:center;margin-top:6px;",
                a { href: "https://t.me/GoodTimeAgency_bot", target: "_blank",
                    style: "display:inline-block;padding:10px 18px;background:#16a34a;color:#fff;border-radius:10px;font-size:13px;font-weight:700;text-decoration:none;",
                    "{support_label}"
                }
                p { style: "font-size: 12px;color:#94a3b8;margin-top:14px;", "{footer_line}" }
            }
        }
        BottomNav { cart_count: 0 }
    }
}

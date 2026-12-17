// Tours (Туры) — the second tab of the agency Mini App.
//
// Source of truth: Евгений Александров's spec (Telegram, 2026-12-05):
// 12 packages announced, 10 named in the message below, plus the complete
// Day 1-8 itinerary of "Тур 1" (the base week-long route). Everything on
// this screen is transcribed from that message — no invented programs.
//
// CTA opens the bot dialog with a start payload `web_tours_<slug>` so the
// organizer learns which package the user picked; the bot answers with a
// prepared message and pings the admins (see `Command::Start` in
// `src/bot/commands.rs`).

use crate::ui::components::bottom_nav::BottomNav;
use crate::ui::lang::current_lang;
use crate::ui::routes::Route;
use crate::trios::core::Lang;
use dioxus::prelude::*;

/// One named package from Eugene's list.
struct TourPackage {
    /// Payload for the bot CTA: `?start=web_tours_<slug>`.
    slug: &'static str,
    /// Number as printed in the spec ("Тур 1" — the only one with a full
    /// day-by-day program attached).
    num: u8,
    title_ru: &'static str,
    title_en: &'static str,
    days_ru: &'static str,
    days_en: &'static str,
    /// One line of honest positioning: what this package IS. Programs that
    /// Eugene did not spell out say so instead of inventing an itinerary.
    pitch_ru: &'static str,
    pitch_en: &'static str,
    accent: bool,
    /// Cover image (calendar style: full-width band, `contain`, nothing
    /// cropped). URLs are the four real event posters the owner uploaded
    /// — themed covers, not invented art. Swap per package when the
    /// tour-specific photos arrive.
    image: &'static str,
}

const PACKAGES: &[TourPackage] = &[
    TourPackage { slug: "base-5",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/fc9615b7.jpeg", num: 1, title_ru: "Базовый тур 5 дней", title_en: "Base tour · 5 days", days_ru: "5 дней", days_en: "5 days", pitch_ru: "Знакомство с островом за короткий срок: закаты, пляжи, ночной рынок.", pitch_en: "Meet the island in a short window: sunsets, beaches, night market.", accent: false },
    TourPackage { slug: "base-7",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/adfb2b01.webp", num: 2, title_ru: "Базовый тур 7 дней", title_en: "Base tour · 7 days", days_ru: "7 дней", days_en: "7 days", pitch_ru: "Неделя в темпе «Тур 1»: снорклинг, яхта, водопады, храмы, рассветы.", pitch_en: "A week at the pace of Tour 1: snorkeling, yacht, waterfalls, temples, sunrises.", accent: true },
    TourPackage { slug: "base-10",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/fc9615b7.jpeg", num: 3, title_ru: "Базовый тур 10 дней", title_en: "Base tour · 10 days", days_ru: "10 дней", days_en: "10 days", pitch_ru: "Десять дней с свободными днями — успеть и отдохнуть.", pitch_en: "Ten days with free days — see everything and still rest.", accent: false },
    TourPackage { slug: "yoga-5",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/adfb2b01.webp", num: 4, title_ru: "Йога ретрит тур 5 дней", title_en: "Yoga retreat · 5 days", days_ru: "5 дней", days_en: "5 days", pitch_ru: "Практика, водопады и тишина: ретритный ритм вместо вечеринок.", pitch_en: "Practice, waterfalls and quiet: a retreat rhythm instead of parties.", accent: false },
    TourPackage { slug: "yoga-7",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/adfb2b01.webp", num: 5, title_ru: "Йога ретрит тур 7 дней", title_en: "Yoga retreat · 7 days", days_ru: "7 дней", days_en: "7 days", pitch_ru: "Недельный ретрит с практиками утром и вечером.", pitch_en: "A week of practice, morning and evening.", accent: false },
    TourPackage { slug: "party-5",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/04282b59.webp", num: 6, title_ru: "Пати тур 5 дней", title_en: "Party tour · 5 days", days_ru: "5 дней", days_en: "5 days", pitch_ru: "Главные вечеринки острова за пять дней.", pitch_en: "The island's main parties across five days.", accent: false },
    TourPackage { slug: "party-7",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/cb4b68ce.jpeg", num: 7, title_ru: "Пати тур 7 дней", title_en: "Party tour · 7 days", days_ru: "7 дней", days_en: "7 days", pitch_ru: "Неделя вечеринок плюс пляжный день между ними.", pitch_en: "A week of parties with beach days in between.", accent: false },
    TourPackage { slug: "unknown-phangan-7",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/fc9615b7.jpeg", num: 8, title_ru: "Неизведанный Панган 7 дней", title_en: "Undiscovered Phangan · 7 days", days_ru: "7 дней", days_en: "7 days", pitch_ru: "Места мимо туристических троп: бухты, смотровые, локалы.", pitch_en: "Off the tourist trail: bays, viewpoints, local spots.", accent: false },
    TourPackage { slug: "moto-7",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/04282b59.webp", num: 9, title_ru: "Мото тур 7 дней", title_en: "Moto tour · 7 days", days_ru: "7 дней", days_en: "7 days", pitch_ru: "На байках по острову: урок вождения и местные ПДД в первый день.", pitch_en: "Around the island on bikes: a riding and local-rules lesson on day one.", accent: false },
    TourPackage { slug: "secret",
    image: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/cb4b68ce.jpeg", num: 10, title_ru: "Секретный тур", title_en: "Secret tour", days_ru: "по запросу", days_en: "on request", pitch_ru: "Программа составляется под группу — детали в боте.", pitch_en: "The program is built for your group — details in the bot.", accent: false },
];

/// "Тур 1" — the only itinerary Eugene transcribed in full (days 1-8).
/// Kept verbatim: times, places, and his own parentheticals.
const TOUR1_DAYS: &[(&str, &[&str])] = &[
    (
        "День 1 · четверг",
        &[
            "Заселение, аренда транспорта",
            "Если есть время — небольшой урок вождения и местных ПДД для новичков на байках",
            "17:20 — закат на Hin Kong",
            "19:00 — ночной рынок, ужин",
            "20:30–22:30 — вечеринка-знакомство на вилле либо ужин в ресторане",
            "23:00 — выключаем громкую музыку, отсыпаемся",
        ],
    ),
    (
        "День 2 · пятница",
        &[
            "07:00–08:00 — завтрак",
            "09:00 — снорклинг на Koh Ma и прогулка до острова, 2 часа",
            "11:00 — Malibu beach: чилл, обед, тайский массаж 60 минут",
            "14:30 — прогулка на яхте",
            "17:00 — закат на Zen beach, шоу барабанов",
            "18:30 — свободное время",
            "20:00–23:00 — большая вечеринка типа Full Moon / Waterfall",
        ],
    ),
    (
        "День 3 · суббота",
        &[
            "07:00–08:00 — завтрак",
            "09:00 — Phasawan view point",
            "10:30 — Than Sadet waterfall & beach",
            "12:00 — обед в кафе Mai Pen Rai на пляже, свободное время",
            "15:00 — E-foil",
            "17:00 — закат в Amsterdam bar",
            "19:00 — вечеринка на вилле",
        ],
    ),
    (
        "День 4 · воскресенье",
        &[
            "07:00–08:00 — завтрак",
            "09:00 — поездка на каяках, 1 час",
            "11:00 — Haad Rin, свободное время; по желанию уроки кайта и серфа",
            "14:00 — хайкинг на Бамбу / свободное время + лодка на Бамбу",
            "(можно посерфить и съездить на Бамбу на лодке, либо почиллить и пойти хайкингом)",
            "16:00–23:00 — Bamboo Huts, pre-party на пляже",
        ],
    ),
    (
        "День 5 · понедельник",
        &[
            "07:00–08:00 — завтрак",
            "09:00–13:00 — тур по храмам: китайский, буддистский, бутылочный, обед",
            "14:00 — свободное время, купаемся",
            "15:30 — Phangan quiz в шопе или на вилле",
            "17:00 — закат в Amsterdam bar, ужин",
            "19:00 — AUM",
            "21:30 — едем в магазин закупиться на рассвет и на виллу отсыпаться",
        ],
    ),
    (
        "День 6 · вторник",
        &[
            "05:00 — выезд на рассвет",
            "05:30 — рассвет на Thong Nai Pan (или другом красивом месте, кроме Haad Rin — чтобы не повторяться), завтрак",
            "07:30–14:00 — хайкинг на Bottle beach, чилл там и обратно",
            "14:00–16:30 — чилл на пляже и в баре, снорклинг на Haad Khom",
            "17:30 — закат в Apichada",
            "19:30–22:00 — вечеринка на вилле",
        ],
    ),
    (
        "День 7 · среда",
        &[
            "07:00–08:00 — завтрак",
            "09:00–12:00 — beach club с видом, обед",
            "13:00–16:00 — Paeng waterfall",
            "17:00 — закат на Hin Kong (спустя неделю вы возвращаетесь немного другими людьми на то же место, где всё началось)",
            "19:00 — отвальная вечеринка на вилле, свободное время",
        ],
    ),
    (
        "День 8 · четверг",
        &[
            "08:30 / 11:30 — уезжаем с острова",
        ],
    ),
];

fn l3(lang: Lang, ru: &'static str, en: &'static str, he: &'static str) -> &'static str {
    match lang {
        Lang::Russian => ru,
        Lang::Hebrew => he,
        _ => en,
    }
}

fn bot_cta_url(slug: &str) -> String {
    format!("https://t.me/GoodTimeAgency_bot?start=web_tours_{}", slug)
}

#[component]
pub fn ToursScreen() -> Element {
    let lang = current_lang();
    let mut open_pkg = use_signal(|| Option::<String>::None);

    let title = l3(lang, "Туры по острову", "Island tours", "טורים באי");
    let subtitle = l3(
        lang,
        "Пакеты от 5 до 10 дней: программы, ритм и цена — в боте у организатора",
        "Packages from 5 to 10 days: program, pace and price — in the bot with the organizer",
        "חבילות מ-5 עד 10 ימים: התוכנית, הקצב והמחיר — בבוט מול מארגן",
    );
    let day_by_day_label = l3(lang, "Программа по дням", "Day by day", "תכנית ליום");
    let cta_label = l3(lang, "Выбрать в боте", "Choose in the bot", "בחרו בבוט");
    let slots_label = l3(lang, "мест", "slots", "מקומות");
    let footer_note = l3(
        lang,
        "Евгений Александров объявил 12 пакетов — здесь 10 названных; остальные в проработке. Точные программы и даты — в боте.",
        "Evgeny Alexandrov announced 12 packages — the 10 named ones are here; the rest are being finalized. Exact programs and dates are in the bot.",
        "יבגני אלכסנדרוב הודיע על 12 חבילות — כאן 10 השמותיות; השאר בהליכי גיבוש. התוכניות המדויקות בבוט.",
    );

    let tour1_cta = bot_cta_url("tour-1");

    rsx! {
        div { class: "home-agency-scope", style: "padding:16px 16px 96px 16px; max-width: 640px; margin: 0 auto;",
            h1 { style: "font-size:24px;font-weight:800;color:#16a34a;text-align:center;letter-spacing:2px;margin:0 0 8px 0;",
                "{title}"
            }
            p { style: "font-size:13px;color:var(--text2);text-align:center;margin:0 0 18px 0;line-height:1.6;",
                "{subtitle}"
            }

            // Тур 1 — единственная полно transcripted программа (дни 1-8).
            div { class: "tour-card tour-card-accent",
                img {
                    src: "https://media-good-time-agency-130-17-9-230.sslip.io/woody-media/uploads/04282b59.webp",
                    alt: "Тур 1",
                    style: "width:100%;height:420px;object-fit:contain;display:block;background:var(--card);",
                }
                div { class: "tour-card-head",
                    span { class: "serif-mark", "I" }
                    h3 { "«Тур 1» · 8 дней" }
                }
                p { class: "tour-pitch",
                    { l3(lang,
                        "Эталонная неделя агентства: заселение, снорклинг на Koh Ma, яхта, водопады, храмы, рассвет на Thong Nai Pan и отвальная вечеринка на Hin Kong.",
                        "The agency's reference week: check-in, Koh Ma snorkeling, a yacht, waterfalls, temples, the Thong Nai Pan sunrise and the farewell party on Hin Kong.",
                        "השבוע הייצוגי: Check-in, שנורקלינג ב-Koh Ma, יאכטה, מפלים, מקדשים, זריחה ב-Thong Nai Pan ומסיבת הפרידה ב-Hin Kong.")
                    }
                }
                if open_pkg().as_deref() == Some("tour-1") {
                    div { class: "tour-daylist",
                        for (day, items) in TOUR1_DAYS.iter() {
                            div { class: "tour-day",
                                h4 { "{day}" }
                                ul {
                                    for item in items.iter() {
                                        li { "{item}" }
                                    }
                                }
                            }
                        }
                    }
                    button {
                        class: "tour-collapse",
                        onclick: move |_| open_pkg.set(None),
                        { l3(lang, "Свернуть программу", "Collapse program", "כווץ תכנית") }
                    }
                } else {
                    button {
                        class: "tour-expand btn-animated",
                        onclick: move |_| open_pkg.set(Some("tour-1".to_string())),
                        "📖 {day_by_day_label} · 8"
                    }
                }
                a {
                    class: "tour-cta btn-animated",
                    href: "{tour1_cta}",
                    target: "_blank",
                    rel: "noopener",
                    "{cta_label} · «Тур 1»"
                }
            }

            // Остальные пакеты из сообщения Евгения (10 названных).
            h2 { class: "tour-section-title", { l3(lang, "Пакеты", "Packages", "חבילות") } }
            div { class: "tour-grid",
                for pkg in PACKAGES.iter() {
                    div { class: if pkg.accent { "tour-card" } else { "tour-card tour-card-ink" },
                        key: "{pkg.slug}",
                        // Cover in the calendar's language: full width, fixed
                        // band, object-fit:contain so nothing is cropped.
                        img {
                            src: "{pkg.image}",
                            alt: "{l3(lang, pkg.title_ru, pkg.title_en, pkg.title_ru)}",
                            style: "width:100%;height:300px;object-fit:contain;display:block;background:var(--card);",
                        }
                        div { class: "tour-card-head",
                            span { class: "serif-mark", "{pkg.num}" }
                            h3 { "{l3(lang, pkg.title_ru, pkg.title_en, pkg.title_ru)}" }
                        }
                        p { class: "tour-days", "🗓 {l3(lang, pkg.days_ru, pkg.days_en, pkg.days_ru)}" }
                        p { class: "tour-pitch", "{l3(lang, pkg.pitch_ru, pkg.pitch_en, pkg.pitch_ru)}" }
                        a {
                            class: "tour-cta btn-animated",
                            href: "{bot_cta_url(pkg.slug)}",
                            target: "_blank",
                            rel: "noopener",
                            "{cta_label}"
                        }
                    }
                }
            }

            p { class: "tour-footer", "{footer_note}" }

            div { style: "text-align:center;margin-top:6px;",
                Link { to: Route::Calendar {},
                    class: "hud-glass btn-animated uikit-support-btn",
                    { l3(lang, "Смотреть календарь", "Open the calendar", "פתחו לוח") }
                }
            }
        }
        BottomNav { cart_count: 0 }
    }
}
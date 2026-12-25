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
use crate::ui::lang::{current_lang, lang_class};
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
    title_he: &'static str,
    days_ru: &'static str,
    days_en: &'static str,
    days_he: &'static str,
    /// One line of honest positioning: what this package IS. Programs that
    /// Eugene did not spell out say so instead of inventing an itinerary.
    pitch_ru: &'static str,
    pitch_en: &'static str,
    pitch_he: &'static str,
    accent: bool,
}

const PACKAGES: &[TourPackage] = &[
    TourPackage { slug: "base-5", num: 1, title_ru: "Базовый тур 5 дней", title_en: "Base tour · 5 days", title_he: "סיור בסיס · 5 ימים", days_ru: "5 дней", days_en: "5 days", days_he: "5 ימים", pitch_ru: "Знакомство с островом за короткий срок: закаты, пляжи, ночной рынок.", pitch_en: "Meet the island in a short window: sunsets, beaches, night market.", pitch_he: "היכרות עם האי בחלון קצר: שקיעות, חופים, שוק לילה.", accent: false },
    TourPackage { slug: "base-7", num: 2, title_ru: "Базовый тур 7 дней", title_en: "Base tour · 7 days", title_he: "סיור בסיס · 7 ימים", days_ru: "7 дней", days_en: "7 days", days_he: "7 ימים", pitch_ru: "Неделя в темпе «Тур 1»: снорклинг, яхта, водопады, храмы, рассветы.", pitch_en: "A week at the pace of Tour 1: snorkeling, yacht, waterfalls, temples, sunrises.", pitch_he: "שבוע בקצב של טור 1: שנורקלינג, יאכטה, מפלים, מקדשים, זריחות.", accent: true },
    TourPackage { slug: "base-10", num: 3, title_ru: "Базовый тур 10 дней", title_en: "Base tour · 10 days", title_he: "סיור בסיס · 10 ימים", days_ru: "10 дней", days_en: "10 days", days_he: "10 ימים", pitch_ru: "Десять дней с свободными днями — успеть и отдохнуть.", pitch_en: "Ten days with free days — see everything and still rest.", pitch_he: "עשרה ימים עם ימים חופשיים — לראות הכל ועדיין לנוח.", accent: false },
    TourPackage { slug: "yoga-5", num: 4, title_ru: "Йога ретрит тур 5 дней", title_en: "Yoga retreat · 5 days", title_he: "נסיגת יוגה · 5 ימים", days_ru: "5 дней", days_en: "5 days", days_he: "5 ימים", pitch_ru: "Практика, водопады и тишина: ретритный ритм вместо вечеринок.", pitch_en: "Practice, waterfalls and quiet: a retreat rhythm instead of parties.", pitch_he: "תרגול, מפלים ושקט: קצב ריטריט במקום מסיבות.", accent: false },
    TourPackage { slug: "yoga-7", num: 5, title_ru: "Йога ретрит тур 7 дней", title_en: "Yoga retreat · 7 days", title_he: "נסיגת יוגה · 7 ימים", days_ru: "7 дней", days_en: "7 days", days_he: "7 ימים", pitch_ru: "Недельный ретрит с практиками утром и вечером.", pitch_en: "A week of practice, morning and evening.", pitch_he: "שבוע ריטריט עם תרגולים בבוקר ובערב.", accent: false },
    TourPackage { slug: "party-5", num: 6, title_ru: "Пати тур 5 дней", title_en: "Party tour · 5 days", title_he: "סיור מסיבות · 5 ימים", days_ru: "5 дней", days_en: "5 days", days_he: "5 ימים", pitch_ru: "Главные вечеринки острова за пять дней.", pitch_en: "The island's main parties across five days.", pitch_he: "המסיבות המרכזיות של האי על פני חמישה ימים.", accent: false },
    TourPackage { slug: "party-7", num: 7, title_ru: "Пати тур 7 дней", title_en: "Party tour · 7 days", title_he: "סיור מסיבות · 7 ימים", days_ru: "7 дней", days_en: "7 days", days_he: "7 ימים", pitch_ru: "Неделя вечеринок плюс пляжный день между ними.", pitch_en: "A week of parties with beach days in between.", pitch_he: "שבוע של מסיבות עם ימי חוף בניהם.", accent: false },
    TourPackage { slug: "unknown-phangan-7", num: 8, title_ru: "Неизведанный Панган 7 дней", title_en: "Undiscovered Phangan · 7 days", title_he: "פנגאן הלא מוכר · 7 ימים", days_ru: "7 дней", days_en: "7 days", days_he: "7 ימים", pitch_ru: "Места мимо туристических троп: бухты, смотровые, локалы.", pitch_en: "Off the tourist trail: bays, viewpoints, local spots.", pitch_he: "מחוץ לשביל התיירים: מפרצים, נקודות תצפית, מקומות מקומיים.", accent: false },
    TourPackage { slug: "moto-7", num: 9, title_ru: "Мото тур 7 дней", title_en: "Moto tour · 7 days", title_he: "סיור אופנועים · 7 ימים", days_ru: "7 дней", days_en: "7 days", days_he: "7 ימים", pitch_ru: "На байках по острову: урок вождения и местные ПДД в первый день.", pitch_en: "Around the island on bikes: a riding and local-rules lesson on day one.", pitch_he: "מסביב לאי על אופניים: שיעור רכיבה וכללי מקומיים ביום הראשון.", accent: false },
    TourPackage { slug: "secret", num: 10, title_ru: "Секретный тур", title_en: "Secret tour", title_he: "סיור סודי", days_ru: "по запросу", days_en: "on request", days_he: "על פי בקשה", pitch_ru: "Программа составляется под группу — детали в боте.", pitch_en: "The program is built for your group — details in the bot.", pitch_he: "התכנית נבנתה עבור הקבוצה שלכם — פרטים בבוט.", accent: false },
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

/// "Тур на 3 дня" — compact nature itinerary (yacht, Eden, Bottle beach,
/// plankton, waterfalls). Kept verbatim from the organizer's timing: he added
/// slack on purpose so people can chill, eat and smoke without rushing, and
/// noted the schedule depends on group size — that caveat is part of the copy.
const THREE_DAY_DAYS: &[(&str, &[&str])] = &[
    (
        "День 1",
        &[
            "07:00 — завтрак",
            "09:00–13:00 — прогулка на яхте на Иден и Вайнам, там тусим 2 часа, обратно уезжаем на лодках",
            "14:00 — Utopia resort, обед",
            "15:30 — пляж Chaloklum, чилл, E-foil для желающих",
            "17:20–19:30 — закат на каяках на Zen beach, ужин, немного диско",
            "20:30–23:00 — вечеринка-знакомство на вилле или в другом месте, в зависимости от календаря",
        ],
    ),
    (
        "День 2",
        &[
            "07:00 — завтрак",
            "08:30–14:00 — хайкинг на Bottle beach",
            "14:00 — обед на Haad Khom, купание в бухте, снорклинг",
            "15:00–17:00 — китайский и бутылочный храмы",
            "17:30 — закат в Amsterdam bar / на секретном пляже, ужин",
            "19:00 — вечер на пляже у костра",
            "21:00 — купание с планктоном",
        ],
    ),
    (
        "День 3",
        &[
            "07:00–08:00 — завтрак",
            "09:00–12:00 — Koh Ma + лодка до соседних островов",
            "13:00 — Bottle beach viewpoint",
            "14:30 — Than Sadet National Park",
            "17:20 — закат в Apichada, ужин",
            "19:00 — вечер сомелье с Вуди",
            "21:00 — вечеринка на вилле",
        ],
    ),
];

/// A hero card: a package whose full day-by-day program lives on this screen,
/// not only in the grid. Both hero cards used to be hand-written rsx twins, and
/// the second one drifted (its slug never reached the bot's answer list). One
/// data row per hero keeps title, pitch, day count, the organizer's caveat and
/// the CTA slug together, so `tour_slugs_match_the_miniapp` scrapes them the
/// same way it scrapes `PACKAGES`.
struct HeroTour {
    slug: &'static str,
    mark: &'static str,
    accent: bool,
    title_ru: &'static str,
    title_en: &'static str,
    title_he: &'static str,
    short_ru: &'static str,
    short_en: &'static str,
    short_he: &'static str,
    days_ru: &'static str,
    days_en: &'static str,
    days_he: &'static str,
    day_count: &'static str,
    pitch_ru: &'static str,
    pitch_en: &'static str,
    pitch_he: &'static str,
    note_ru: &'static str,
    note_en: &'static str,
    note_he: &'static str,
    days: &'static [(&'static str, &'static [&'static str])],
}

const HERO_TOURS: &[HeroTour] = &[
    HeroTour {
        slug: "tour-1",
        mark: "I",
        accent: true,
        title_ru: "«Тур 1» · 8 дней",
        title_en: "«Tour 1» · 8 days",
        title_he: "«טור 1» · 8 ימים",
        short_ru: "Тур 1",
        short_en: "Tour 1",
        short_he: "טור 1",
        days_ru: "8 дней",
        days_en: "8 days",
        days_he: "8 ימים",
        day_count: "8",
        pitch_ru: "Эталонная неделя агентства: заселение, снорклинг на Koh Ma, яхта, водопады, храмы, рассвет на Thong Nai Pan и отвальная вечеринка на Hin Kong.",
        pitch_en: "The agency's reference week: check-in, Koh Ma snorkeling, a yacht, waterfalls, temples, the Thong Nai Pan sunrise and the farewell party on Hin Kong.",
        pitch_he: "השבוע הייצוגי: Check-in, שנורקלינג ב-Koh Ma, יאכטה, מפלים, מקדשים, זריחה ב-Thong Nai Pan ומסיבת הפרידה ב-Hin Kong.",
        note_ru: "",
        note_en: "",
        note_he: "",
        days: TOUR1_DAYS,
    },
    HeroTour {
        slug: "tour-3days",
        mark: "3",
        accent: false,
        title_ru: "Тур на 3 дня",
        title_en: "3-day tour",
        title_he: "טור 3 ימים",
        short_ru: "3 дня",
        short_en: "3 days",
        short_he: "3 ימים",
        days_ru: "3 дня",
        days_en: "3 days",
        days_he: "3 ימים",
        day_count: "3",
        pitch_ru: "Природный отдых: яхта на Иден и Вайнам, Bottle beach, планктон, водопады, вилла. Бодрый темп для любителей активного отдыха — тайминг взят с запасом, чтобы никуда не спешить.",
        pitch_en: "Nature-focused three days: a yacht to Eden and Wai Nam, Bottle beach, glowing plankton, waterfalls and a villa party. Brisk pace for active travellers — timings carry slack on purpose.",
        pitch_he: "שלושה ימים בטבע: יאכטה ל-Eden ו-Wai Nam, חוף Bottle, פלנקטון, מפלים ומסיבת וילה.",
        note_ru: "Тайминг: брал время с запасом, зависит от численности групп. Что-то можно менять, в зависимости от целей.",
        note_en: "Timings: I left slack on purpose, and the pace depends on group size. Anything can be swapped, depending on what the group came for.",
        note_he: "התזמון: השארתי זמן פנוי בכוונה, והקצב תלוי בגודל הקבוצה. אפשר לשנות דברים, בהתאם למטרות.",
        days: THREE_DAY_DAYS,
    },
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

/// Poster substitute for tour cards: a themed gradient + activity icon.
/// There are no landscape photos in the repo (assets/ holds product posters
/// and event uploads referenced by DB rows), and the image generator is not
/// available, so covers stay honest: colour + icon, no fake photos.
fn tour_cover(slug: &str) -> (&'static str, &'static str) {
    // (gradient, emoji)
    let (g, e) = if slug == "tour-1" {
        ("linear-gradient(135deg,#0284c7,#f59e0b)", "⛵")
    } else if slug == "tour-3days" {
        ("linear-gradient(135deg,#0d9488,#f59e0b)", "🌊")
    } else if slug.starts_with("base") {
        ("linear-gradient(135deg,#0ea5e9,#f59e0b)", "🏝️")
    } else if slug.starts_with("yoga") {
        ("linear-gradient(135deg,#db2777,#f59e0b)", "🧘")
    } else if slug.starts_with("party") {
        ("linear-gradient(135deg,#7c3aed,#ec4899)", "🎉")
    } else if slug.starts_with("moto") {
        ("linear-gradient(135deg,#16a34a,#065f46)", "🛵")
    } else if slug.starts_with("unknown") {
        ("linear-gradient(135deg,#059669,#0d9488)", "🌿")
    } else {
        ("linear-gradient(135deg,#1f2937,#b45309)", "🗝️")
    };
    (g, e)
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

    rsx! {
        div { class: format!("home-agency-scope {}", lang_class()), style: "padding:16px 16px 96px 16px; max-width: 640px; margin: 0 auto;",
            h1 { style: "font-size:24px;font-weight:800;color:#16a34a;text-align:center;letter-spacing:2px;margin:0 0 8px 0;",
                "{title}"
            }
            p { style: "font-size:13px;color:var(--text2);text-align:center;margin:0 0 18px 0;line-height:1.6;",
                "{subtitle}"
            }

            // Полные программы по дням — здесь, а не в боте: гость видит тайминг
            // целиком и уже с ним идёт в бот.
            for hero in HERO_TOURS.iter() {
                div { class: if hero.accent { "tour-card tour-card-accent" } else { "tour-card" },
                    key: "{hero.slug}",
                    { let (g, e) = tour_cover(hero.slug); rsx! {
                        div { class: "tour-cover", style: "background:{g};", span { class: "tour-cover-emoji", "{e}" } }
                    } }
                    div { class: "tour-card-head",
                        span { class: "serif-mark", "{hero.mark}" }
                        h3 { "{l3(lang, hero.title_ru, hero.title_en, hero.title_he)}" }
                    }
                    p { class: "tour-days", "🗓 {l3(lang, hero.days_ru, hero.days_en, hero.days_he)}" }
                    p { class: "tour-pitch", "{l3(lang, hero.pitch_ru, hero.pitch_en, hero.pitch_he)}" }
                    if open_pkg().as_deref() == Some(hero.slug) {
                        div { class: "tour-daylist",
                            for (day, items) in hero.days.iter() {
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
                        if !hero.note_ru.is_empty() {
                            p { class: "tour-note", "{l3(lang, hero.note_ru, hero.note_en, hero.note_he)}" }
                        }
                        button {
                            class: "tour-collapse",
                            onclick: move |_| open_pkg.set(None),
                            { l3(lang, "Свернуть программу", "Collapse program", "כווץ תכנית") }
                        }
                    } else {
                        button {
                            class: "tour-expand btn-animated",
                            onclick: move |_| open_pkg.set(Some(hero.slug.to_string())),
                            "📖 {day_by_day_label} · {hero.day_count}"
                        }
                    }
                    a {
                        class: "tour-cta btn-animated",
                        href: "{bot_cta_url(hero.slug)}",
                        target: "_blank",
                        rel: "noopener",
                        "{cta_label} · «{l3(lang, hero.short_ru, hero.short_en, hero.short_he)}»"
                    }
                }
            }

            // Остальные пакеты из сообщения Евгения (10 названных).
            h2 { class: "tour-section-title", { l3(lang, "Пакеты", "Packages", "חבילות") } }
            div { class: "tour-grid",
                for pkg in PACKAGES.iter() {
                    div { class: if pkg.accent { "tour-card" } else { "tour-card tour-card-ink" },
                        key: "{pkg.slug}",
                        div { class: "tour-card-head",
                            span { class: "serif-mark", "{pkg.num}" }
                            h3 { "{l3(lang, pkg.title_ru, pkg.title_en, pkg.title_he)}" }
                        }
                        p { class: "tour-days", "🗓 {l3(lang, pkg.days_ru, pkg.days_en, pkg.days_he)}" }
                        p { class: "tour-pitch", "{l3(lang, pkg.pitch_ru, pkg.pitch_en, pkg.pitch_he)}" }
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

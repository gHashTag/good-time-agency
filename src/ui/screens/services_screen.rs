//! «Услуги» — публичный таб. Дизайн карточек один-в-один с GIVEL PHUKET
//! (~/givelphuket-site/index.html: .card / .serif-mark / .ico / h4 / p /
//! .single, сетка .svc-grid 3→2→1). Палитра — чёрно-белая GTA (цвета givel
//! не переносились, приказ: «цвет не меняй»).
//!
//! Данные: единый `config/partners.json` (include_str! — тот же файл, что
//! отдаёт GET /api/partners и использует статический сайт GIVEL PHUKET).

use crate::trios::core::Lang;
use crate::ui::components::bottom_nav::BottomNav;
use crate::ui::lang::current_lang;
use crate::ui::routes::Route;
use dioxus::prelude::*;
use serde::Deserialize;

/// Широкая копия единого конфига (edit data in config/partners.json).
const PARTNERS_JSON: &str = include_str!("../../../config/partners.json");

#[derive(Deserialize)]
struct PartnersConfig {
    partner: Partner,
    services: Vec<Service>,
}

#[derive(Deserialize)]
struct Partner {
    #[allow(dead_code)] // badges arrive from the JSON payload; rendered elsewhere
    name: String,
    #[serde(rename = "badge_ru")]
    #[allow(dead_code)] // i18n badge variants parsed from JSON but not rendered
    badge_ru: String,
    #[serde(rename = "badge_en")]
    #[allow(dead_code)] // i18n badge variants parsed from JSON but not rendered
    badge_en: String,
    #[serde(rename = "badge_he", default)]
    #[allow(dead_code)] // i18n badge variants parsed from JSON but not rendered
    badge_he: String,
    #[serde(rename = "description_ru")]
    description_ru: String,
    #[serde(rename = "description_en")]
    description_en: String,
    #[serde(rename = "description_he", default)]
    description_he: String,
    #[serde(rename = "cta_ru")]
    cta_ru: String,
    #[serde(rename = "cta_en")]
    cta_en: String,
    #[serde(rename = "cta_he", default)]
    cta_he: String,
    #[serde(rename = "ico", default)]
    ico: String,
    url: String,
}

#[derive(Deserialize)]
struct Service {
    #[serde(rename = "title_ru")]
    title_ru: String,
    #[serde(rename = "title_en")]
    title_en: String,
    #[serde(rename = "title_he", default)]
    title_he: String,
    #[serde(rename = "description_ru")]
    description_ru: String,
    #[serde(rename = "description_en")]
    description_en: String,
    #[serde(rename = "description_he", default)]
    description_he: String,
    #[serde(rename = "ico", default)]
    ico: String,
    link: String,
    internal: bool,
}

/// Локаль-пикер: RU → русский, HE → иврит (пусто — fallback на EN),
/// всё остальное → английский.
fn pick<'a>(lang: Lang, ru: &'a str, en: &'a str, he: &'a str) -> &'a str {
    match lang {
        Lang::Russian => ru,
        Lang::Hebrew if !he.is_empty() => he,
        _ => en,
    }
}

/// Римские цифры карточек — как serif-mark в givel.
fn roman(n: usize) -> &'static str {
    const R: [&str; 12] = [
        "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII",
    ];
    R.get(n).unwrap_or(&"-")
}

#[component]
pub fn ServicesScreen() -> Element {
    let lang = current_lang();
    #[allow(clippy::expect_used)] // PARTNERS_JSON is a compile-time constant fixture
    let config: PartnersConfig =
        serde_json::from_str(PARTNERS_JSON).expect("config/partners.json is valid JSON");

    let kick = pick(lang, "Услуги", "Services", "שירותים");
    let _arrow_partner = if lang == Lang::Hebrew { "←" } else { "→" };
    let title = pick(
        lang,
        "Услуги на Пангане — один запрос",
        "Phangan services — one request",
        "שירותים בפאנגאן — בקשה אחת",
    );
    let subtitle = pick(
        lang,
        "Всё для отдыха на острове: квесты, события, трансфер и жизнь. Открывается в пару тапов — свои сервисы и проверенные партнёры.",
        "Everything for your island stay: quests, events, transfers and living. A couple of taps — our own services and vetted partners.",
        "הכל לחופשה באי: קווסטים, אירועים, העברות וחיים. כמה לחיצות — השירותים שלנו ושותפים מאומתים.",
    );

    rsx! {
        div { class: "screen services-screen",
            style: "padding: 20px 16px 96px 16px; max-width: 720px; margin: 0 auto;",

            div { class: "sec-head",
                div { class: "kick on-light", "{kick}" }
                h2 { class: "svc-h2", "{title}" }
                p { class: "svc-sub", "{subtitle}" }
            }

            // Givel-паттерн: stats-полоса (каталог catalog.html)
            div { class: "gstats",
                div { class: "stat",
                    span { class: "num", "{config.services.len()}" }
                    span { class: "lbl", "{pick(lang, \"услуг\", \"services\", \"שירותים\")}" }
                }
                div { class: "stat",
                    span { class: "num", "1" }
                    span { class: "lbl", "{pick(lang, \"партнёр\", \"partner\", \"שותף\")}" }
                }
                div { class: "stat",
                    span { class: "num", "24/7" }
                    span { class: "lbl", "{pick(lang, \"поддержка\", \"support\", \"תמיכה\")}" }
                }
            }

            // ── 01 · Партнёры: AvocadoVPN (карточка c-ink) ───────────────
            div { class: "svc-group",
                div { class: "gh",
                    span { class: "num", "01" }
                    h3 { class: "svc-h3",
                        "{pick(lang, \"Партнёры\", \"Partners\", \"שותפים\")}"
                    }
                }
                div { class: "svc-grid",
                    a { class: "card c-ink",
                        href: "{config.partner.url}",
                        target: "_blank",
                        rel: "noopener",
                        span { class: "serif-mark", "★" }
                        div { class: "ico",
                            "{pick(lang, &config.partner.ico, &config.partner.ico, \"vpn\")}"
                        }
                        h4 { "{config.partner.name}" }
                        p { "{pick(lang, &config.partner.description_ru, &config.partner.description_en, &config.partner.description_he)}" }
                        span { class: "single",
                            "{pick(lang, &config.partner.cta_ru, &config.partner.cta_en, &config.partner.cta_he)} →"
                        }
                    }
                }
            }

            // ── 02 · Свои услуги (Пханган) ───────────────────────────────
            div { class: "svc-group",
                div { class: "gh",
                    span { class: "num", "02" }
                    h3 { class: "svc-h3",
                        "{pick(lang, \"Свои услуги\", \"Our services\", \"השירותים שלנו\")}"
                    }
                }
                div { class: "svc-grid",
                    for (i, service) in config.services.iter().enumerate() {
                        {service_card(lang, i, service)}
                    }
                }
            }

            // Givel-паттерн: footer
            div { class: "gfooter",
                "GOOD TIME AGENCY • {pick(lang, \"Ко Панган, Таиланд\", \"Ko Phangan, Thailand\", \"קו פה נגן, תאילנד\")}"
            }
        }
        BottomNav {}
    }
}

fn service_card(lang: Lang, index: usize, s: &Service) -> Element {
    let title = pick(lang, &s.title_ru, &s.title_en, &s.title_he);
    let desc = pick(
        lang,
        &s.description_ru,
        &s.description_en,
        &s.description_he,
    );
    let mark = roman(index);
    // Ч/б палитра: чётные — белые, нечётные — инверсные (как цветные c-* у givel).
    let variant = if index.is_multiple_of(2) {
        "card"
    } else {
        "card c-ink"
    };
    // В RTL стрелка CTA смотрит влево и стоит перед текстом.
    let arrow = if lang == Lang::Hebrew { "←" } else { "→" };

    if s.internal {
        let link = s.link.clone();
        rsx! {
            div { class: "{variant} svc-tap",
                span { class: "serif-mark", "{mark}" }
                div { class: "ico", "{s.ico}" }
                h4 { "{title}" }
                p { "{desc}" }
                span { class: "single",
                    onclick: move |_| {
                        let nav = navigator();
                        if link == "/quests" {
                            nav.push(Route::Quests {});
                        } else if link == "/events" {
                            nav.push(Route::Calendar {});
                        }
                    },
                    "{pick(lang, \"Открыть\", \"Open\", \"פתח\")} {arrow}"
                }
            }
        }
    } else {
        let href = s.link.clone();
        rsx! {
            a { class: "{variant}",
                href: "{href}",
                target: "_blank",
                rel: "noopener",
                span { class: "serif-mark", "{mark}" }
                div { class: "ico", "{s.ico}" }
                h4 { "{title}" }
                p { "{desc}" }
                span { class: "single", "{pick(lang, \"Открыть\", \"Open\", \"פתח\")} {arrow}" }
            }
        }
    }
}

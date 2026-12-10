//! «Услуги» — публичный таб: собственные услуги Good Time Agency на Пангане
//! плюс партнёрский блок. Данные приходят из единого `config/partners.json`
//! (`include_str!` — тот же файл, что отдаёт GET /api/partners и использует
//! статический сайт GIVEL PHUKET). Никаких сетевых запросов: данные
//! компилируются вместе с приложением и доступны офлайн.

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
    name: String,
    icon: String,
    #[serde(rename = "badge_ru")]
    badge_ru: String,
    #[serde(rename = "badge_en")]
    badge_en: String,
    #[serde(rename = "badge_he", default)]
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
    url: String,
}

#[derive(Deserialize)]
struct Service {
    icon: String,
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

#[component]
pub fn ServicesScreen() -> Element {
    let lang = current_lang();
    let config: PartnersConfig =
        serde_json::from_str(PARTNERS_JSON).expect("config/partners.json is valid JSON");

    let title = pick(
        lang,
        "Услуги на Пангане",
        "Services on Phangan",
        "שירותים בפאנגאן",
    );
    let subtitle = pick(
        lang,
        "Свои услуги и проверенные партнёры — со своими ссылками.",
        "Our own services and vetted partners — with their own links.",
        "השירותים שלנו ושותפים מאומתים — עם הקישורים שלהם.",
    );

    rsx! {
        div { class: "screen services-screen",
            style: "padding: 16px 16px 96px 16px; max-width: 640px; margin: 0 auto;",

            // ── Партнёр — акцентная карточка ────────────────────────────
            a { class: "partner-card",
                href: "{config.partner.url}",
                target: "_blank",
                rel: "noopener",
                div { class: "partner-badge",
                    "{pick(lang, &config.partner.badge_ru, &config.partner.badge_en, &config.partner.badge_he)}"
                }
                div { class: "partner-row",
                    span { class: "partner-icon", "{config.partner.icon}" }
                    div { class: "partner-body",
                        div { class: "partner-name", "{config.partner.name}" }
                        div { class: "partner-desc",
                            "{pick(lang, &config.partner.description_ru, &config.partner.description_en, &config.partner.description_he)}"
                        }
                    }
                    span { class: "partner-cta",
                        "{pick(lang, &config.partner.cta_ru, &config.partner.cta_en, &config.partner.cta_he)} →"
                    }
                }
            }

            h1 { style: "font-size: 24px; font-weight: 800; margin: 20px 0 4px 0; color: var(--text);",
                "{title}"
            }
            p { style: "color: var(--text2); margin: 0 0 16px 0; font-size: 14px;",
                "{subtitle}"
            }

            // ── Свои услуги (Пханган) ───────────────────────────────────
            div { class: "services-list",
                for service in config.services.iter() {
                    {service_card(lang, service)}
                }
            }
        }
        BottomNav {}
    }
}

fn service_card(lang: Lang, s: &Service) -> Element {
    let title = pick(lang, &s.title_ru, &s.title_en, &s.title_he);
    let desc = pick(
        lang,
        &s.description_ru,
        &s.description_en,
        &s.description_he,
    );

    if s.internal {
        let link = s.link.clone();
        rsx! {
            div { class: "service-card",
                style: "cursor: pointer;",
                onclick: move |_| {
                    let nav = navigator();
                    if link == "/quests" {
                        nav.push(Route::Quests {});
                    } else if link == "/events" {
                        nav.push(Route::Calendar {});
                    }
                },
                span { class: "service-icon", "{s.icon}" }
                div { class: "service-body",
                    div { class: "service-title", "{title}" }
                    div { class: "service-desc", "{desc}" }
                }
                span { class: "service-arrow", "→" }
            }
        }
    } else {
        let href = s.link.clone();
        rsx! {
            a { class: "service-card",
                href: "{href}",
                target: "_blank",
                rel: "noopener",
                span { class: "service-icon", "{s.icon}" }
                div { class: "service-body",
                    div { class: "service-title", "{title}" }
                    div { class: "service-desc", "{desc}" }
                }
                span { class: "service-arrow", "→" }
            }
        }
    }
}

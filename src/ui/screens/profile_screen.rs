//! GIVEL PHUKET — профиль клиента с реферальной программой.

use crate::trios::core::Lang;
use crate::trios::i18n::t;
use crate::ui::api::context::api_base_url;
use crate::ui::api::http::fetch_text_authed_full;
use crate::ui::components::bottom_nav::BottomNav;
use crate::ui::lang::{current_lang, lang_class};
use crate::ui::routes::Route;
use crate::ui::telegram::{use_telegram_id, use_telegram_init_data};
use crate::ui::theme::BrandBar;
use base64::{engine::general_purpose::STANDARD, Engine as _};
use dioxus::prelude::*;
use qrcode::QrCode;
use serde::Deserialize;
use web_sys;

#[derive(Debug, Clone, Deserialize)]
pub struct GivelProfile {
    pub total_spent: Option<f64>,
    pub bonus_balance: Option<f64>,
    pub referral_code: Option<String>,
    pub referral_count: Option<i32>,
    pub invited_count: Option<i32>,
    pub orders_count: Option<i32>,
    pub tier: Option<String>,
}

#[derive(Debug, Clone, Deserialize)]
pub struct GivelProfileResponse {
    pub profile: Option<GivelProfile>,
}

#[derive(Clone, Copy, PartialEq)]
enum GivelTier {
    Starter,
    Bronze,
    Silver,
    Gold,
}

impl GivelTier {
    fn all() -> [Self; 4] {
        [Self::Starter, Self::Bronze, Self::Silver, Self::Gold]
    }

    fn label(self, lang: Lang) -> &'static str {
        match (self, lang) {
            (Self::Starter, Lang::Russian) => "Новичок",
            (Self::Starter, _) => "Starter",
            (Self::Bronze, Lang::Russian) => "Бронза",
            (Self::Bronze, _) => "Bronze",
            (Self::Silver, Lang::Russian) => "Серебро",
            (Self::Silver, _) => "Silver",
            (Self::Gold, Lang::Russian) => "Золото",
            (Self::Gold, _) => "Gold",
        }
    }

    fn color(self) -> &'static str {
        match self {
            Self::Starter => "#8b8b9e",
            Self::Bronze => "#b388ff",
            Self::Silver => "#00e5ff",
            Self::Gold => "#ffe600",
        }
    }

    fn cashback(self) -> u8 {
        match self {
            Self::Starter => 0,
            Self::Bronze => 3,
            Self::Silver => 5,
            Self::Gold => 7,
        }
    }

    fn threshold(self) -> f64 {
        match self {
            Self::Starter => 0.0,
            Self::Bronze => 50_000.0,
            Self::Silver => 200_000.0,
            Self::Gold => 500_000.0,
        }
    }

    fn emoji(self) -> &'static str {
        match self {
            Self::Starter => "🌱",
            Self::Bronze => "🥉",
            Self::Silver => "🥈",
            Self::Gold => "🥇",
        }
    }

    fn css_class(self) -> &'static str {
        match self {
            Self::Starter => "tier-card tier-starter",
            Self::Bronze => "tier-card tier-bronze",
            Self::Silver => "tier-card tier-silver",
            Self::Gold => "tier-card tier-gold",
        }
    }
}

fn format_thb(v: f64) -> String {
    let rounded = v as i64;
    let mut s = rounded.to_string();
    let mut out = String::new();
    for (i, c) in s.chars().rev().enumerate() {
        if i > 0 && i % 3 == 0 {
            out.insert(0, ' ');
        }
        out.insert(0, c);
    }
    out + " THB"
}

/// Profile-screen literal: Russian for `Lang::Russian`, English for the rest.
/// The screen previously hardcoded RU strings, so the language toggle looked
/// dead on this page even though `set_app_lang` fired.
fn ps(lang: Lang, ru: &'static str, en: &'static str) -> &'static str {
    match lang {
        Lang::Russian => ru,
        // Иврит: 2026-12-10, полный словарь. Переводы по ru-литералу.
        Lang::Hebrew => match ru {
            "кэшбэк" => "קשבק",
            "от" => "מתוך",
            "Ошибка данных профиля" => "שגיאת נתוני פרופיל",
            "Сервер вернул ошибку" => "שגיאת שרת",
            "Сеть недоступна" => "אין חיבור לרשת",
            "Профиль" => "פרופיל",
            "Загрузка профиля…" => "טוען פרופיל…",
            "Повторить" => "נסה שוב",
            "Клиентская карта" => "כרטיס לקוח",
            "QR-код реферальной ссылки" => "קוד QR של קישור הפניה",
            "Реферальная ссылка" => "קישור הפניה",
            "Копировать" => "העתק",
            "Поделиться" => "שתף",
            "Приглашено друзей" => "חברים שהוזמנו",
            "До следующего уровня" => "לרמה הבאה",
            "осталось" => "נותרו",
            "Потрачено" => "הוצאו",
            "Бонусный баланс" => "יתרת בונוס",
            "Заказов" => "הזמנות",
            "Приглашено" => "הוזמנו",
            _ => en,
        },
        _ => en,
    }
}

#[component]
fn StatCard(value: String, label: &'static str, color: &'static str) -> Element {
    let _ = color;
    rsx! {
        div {
            class: "stat-card",
            div { class: "stat-value", "{value}" }
            div { class: "stat-label", "{label}" }
        }
    }
}

#[component]
fn TierCard(tier: GivelTier, lang: Lang, is_current: bool, is_unlocked: bool) -> Element {
    let label = tier.label(lang);
    let cashback = tier.cashback();
    let threshold = tier.threshold() as i64;
    let class = if is_current {
        "tier-card on"
    } else {
        "tier-card"
    };
    let fade = if is_unlocked { "" } else { "opacity:0.45;" };
    let ui_cashback = ps(lang, "кэшбэк", "cashback");
    let ui_from = ps(lang, "от", "from");

    rsx! {
        div {
            class: "{class}",
            style: "{fade}",
            div { class: "tier-name", "{label}" }
            div { class: "tier-meta", "{cashback}% {ui_cashback}" }
            if !is_unlocked {
                div { class: "tier-meta", "{ui_from} {threshold} THB" }
            }
        }
    }
}

#[component]
pub fn ProfileScreen() -> Element {
    let lang = current_lang();
    let _nav = navigator();

    let profile = use_signal(|| Option::<GivelProfile>::None);
    let loading = use_signal(|| true);
    let error = use_signal(|| Option::<String>::None);

    let telegram_id = use_telegram_id();
    let init_data = use_telegram_init_data();

    use_effect(move || {
        let mut profile = profile.clone();
        let mut loading = loading.clone();
        let mut error = error.clone();
        let tid = telegram_id.unwrap_or(0);
        let init = init_data.clone();
        let lang = lang;
        spawn(async move {
            if tid == 0 {
                // Вне Telegram WebApp реального telegram_id нет — данных не запрашиваем.
                error.set(Some(
                    ps(
                        lang,
                        "Откройте мини-приложение из бота, чтобы загрузить профиль",
                        "Open the mini app from the bot to load your profile",
                    )
                    .to_string(),
                ));
                loading.set(false);
                return;
            }
            // Реальный профиль лояльности с обязательной HMAC-аутентификацией
            // (тот же паттерн, что my-bookings): заголовок X-Telegram-Init-Data.
            let url = format!("{}/api/loyalty/{}", api_base_url(), tid);
            match fetch_text_authed_full(&url, &init).await {
                Ok((status, body)) if (200..300).contains(&status) => {
                    match serde_json::from_str::<GivelProfileResponse>(&body) {
                        Ok(data) => {
                            if data.profile.is_some() {
                                profile.set(data.profile);
                            } else {
                                error.set(Some(
                                    ps(
                                        lang,
                                        "Профиль ещё не создан — сделайте первый заказ",
                                        "Profile is not created yet — place your first order",
                                    )
                                    .to_string(),
                                ));
                            }
                        }
                        Err(e) => {
                            error.set(Some(format!(
                                "{}: {e}",
                                ps(lang, "Ошибка данных профиля", "Profile data error")
                            )));
                        }
                    }
                }
                Ok((401, _)) => {
                    error.set(Some(
                        ps(
                            lang,
                            "Требуется вход через Telegram — откройте приложение из бота",
                            "Telegram sign-in required — open the app from the bot",
                        )
                        .to_string(),
                    ));
                }
                Ok((status, _)) => {
                    error.set(Some(format!(
                        "{}: HTTP {status}",
                        ps(lang, "Сервер вернул ошибку", "Server error")
                    )));
                }
                Err(e) => {
                    error.set(Some(format!(
                        "{}: {e}",
                        ps(lang, "Сеть недоступна", "Network unavailable")
                    )));
                }
            }
            loading.set(false);
        });
    });

    let profile_opt = profile.read().clone();
    let is_loading = *loading.read();

    let referral_code = profile_opt
        .as_ref()
        .and_then(|p| p.referral_code.clone())
        .unwrap_or_else(|| "0".to_string());

    let invited_count = profile_opt
        .as_ref()
        .and_then(|p| p.invited_count)
        .unwrap_or(0);

    let orders_count = profile_opt
        .as_ref()
        .and_then(|p| p.orders_count)
        .unwrap_or(0);

    let total_spent = profile_opt
        .as_ref()
        .and_then(|p| p.total_spent)
        .filter(|v| v.is_finite())
        .unwrap_or(0.0)
        .max(0.0);

    let bonus_balance = profile_opt
        .as_ref()
        .and_then(|p| p.bonus_balance)
        .filter(|v| v.is_finite())
        .unwrap_or(0.0)
        .max(0.0);

    let current_tier = if total_spent >= GivelTier::Gold.threshold() {
        GivelTier::Gold
    } else if total_spent >= GivelTier::Silver.threshold() {
        GivelTier::Silver
    } else if total_spent >= GivelTier::Bronze.threshold() {
        GivelTier::Bronze
    } else {
        GivelTier::Starter
    };

    let next_tier = match current_tier {
        GivelTier::Starter => GivelTier::Bronze,
        GivelTier::Bronze => GivelTier::Silver,
        GivelTier::Silver => GivelTier::Gold,
        GivelTier::Gold => GivelTier::Gold,
    };

    let next_threshold = next_tier.threshold();
    let progress_pct = if next_threshold > 0.0 {
        ((total_spent / next_threshold) * 100.0).min(100.0) as i32
    } else {
        100
    };
    let remaining = (next_threshold - total_spent).max(0.0);
    let total_spent_str = format_thb(total_spent);
    let bonus_str = format!("B{}", bonus_balance as i32);
    let remaining_str = format_thb(remaining);

    // PHI LOOP tick 66: the referral QR/link pointed at givel_phuket_bot —
    // a bot of the OLD project. Every scan of that QR invited the friend to
    // the wrong bot, so the referral never attributed. The agency's own bot
    // is the only correct target.
    let bot_user = "GoodTimeAgency_bot";
    let ref_link = format!("https://t.me/{bot_user}?start=ref{referral_code}");
    let ref_link_for_qr = ref_link.clone();
    let qr_data_uri = QrCode::new(ref_link_for_qr.as_bytes())
        .ok()
        .map(|code| {
            let svg_str = code
                .render::<qrcode::render::svg::Color>()
                .min_dimensions(280, 280)
                .dark_color(qrcode::render::svg::Color("#0f172a"))
                .light_color(qrcode::render::svg::Color("#ffffff"))
                .quiet_zone(true)
                .build();
            format!(
                "data:image/svg+xml;base64,{}",
                STANDARD.encode(svg_str.as_bytes())
            )
        })
        .unwrap_or_default();

    let ref_link_copy1 = ref_link.clone();
    let ref_link_copy2 = ref_link.clone();

    let ui_title = ps(lang, "Профиль", "Profile");
    let ui_subtitle = ps(
        lang,
        "Личный кабинет и реферальная программа",
        "Account and referral program",
    );
    let ui_loading = ps(lang, "Загрузка профиля…", "Loading profile…");
    let ui_retry = ps(lang, "Повторить", "Retry");
    let ui_card = ps(lang, "Клиентская карта", "Loyalty card");
    let ui_qr_alt = ps(lang, "QR-код реферальной ссылки", "Referral link QR code");
    let ui_ref_link = ps(lang, "Реферальная ссылка", "Referral link");
    let ui_copy = ps(lang, "Копировать", "Copy");
    let ui_share = ps(lang, "Поделиться", "Share");
    let ui_friends = ps(lang, "Приглашено друзей", "Friends invited");
    let ui_next_level = ps(lang, "До следующего уровня", "To the next level");
    let ui_left = ps(lang, "осталось", "left");

    rsx! {
        div {
            class: format!("app-container givel-page {}", lang_class()),

            BrandBar { title: ui_title, subtitle: ui_subtitle }

            if is_loading {
                div {
                    style: "display:flex;justify-content:center;padding:60px 20px;color:#64748b;font-size:16px;",
                    "{ui_loading}"
                }
            } else if let Some(ref err) = error.read().clone() {
                div {
                    style: "padding:0 16px 16px;text-align:center;",
                    div {
                        style: "background:#fef2f2;border:3px solid #ef4444;border-radius:12px;padding:16px;color:#ef4444;font-size:14px;font-weight:700;box-shadow:0 4px 12px rgba(239,68,68,0.15);",
                        "{err}"
                    }
                    button {
                        class: "givel-btn",
                        style: "margin-top:12px;",
                        onclick: move |_| {
                            if let Some(w) = web_sys::window() {
                                let _ = w.location().reload();
                            }
                        },
                        "{ui_retry}"
                    }
                }
            } else {
                div {
                    class: "tier-grid",
                    for tier in GivelTier::all() {
                        TierCard {
                            tier,
                            lang,
                            is_current: tier == current_tier,
                            is_unlocked: total_spent >= tier.threshold(),
                        }
                    }
                }

                div {
                    class: "plain-card",
                    style: "text-align:center;",
                    div { style: "font-size:17px;font-weight:600;color:var(--text);letter-spacing:-0.02em;", "Givel Phuket" }
                    div { style: "font-size:12px;color:var(--text2);margin-top:4px;", "{ui_card}" }
                }

                div {
                    class: "plain-card",
                    style: "text-align:center;",
                    img {
                        src: "{qr_data_uri}",
                        style: "width:240px;height:240px;display:block;margin:0 auto;background:#fff;border-radius:16px;padding:12px;box-shadow:0 8px 24px rgba(15,23,42,0.12);border:1px solid #e2e8f0;",
                        alt: "{ui_qr_alt}"
                    }
                    div {
                        style: "font-size:14px;font-weight:600;color:var(--text);margin-top:14px;",
                        "{ui_ref_link}"
                    }
                    div {
                        style: "font-size:12px;color:var(--text2);margin:8px 0 14px;word-break:break-all;",
                        "{ref_link}"
                    }
                        div {
                            style: "display:flex;gap:10px;",
                            button {
                                class: "givel-btn-quiet",
                                style: "flex:1;width:auto;",
                                onclick: move |_| {
                                    let text = ref_link_copy1.clone();
                                    if let Some(w) = web_sys::window() {
                                        let cb = w.navigator().clipboard();
                                        let _ = cb.write_text(&text);
                                    }
                                },
                                "{ui_copy}"
                            }
                            button {
                                class: "givel-btn",
                                style: "flex:1;width:auto;",
                                onclick: move |_| {
                                    let text = format!(
                                        "{}: {}",
                                        ps(
                                            lang,
                                            "Присоединяйтесь ко мне в GIVEL PHUKET! Моя реферальная ссылка",
                                            "Join me on GIVEL PHUKET! My referral link"
                                        ),
                                        ref_link_copy2.clone()
                                    );
                                    if let Some(w) = web_sys::window() {
                                        let cb = w.navigator().clipboard();
                                        let _ = cb.write_text(&text);
                                    }
                                },
                                "{ui_share}"
                            }
                        }
                        div {
                            style: "font-size:14px;color:#64748b;margin-top:16px;font-weight:700;",
                            "{ui_friends}: {invited_count}"
                        }
                }

                div {
                    style: "padding:0 16px 16px;",
                    div {
                        class: "stat-grid",
                        StatCard { value: total_spent_str.clone(), label: ps(lang, "Потрачено", "Spent"), color: "#3e4650" }
                        StatCard { value: bonus_str.clone(), label: ps(lang, "Бонусный баланс", "Bonus balance"), color: "#ffe600" }
                        StatCard { value: orders_count.to_string(), label: ps(lang, "Заказов", "Orders"), color: "#00e5ff" }
                        StatCard { value: invited_count.to_string(), label: ps(lang, "Приглашено", "Invited"), color: "#b388ff" }
                    }
                }

                if current_tier != GivelTier::Gold {
                    div {
                        style: "padding:0 16px 24px;",
                        div {
                            style: "font-size:12px;color:#64748b;margin-bottom:6px;font-weight:700;",
                            "{ui_next_level}: {next_tier.label(lang)}"
                        }
                        div {
                            style: "background:var(--bg2);border:1px solid var(--border);height:6px;overflow:hidden;",
                            div {
                                style: "background:linear-gradient(90deg,#8b939e,#2a3138);height:100%;width:{progress_pct}%;",
                            }
                        }
                        div {
                            style: "display:flex;justify-content:space-between;font-size:12px;color:#64748b;margin-top:4px;font-weight:600;",
                            span { "{total_spent_str} / {format_thb(next_threshold)}" }
                            span { "{ui_left}: {remaining_str}" }
                        }
                    }
                }

                BottomNav {}
            }
        }
    }
}

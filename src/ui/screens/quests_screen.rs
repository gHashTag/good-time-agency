// Quests screen — Good Time Agency island quests catalogue.
//
// Quests live in their own domain (`/api/quests`): quad-bike routes,
// secret-beach walks and treasure hunts with duration, conditions and an
// optional price. Booking creates a `quest_booking` in one step.

use crate::ui::api::context::api_base_url;
use crate::ui::api::http::{fetch_text_full, post_json_authed_idempotent_full};
use crate::ui::components::bottom_nav::BottomNav;
use crate::ui::components::skeleton::{Skeleton, SkeletonShape};
use crate::ui::telegram::{use_telegram_id, use_telegram_init_data};
use dioxus::prelude::*;
use serde_json::Value;

/// One quest card row: (id, title, description, duration_minutes,
/// difficulty, price_baht, conditions, image_url).
type QuestRow = (
    String,
    String,
    String,
    i64,
    String,
    f64,
    Option<String>,
    Option<String>,
);

fn quest_from_value(v: &Value) -> Option<QuestRow> {
    let id = v.get("id").and_then(|s| s.as_str())?.to_string();
    let title = v
        .get("title")
        .and_then(|s| s.as_str())
        .unwrap_or("Квест")
        .to_string();
    let description = v
        .get("description")
        .and_then(|s| s.as_str())
        .unwrap_or("")
        .to_string();
    let duration_min = v
        .get("duration_minutes")
        .and_then(|d| d.as_i64())
        .unwrap_or(120);
    let difficulty = v
        .get("difficulty")
        .and_then(|s| s.as_str())
        .unwrap_or("easy")
        .to_string();
    let price_baht = v
        .get("price_baht")
        .and_then(|p| p.as_f64())
        .filter(|p| p.is_finite())
        .unwrap_or(0.0);
    let conditions = v
        .get("conditions")
        .and_then(|s| s.as_str())
        .filter(|s| !s.is_empty())
        .map(|s| s.to_string());
    let image_url = v
        .get("image_url")
        .and_then(|s| s.as_str())
        .filter(|s| !s.is_empty())
        .map(|s| s.to_string());
    Some((
        id,
        title,
        description,
        duration_min,
        difficulty,
        price_baht,
        conditions,
        image_url,
    ))
}

fn pick3(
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

fn free_label(lang: crate::trios::core::Lang) -> &'static str {
    match lang {
        crate::trios::core::Lang::Russian => "бесплатно",
        crate::trios::core::Lang::Hebrew => "חינם",
        _ => "free",
    }
}

fn roman(n: usize) -> &'static str {
    match n {
        1 => "I",
        2 => "II",
        3 => "III",
        4 => "IV",
        5 => "V",
        6 => "VI",
        7 => "VII",
        8 => "VIII",
        9 => "IX",
        10 => "X",
        _ => "•",
    }
}

fn difficulty_label(difficulty: &str) -> &'static str {
    match difficulty {
        "medium" => "средний",
        "hard" => "сложный",
        _ => "лёгкий",
    }
}

#[component]
pub fn QuestsScreen() -> Element {
    let lang = crate::ui::lang::current_lang();
    let telegram_id = use_telegram_id();
    let init_data = use_telegram_init_data();
    let mut quests: Signal<Vec<QuestRow>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut error = use_signal(|| None::<String>);
    // Booking feedback per quest id: None = idle, Some(true) = booked,
    // Some(false) = failed.
    let mut booked: Signal<std::collections::HashMap<String, bool>> =
        use_signal(std::collections::HashMap::new);

    use_effect(move || {
        spawn(async move {
            let url = format!("{}/api/quests", api_base_url());
            match fetch_text_full(&url).await {
                Ok((status, body)) if (200..300).contains(&status) => {
                    let parsed: Value = serde_json::from_str(&body).unwrap_or_default();
                    let rows: Vec<QuestRow> = parsed
                        .get("quests")
                        .and_then(|q| q.as_array())
                        .map(|arr| arr.iter().filter_map(quest_from_value).collect())
                        .unwrap_or_default();
                    quests.set(rows);
                    loading.set(false);
                    error.set(None);
                }
                Ok((status, _)) => {
                    loading.set(false);
                    error.set(Some(format!("Не удалось загрузить квесты ({status})")));
                }
                Err(e) => {
                    loading.set(false);
                    error.set(Some(e));
                }
            }
        });
    });

    let list = quests.read().clone();
    let has_error = error.read().is_some();
    let is_loading = *loading.read();

    rsx! {
        div { class: "screen quests-screen",
            style: "padding: 16px 16px 96px 16px; max-width: 640px; margin: 0 auto;",
            div { class: "page-head",
                h1 { style: "font-size: 24px; font-weight: 800; color: var(--green); text-shadow: var(--pixel-shadow); margin: 0 0 8px 0;",
                    "🧭 Квесты по острову"
                }
                p { class: "sub",
                    "Квадроциклы, секретные пляжи и поиски сокровищ — приключения от Good Time Agency."
                }
            }
            if is_loading {
                Skeleton { shape: SkeletonShape::Rectangle, width: Some("100%".into()), height: Some("120".into()) }
                Skeleton { shape: SkeletonShape::Rectangle, width: Some("100%".into()), height: Some("120".into()) }
            } else if has_error {
                div { style: "color: #ff4757; font-size: 14px; padding: 24px 0;",
                    "{error.read().clone().unwrap_or_default()}"
                }
            } else if list.is_empty() {
                div { style: "color: #8a8f98; font-size: 14px; padding: 24px 0;",
                    "Пока нет активных квестов — скоро появятся новые маршруты."
                }
            } else {
                div { style: "display: flex; flex-direction: column; gap: 14px;",
                    for (qidx, (id, title, description, duration_min, difficulty, price_baht, conditions, image_url)) in list.into_iter().enumerate() {
                        div { key: "{id}",
                            class: if qidx % 2 == 1 { "card c-ink" } else { "card" },
                            style: "border-radius: 12px; padding: 0; overflow: hidden;",
                            if let Some(url) = image_url {
                                img { src: "{url}", alt: "{title}", style: "width: 100%; height: 150px; object-fit: cover; display: block;" }
                            }
                            div { style: "padding: 14px 16px; display: flex; flex-direction: column; gap: 8px;",
                                div { style: "display: flex; align-items: baseline; gap: 10px;",
                                    span { class: "serif-mark", style: "font-size: 13px; font-weight: 700;", "{roman(qidx + 1)}" }
                                    span { class: "ico", style: "font-size: 11px; letter-spacing: 2px; text-transform: uppercase; font-weight: 600; opacity: .75;",
                                        "{difficulty_label(&difficulty)}"
                                    }
                                }
                                h2 { style: "font-size: 17px; font-weight: 700; margin: 0;", "{title}" }
                                p { style: "color: var(--text2); font-size: 13px; margin: 0; line-height: 1.5;", "{description}" }
                                div { style: "display: flex; flex-wrap: wrap; gap: 10px; font-size: 12px; color: var(--text2);",
                                    span { "⏱ {duration_min} мин" }
                                    if price_baht > 0.0 {
                                        span { style: "color: var(--green); font-weight: 700; font-size: 14px;", "💰 {price_baht} ฿" }
                                    } else {
                                        span { style: "color: var(--green); font-weight: 700; font-size: 14px;", "💰 {free_label(lang)}" }
                                    }
                                }
                                if let Some(cond) = conditions {
                                    p { style: "color: var(--text2); font-size: 12px; margin: 0;", "📋 {cond}" }
                                }
                                {
                                    let already = booked.read().get(&id).copied();
                                    let tid = telegram_id;
                                    let id_snapshot = id.clone();
                                    let init_snapshot = init_data.clone();
                                    rsx! {
                                        button {
                                            class: "btn btn-primary",
                                            style: "width: 100%; padding: 11px 0; border-radius: 8px; font-size: 14px; font-weight: 700; border: none; cursor: pointer; background: var(--green); color: #000; text-align: center; letter-spacing: 0.3px;",
                                            disabled: tid.is_none() || already.is_some(),
                                            onclick: move |_| {
                                                if tid.is_none() || already.is_some() { return; }
                                                let url = format!("{}/api/quests/{}/book", api_base_url(), urlencoding::encode(&id_snapshot));
                                                let idem = format!("quest_{}_{}_{}", id_snapshot, tid.unwrap_or(0), js_sys::Date::now() as u64);
                                                let body = serde_json::json!({ "telegram_id": tid.unwrap_or(0), "seats": 1 }).to_string();
                                                let init = init_snapshot.clone();
                                                let id_for_state = id_snapshot.clone();
                                                spawn(async move {
                                                    let ok = matches!(
                                                        post_json_authed_idempotent_full(&url, &init, &idem, &body).await,
                                                        Ok((status, _)) if (200..300).contains(&status)
                                                    );
                                                    booked.write().insert(id_for_state, ok);
                                                });
                                            },
                                            match already {
                                                Some(true) => "✅ Вы записаны",
                                                Some(false) => "⚠️ Не удалось — повторите",
                                                None if tid.is_none() => "Откройте через Telegram",
                                                None => "Забронировать",
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        BottomNav { cart_count: 0 }
    }
}

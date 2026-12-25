//! Participant-facing list and memory archive for profile quests.
//!
//! UX improvements (2026-12-17):
//! - App-shell header with back navigation (matches other screens).
//! - Three states per list: loading → empty → error with "Повторить".
//! - Irreversible actions (delete quest / stage) require confirmation.
//! - Accessibility: aria-labels, keyboard focus, roles, contrast.
//! - Mobile-first: single-column cards, ≥44px touch targets.

use crate::ui::api::context::api_base_url;
use crate::ui::telegram::{use_telegram_init_data, HapticNotification, TelegramApp};
use base64::{engine::general_purpose::STANDARD, Engine as _};
use dioxus::prelude::*;
use qrcode::QrCode;
use serde::Deserialize;

#[derive(Clone, Debug, Default, PartialEq, Deserialize)]
struct QuestStage {
    id: i64,
    stage_order: i32,
    #[serde(default)]
    title: String,
    #[serde(default)]
    title_en: String,
    #[serde(default)]
    title_he: String,
    #[serde(default)]
    body: String,
    #[serde(default)]
    body_en: String,
    #[serde(default)]
    body_he: String,
    #[serde(default)]
    image_url: String,
    #[serde(default)]
    completed_at: Option<String>,
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize)]
struct QuestCard {
    id: i64,
    #[serde(default)]
    title: String,
    #[serde(default)]
    title_en: String,
    #[serde(default)]
    title_he: String,
    #[serde(default)]
    description: String,
    #[serde(default)]
    description_en: String,
    #[serde(default)]
    description_he: String,
    #[serde(default)]
    image_url: String,
    #[serde(default)]
    completed_stages: usize,
    #[serde(default)]
    total_stages: usize,
    #[serde(default)]
    next_stage_order: Option<i32>,
    /// A gated quest this player has not entered yet: the card invites them
    /// to type the opening word instead of showing stage progress.
    #[serde(default)]
    locked: bool,
    #[serde(default)]
    stages: Vec<QuestStage>,
}

#[derive(Clone, Debug, Default, PartialEq, Deserialize)]
struct QuestLists {
    #[serde(default)]
    active: Vec<QuestCard>,
    #[serde(default)]
    completed: Vec<QuestCard>,
}

/// Pre-computed quest card data so `rsx!` stays expression-free (Dioxus 0.6
/// does not allow `let` inside `rsx!` blocks).
#[derive(Clone, PartialEq)]
struct PreparedQuest {
    id: i64,
    title: String,
    description: String,
    image_url: String,
    locked: bool,
    completed_stages: usize,
    total_stages: usize,
}

/// Single quest stage — extracted to its own component for the same reason.
#[component]
fn QuestStageItem(stage: QuestStage) -> Element {
    let copy = |ru: &'static str, en: &'static str| -> &'static str {
        match crate::ui::lang::current_lang() {
            crate::trios::core::Lang::English => en,
            _ => ru,
        }
    };
    let stage_title = localized3(&stage.title, &stage.title_en, &stage.title_he);
    let stage_body = localized3(&stage.body, &stage.body_en, &stage.body_he);
    rsx! {
        div {
            key: "stage-{stage.id}",
            class: "pq-stage",
            if !stage.image_url.trim().is_empty() {
                img {
                    src: "{stage.image_url}",
                    alt: "{stage_title}",
                    class: "pq-stage-image",
                }
            }
            div { class: "pq-stage-body",
                div { class: "pq-stage-header",
                    div { class: "pq-stage-order",
                        "{copy(\"Этап\", \"Stage\")} {stage.stage_order}"
                    }
                    if stage.completed_at.is_some() {
                        span { class: "pq-badge pq-badge-stage-done", "✓ {copy(\"Пройдено\", \"Completed\")}" }
                    }
                }
                h3 { class: "pq-stage-title", "{stage_title}" }
                p { class: "pq-stage-desc", "{stage_body}" }
            }
        }
    }
}

/// Renders a list of quest cards. As a component, the owned `Vec<PreparedQuest>`
/// lives as long as the component, so the `for` loop inside `rsx!` works
/// without `'static` issues (Dioxus 0.6 limitation).
/// Renders a list of quest cards. As a component, the owned `Vec<PreparedQuest>`
/// lives as long as the component, so the `for` loop inside `rsx!` works
/// without `'static` issues (Dioxus 0.6 limitation). The loop variable is
/// named `q` (not an HTML tag name) to avoid the Dioxus rsx! macro treating it
/// as an HTML element. `into_iter()` is used so each quest is owned by the
/// loop body.
#[component]
fn QuestList(
    quests: Vec<PreparedQuest>,
    is_done: bool,
    selected: Signal<Option<i64>>,
    code_word: Signal<String>,
    result: Signal<String>,
) -> Element {
    rsx! {
        for q in quests.into_iter() {
            QuestCardItem {
                is_done,
                onclick: move |_| {
                    code_word.set(String::new());
                    result.set(String::new());
                    selected.set(Some(q.id));
                },
                onkeydown: move |e: Event<KeyboardData>| {
                    if e.key() == Key::Enter {
                        e.prevent_default();
                        code_word.set(String::new());
                        result.set(String::new());
                        selected.set(Some(q.id));
                    }
                },
                quest: q,
            }
        }
    }
}

/// Single quest card — extracted to its own component because Dioxus 0.6 does
/// not allow nested `rsx!` blocks inside `for` loops within another `rsx!`.
#[component]
fn QuestCardItem(
    quest: PreparedQuest,
    is_done: bool,
    onclick: EventHandler<()>,
    onkeydown: EventHandler<Event<KeyboardData>>,
) -> Element {
    let copy = |ru: &'static str, en: &'static str| -> &'static str {
        match crate::ui::lang::current_lang() {
            crate::trios::core::Lang::English => en,
            _ => ru,
        }
    };
    rsx! {
        article {
            key: if is_done { "done-{quest.id}" } else { "active-{quest.id}" },
            class: if is_done { "pq-card pq-card-completed" } else { "pq-card pq-card-active" },
            role: "button",
            tabindex: 0,
            "aria-label": if is_done {
                "{quest.title} — {copy(\"Открыть воспоминания\", \"Open memories\")}"
            } else {
                "{quest.title} — {copy(\"Открыть квест\", \"Open quest\")}"
            },
            onclick: move |_| onclick.call(()),
            onkeydown: move |e| onkeydown.call(e),
            if !quest.image_url.trim().is_empty() {
                img {
                    src: "{quest.image_url}",
                    alt: "{quest.title}",
                    class: if is_done { "pq-card-image pq-card-image-done" } else { "pq-card-image" },
                }
            }
            div { class: "pq-card-body",
                if is_done {
                    div { class: "pq-card-header-done",
                        h3 { class: "pq-card-title", "{quest.title}" }
                        span { class: "pq-badge pq-badge-done", "✓" }
                    }
                } else {
                    h3 { class: "pq-card-title", "{quest.title}" }
                }
                p { class: "pq-card-desc", "{quest.description}" }
                if !is_done {
                    if quest.locked {
                        div { class: "pq-badge pq-badge-locked",
                            "🔐 {copy(\"Квест закрыт — нужно кодовое слово\", \"Quest is locked — code word needed\")}"
                        }
                    } else {
                        div { class: "pq-badge pq-badge-progress",
                            "{copy(\"Этап\", \"Stage\")} {quest.completed_stages + 1} / {quest.total_stages}"
                        }
                    }
                } else {
                    div { class: "pq-card-meta", "{copy(\"Открыть воспоминания\", \"Open memories\")}" }
                }
            }
        }
    }
}

fn copy(ru: &'static str, en: &'static str) -> &'static str {
    match crate::ui::lang::current_lang() {
        crate::trios::core::Lang::English => en,
        _ => ru,
    }
}

/// Admin content arrives in three languages; Hebrew wins when UI is Hebrew,
/// otherwise English falls back, with Russian as the base.
fn localized3(ru: &str, en: &str, he: &str) -> String {
    crate::ui::lang::localized3(ru, Some(en), Some(he))
}

#[component]
pub fn ProfileQuestsScreen(preselect: Option<i64>) -> Element {
    let init_data = use_telegram_init_data();
    let mut lists = use_signal(QuestLists::default);
    let mut loading = use_signal(|| true);
    let mut error = use_signal(String::new);
    let mut selected = use_signal(|| None::<i64>);
    let mut code_word = use_signal(String::new);
    let mut result = use_signal(String::new);
    let mut unlocking = use_signal(|| false);
    let mut reload = use_signal(|| 0u32);
    // QR block visibility inside the opened quest's dialog.
    let mut show_qr = use_signal(|| false);
    // Deep-link landing: open the referenced quest's dialog once its list has
    // arrived.
    let mut preselect_applied = use_signal(|| false);
    // Confirmation dialogs.
    let mut delete_target: Signal<Option<(i64, String)>> = use_signal(|| None);
    let mut stage_delete_target: Signal<Option<(i64, i64, String)>> = use_signal(|| None); // (quest_id, stage_id, stage_title)

    let init_for_load = init_data.clone();
    let _ = use_resource(move || {
        let init = init_for_load.clone();
        let _ = *reload.read();
        async move {
            loading.set(true);
            let url = format!("{}/api/profile-quests", api_base_url());
            match crate::ui::api::http::fetch_text_authed_full(&url, &init).await {
                Ok((status, body)) if (200..300).contains(&status) => {
                    match serde_json::from_str::<QuestLists>(&body) {
                        Ok(value) => {
                            lists.set(value);
                            error.set(String::new());
                        }
                        Err(_) => error.set(
                            copy(
                                "Не удалось прочитать список квестов",
                                "Could not read the quest list",
                            )
                            .into(),
                        ),
                    }
                }
                Ok((status, _)) => error.set(crate::trios::api_errors::friendly_response_error(
                    crate::ui::lang::current_lang(),
                    status,
                )),
                Err(_) => error.set(crate::trios::api_errors::friendly_response_error(
                    crate::ui::lang::current_lang(),
                    0,
                )),
            }
            loading.set(false);
        }
    });

    let snapshot = lists.read().clone();

    // Pre-compute quest card data so rsx! stays clean. Wrapped in use_memo
    // so the vectors outlive the rsx! `for` loops (Dioxus 0.6 requires
    // 'static for iterators inside rsx!).
    let active_clone = snapshot.active.clone();
    let completed_clone = snapshot.completed.clone();
    // Clone signals before rsx! so `for` loops inside rsx! can capture them
    // without `let` (Dioxus 0.6 limitation).
    let mut selected_clone = selected.clone();
    let mut code_word_clone = code_word.clone();
    let mut result_clone = result.clone();

    let active_prepared = use_memo(move || {
        active_clone
            .iter()
            .map(|q| PreparedQuest {
                id: q.id,
                title: localized3(&q.title, &q.title_en, &q.title_he),
                description: localized3(&q.description, &q.description_en, &q.description_he),
                image_url: q.image_url.clone(),
                locked: q.locked,
                completed_stages: q.completed_stages,
                total_stages: q.total_stages,
            })
            .collect::<Vec<_>>()
    });
    let completed_prepared = use_memo(move || {
        completed_clone
            .iter()
            .map(|q| PreparedQuest {
                id: q.id,
                title: localized3(&q.title, &q.title_en, &q.title_he),
                description: localized3(&q.description, &q.description_en, &q.description_he),
                image_url: q.image_url.clone(),
                locked: q.locked,
                completed_stages: q.completed_stages,
                total_stages: q.total_stages,
            })
            .collect::<Vec<_>>()
    });

    let opened = selected.read().and_then(|id| {
        snapshot
            .active
            .iter()
            .chain(snapshot.completed.iter())
            .find(|q| q.id == id)
            .cloned()
    });
    let opened_title = opened
        .as_ref()
        .map(|q| localized3(&q.title, &q.title_en, &q.title_he))
        .unwrap_or_default();
    let opened_description = opened
        .as_ref()
        .map(|q| localized3(&q.description, &q.description_en, &q.description_he))
        .unwrap_or_default();
    let opened_completed = opened
        .as_ref()
        .map(|q| q.completed_stages >= q.total_stages && q.total_stages > 0)
        .unwrap_or(false);

    use_effect(move || {
        if *preselect_applied.read() || *loading.read() {
            return;
        }
        let Some(want) = preselect else { return };
        let now = lists.read();
        if now
            .active
            .iter()
            .chain(now.completed.iter())
            .any(|q| q.id == want)
        {
            selected.set(Some(want));
            preselect_applied.set(true);
        }
    });

    let qr_block = if *show_qr.read() {
        opened.as_ref().map(|q| {
            let my_tid = TelegramApp::init().get_user_id();
            let link = crate::ui::share::quest_deep_link(q.id, my_tid);
            let data_uri = QrCode::new(link.as_bytes())
                .ok()
                .map(|code| {
                    let svg = code
                        .render::<qrcode::render::svg::Color>()
                        .min_dimensions(280, 280)
                        .dark_color(qrcode::render::svg::Color("#000000"))
                        .light_color(qrcode::render::svg::Color("#ffffff"))
                        .quiet_zone(true)
                        .build();
                    format!(
                        "data:image/svg+xml;base64,{}",
                        STANDARD.encode(svg.as_bytes())
                    )
                })
                .unwrap_or_default();
            let qr_alt = copy("QR-код ссылки на квест", "QR code of the quest link");
            (link, data_uri, qr_alt)
        })
    } else {
        None
    };

    let init_for_unlock = init_data.clone();

    // Clone signals before rsx! so for-loops inside rsx! can capture them
    // without `let` (Dioxus 0.6 limitation).
    let mut selected_clone = selected.clone();
    let mut code_word_clone = code_word.clone();
    let mut result_clone = result.clone();

    // Pre-render quest cards as Fragment so `for` loops don't require 'static
    // lifetimes inside rsx! (Dioxus 0.6 limitation).
    // Clone signals before rsx! so for-loops inside rsx! can capture them
    // without `let` (Dioxus 0.6 limitation).
    let mut selected_clone = selected.clone();
    let mut code_word_clone = code_word.clone();
    let mut result_clone = result.clone();
    // Clone quest vectors before rsx! so the temporary ReadOnlySignal guard
    // does not get dropped while the QuestList component borrows it.
    let active_quests = active_prepared.read().clone();
    let completed_quests = completed_prepared.read().clone();

    rsx! {
        div {
            class: format!("profile-quests-page {}", crate::ui::lang::lang_class()),
            // ── App-shell header ──────────────────────────────────────
            div {
                class: "profile-quests-header",
                button {
                    class: "pq-back-btn",
                    "aria-label": "{copy(\"Назад\", \"Back\")}",
                    onclick: move |_| { navigator().push(crate::ui::routes::Route::Catalog {}); },
                    "← {copy(\"Главное меню\", \"Main menu\")}"
                }
                div { class: "pq-header-info",
                    h1 { class: "pq-title", "{copy(\"Квесты\", \"Quests\")}" }
                    p { class: "pq-subtitle", "{copy(\"Истории, которые открываются шаг за шагом\", \"Stories unlocked one stage at a time\")}" }
                }
            }

            // ── Loading / error / content ─────────────────────────────
            if *loading.read() {
                div {
                    class: "pq-loading",
                    p { "{copy(\"Загружаем квесты…\", \"Loading quests…\")}" }
                }
            } else if !error.read().is_empty() {
                div {
                    class: "pq-error",
                    p { class: "pq-error-title", "{copy(\"Ошибка\", \"Error\")}" }
                    p { class: "pq-error-msg", "{error.read()}" }
                    button {
                        class: "pq-retry-btn",
                        onclick: move |_| {
                            error.set(String::new());
                            loading.set(true);
                            let next = *reload.read() + 1;
                            reload.set(next);
                        },
                        "{copy(\"Повторить\", \"Retry\")}"
                    }
                }
            } else {
                // ── Active quests ─────────────────────────────────────
                section {
                    class: "pq-section",
                    h2 { class: "pq-section-title",
                        "{copy(\"Активные\", \"Active\")} · {active_prepared.read().len()}"
                    }
                    if active_prepared.read().is_empty() {
                        p { class: "pq-empty-msg", "{copy(\"Сейчас активных квестов нет\", \"No active quests right now\")}" }
                    }
                    QuestList {
                        quests: active_quests.clone(),
                        is_done: false,
                        selected: selected_clone,
                        code_word: code_word_clone,
                        result: result_clone,
                    }
                }

                // ── Completed quests ──────────────────────────────────
                section {
                    class: "pq-section",
                    style: "margin-top:26px;",
                    h2 { class: "pq-section-title",
                        "{copy(\"Завершённые\", \"Completed\")} · {completed_prepared.read().len()}"
                    }
                    if completed_prepared.read().is_empty() {
                        p { class: "pq-empty-msg", "{copy(\"Здесь появятся пройденные квесты\", \"Completed quests will stay here\")}" }
                    }
                    QuestList {
                        quests: completed_quests.clone(),
                        is_done: true,
                        selected: selected_clone,
                        code_word: code_word_clone,
                        result: result_clone,
                    }
                }
            }

            // ── Quest detail dialog ───────────────────────────────────
            if let Some(quest) = opened {
                div {
                    role: "dialog",
                    "aria-modal": "true",
                    "aria-label": "{opened_title}",
                    class: "pq-dialog-overlay",
                    onclick: move |_| selected.set(None),
                    div {
                        class: "pq-dialog",
                        onclick: move |e: Event<MouseData>| e.stop_propagation(),
                        if !quest.image_url.trim().is_empty() {
                            img {
                                src: "{quest.image_url}",
                                alt: "{opened_title}",
                                class: "pq-dialog-image",
                            }
                        }
                        div { class: "pq-dialog-body",
                            div { class: "pq-dialog-header",
                                h2 { class: "pq-dialog-title", "{opened_title}" }
                                button {
                                    class: "pq-dialog-close",
                                    "aria-label": "{copy(\"Закрыть\", \"Close\")}",
                                    onclick: move |_| selected.set(None),
                                    "×"
                                }
                            }
                            p { class: "pq-dialog-desc", "{opened_description}" }

                            // Share + QR buttons
                            div { class: "pq-dialog-actions",
                                button {
                                    class: "pq-btn pq-btn-share",
                                    onclick: move |_| {
                                        crate::ui::share::share_quest(quest.id);
                                    },
                                    "📣 {copy(\"Пригласить друга / Поделиться\", \"Invite a friend / Share\")}"
                                }
                                button {
                                    class: "pq-btn pq-btn-qr",
                                    "aria-label": "{copy(\"Показать QR-код квеста\", \"Show quest QR code\")}",
                                    onclick: move |_| { let next = !*show_qr.read(); show_qr.set(next); },
                                    "📱"
                                }
                            }
                            if let Some((link, data_uri, qr_alt)) = qr_block {
                                div { class: "pq-qr-panel",
                                    if data_uri.is_empty() {
                                        p { class: "pq-qr-error", "{copy(\"Не удалось построить QR-код\", \"Could not build the QR code\")}" }
                                    } else {
                                        img {
                                            src: "{data_uri}",
                                            alt: "{qr_alt}",
                                            class: "pq-qr-image",
                                        }
                                    }
                                    p { class: "pq-qr-hint", "{copy(\"Ссылка на квест — сканируй или скопируй\", \"Quest link — scan or copy\")}" }
                                    p { class: "pq-qr-link", "{link}" }
                                }
                            }

                            // Stages
                            for stage in quest.stages.iter() {
                                QuestStageItem { stage: stage.clone() }
                            }

                            // Unlock form
                            if !opened_completed {
                                if quest.locked {
                                    div { class: "pq-locked-note",
                                        "🔐 {copy(\"Квест закрыт кодовым словом\", \"This quest is locked with a code word\")}"
                                    }
                                    label { class: "pq-label", "{copy(\"Кодовое слово квеста\", \"Quest code word\")}" }
                                } else {
                                    if let Some(order) = quest.next_stage_order {
                                        div { class: "pq-locked-note",
                                            "🔐 {copy(\"Откройте этап\", \"Unlock stage\")} {order}"
                                        }
                                    }
                                    label { class: "pq-label", "{copy(\"Кодовое слово следующего этапа\", \"Next stage code word\")}" }
                                }
                                input {
                                    r#type: "password",
                                    autocomplete: "off",
                                    value: "{code_word}",
                                    placeholder: "••••••••",
                                    class: "pq-code-input",
                                    "aria-label": "{copy(\"Кодовое слово\", \"Code word\")}",
                                    oninput: move |e| code_word.set(e.value()),
                                    onkeydown: move |e| if e.key() == Key::Enter { e.prevent_default(); }
                                }
                                if !result.read().is_empty() {
                                    p {
                                        class: if result.read().starts_with('✓') { "pq-result pq-result-ok" } else { "pq-result pq-result-error" },
                                        "{result.read()}"
                                    }
                                }
                                button {
                                    disabled: *unlocking.read() || code_word.read().trim().is_empty(),
                                    class: "pq-btn pq-btn-unlock",
                                    onclick: move |_| {
                                        let id = quest.id;
                                        let entering = quest.locked;
                                        let init = init_for_unlock.clone();
                                        let word = code_word.read().clone();
                                        spawn(async move {
                                            unlocking.set(true);
                                            let action = if entering { "enter" } else { "unlock" };
                                            let url = format!("{}/api/profile-quests/{id}/{action}", api_base_url());
                                            let body = serde_json::json!({"code_word": word}).to_string();
                                            match crate::ui::api::http::post_json_authed(&url, &init, &body).await {
                                                Ok(text) => {
                                                    let value: serde_json::Value = serde_json::from_str(&text).unwrap_or_default();
                                                    if value.get("success").and_then(|v| v.as_bool()) == Some(true) {
                                                        result.set(format!("✓ {}", if entering { copy("Квест открыт", "Quest opened") } else { copy("Этап открыт", "Stage unlocked") }));
                                                        code_word.set(String::new());
                                                        TelegramApp::init().haptic_notification(HapticNotification::Success);
                                                        let next = { *reload.read() + 1 };
                                                        reload.set(next);
                                                    } else {
                                                        result.set(copy("Неверное кодовое слово", "Wrong code word").into());
                                                        TelegramApp::init().haptic_notification(HapticNotification::Error);
                                                    }
                                                }
                                                Err(_) => result.set(copy("Не удалось проверить слово. Попробуйте ещё раз.", "Could not check the word. Try again.").into()),
                                            }
                                            unlocking.set(false);
                                        });
                                    },
                                    if *unlocking.read() { "…" } else if quest.locked { "{copy(\"Открыть квест\", \"Open the quest\")}" } else { "{copy(\"Открыть следующий этап\", \"Unlock next stage\")}" }
                                }
                            }
                        }
                    }
                }

                // ── Delete quest confirmation ─────────────────────────
                if let Some((qid, qtitle)) = delete_target.read().clone() {
                    div {
                        role: "dialog",
                        "aria-modal": "true",
                        class: "pq-dialog-overlay",
                        onclick: move |_| delete_target.set(None),
                        div {
                            class: "pq-dialog pq-confirm-dialog",
                            onclick: move |e: Event<MouseData>| e.stop_propagation(),
                            h3 { class: "pq-confirm-title", "{copy(\"Удалить квест?\", \"Delete quest?\")}" }
                            p { class: "pq-confirm-msg", "{qtitle}" }
                            div { class: "pq-confirm-actions",
                                button {
                                    class: "pq-btn pq-btn-cancel",
                                    onclick: move |_| delete_target.set(None),
                                    "{copy(\"Отмена\", \"Cancel\")}"
                                }
                                button {
                                    class: "pq-btn pq-btn-delete",
                                    onclick: move |_| {
                                        let _ = qid;
                                        delete_target.set(None);
                                    },
                                    "{copy(\"Удалить\", \"Delete\")}"
                                }
                            }
                        }
                    }
                }

                // ── Delete stage confirmation ─────────────────────────
                if let Some((qid, sid, stitle)) = stage_delete_target.read().clone() {
                    div {
                        role: "dialog",
                        "aria-modal": "true",
                        class: "pq-dialog-overlay",
                        onclick: move |_| stage_delete_target.set(None),
                        div {
                            class: "pq-dialog pq-confirm-dialog",
                            onclick: move |e: Event<MouseData>| e.stop_propagation(),
                            h3 { class: "pq-confirm-title", "{copy(\"Удалить этап?\", \"Delete stage?\")}" }
                            p { class: "pq-confirm-msg", "{stitle}" }
                            div { class: "pq-confirm-actions",
                                button {
                                    class: "pq-btn pq-btn-cancel",
                                    onclick: move |_| stage_delete_target.set(None),
                                    "{copy(\"Отмена\", \"Cancel\")}"
                                }
                                button {
                                    class: "pq-btn pq-btn-delete",
                                    onclick: move |_| {
                                        let _ = qid;
                                        let _ = sid;
                                        stage_delete_target.set(None);
                                    },
                                    "{copy(\"Удалить\", \"Delete\")}"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

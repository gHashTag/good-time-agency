// Admin Mini-App — full CRUD for all product categories.
//
// Architecture: Optimistic UI (like Apollo).
// - Signal<Vec<T>> is the local cache (source of truth for rendering)
// - use_resource populates the cache on initial load
// - Mutations update the cache IMMEDIATELY (optimistic)
// - API requests happen in the background
// - On error, the cache change is rolled back
// - No full refetch after mutations = instant UI

use dioxus::prelude::*;
use serde::{Deserialize, Serialize};
use serde_json::json;
use std::cell::RefCell;
use std::sync::LazyLock;
use urlencoding;
use wasm_bindgen::JsCast;
use web_sys;

// Drop-in replacement for `LazyLock<reqwest::Client>`. The 54 call sites use
// the reqwest builder shape verbatim (.get/.post/.put/.delete().header().json().send())
// which `LocalClient` mirrors, so the diff is single-line. Saves ≈300 KB
// from the wasm bundle vs shipping reqwest itself.
static HTTP_CLIENT: LazyLock<crate::ui::api::local_client::LocalClient> =
    LazyLock::new(crate::ui::api::local_client::LocalClient::new);

// Synchronous in-memory cache for the admin token. Telegram CloudStorage is
// async, but most admin API calls (uploads, events, broadcasts, CRUD) need to
// read the token synchronously from async callbacks / non-render helpers. The
// cache is populated by login, by the CloudStorage loader, and by localStorage
// fallback reads. All reads go through `admin_token()`.
thread_local! {
    static ADMIN_TOKEN_CACHE: RefCell<String> = const { RefCell::new(String::new()) };
}

fn set_admin_token_cache(token: &str) {
    ADMIN_TOKEN_CACHE.with(|c| *c.borrow_mut() = token.to_string());
}

fn clear_admin_token_cache() {
    ADMIN_TOKEN_CACHE.with(|c| c.borrow_mut().clear());
}

use crate::trios::i18n::{
    t, T_BROADCAST, T_BROADCAST_BUTTON_TEXT, T_BROADCAST_NO_PRODUCT, T_BROADCAST_PHOTO,
    T_BROADCAST_PHOTO_HINT, T_BROADCAST_PREVIEW, T_BROADCAST_PRODUCT, T_BROADCAST_PRODUCT_NONE,
    T_BROADCAST_SELECT_CATALOG, T_BROADCAST_SEND, T_BROADCAST_SEND_TEST, T_BROADCAST_SENT,
    T_BROADCAST_TEST_SENT, T_BROADCAST_TEXT,
};
use crate::ui::api::context::api_base_url;
use crate::ui::api::types::{
    Accessory, BroadcastProduct, BroadcastRequest, Event as AdminEvent, EventBooking, Set, Strain,
    TeaProduct, Tour, TourRequest,
};
use crate::ui::components::{
    EmptyState, IdPicker, Modal, Skeleton, SkeletonShape, Toast, ToastContainer, ToastKind,
    VideoModal,
};
use crate::ui::screens::events_screen::parse_event_start;
use crate::ui::share::{product_deep_link, ProductKind};
use crate::ui::telegram::{
    use_telegram_id, use_telegram_id_or_admin, use_telegram_init_data,
    HapticNotification, TelegramApp,
};

/// Read the cached admin token. Order of precedence:
/// 1. In-memory cache (populated by CloudStorage loader / login).
/// 2. localStorage fallback (for plain-browser previews / older clients).
///    This is used for the first paint so the login screen doesn't flash
///    unnecessarily when a token is already cached in the browser.
///    Telegram Mini App WebViews do not reliably persist localStorage across
///    restarts, so the real auto-login source is CloudStorage, loaded async in
///    `AdminScreen`.
pub(crate) fn admin_token() -> String {
    #[cfg(target_arch = "wasm32")]
    {
        let cached = ADMIN_TOKEN_CACHE.with(|c| c.borrow().clone());
        if !cached.is_empty() && cached.len() <= 2048 {
            return cached;
        }
        let token = web_sys::window()
            .and_then(|w| w.local_storage().ok())
            .flatten()
            .and_then(|s| s.get_item("wwb_admin_token").ok())
            .flatten()
            .unwrap_or_default();
        if token.is_empty() || token.len() > 2048 {
            String::new()
        } else {
            ADMIN_TOKEN_CACHE.with(|c| *c.borrow_mut() = token.clone());
            token
        }
    }
    #[cfg(not(target_arch = "wasm32"))]
    {
        String::new()
    }
}

/// Persist the admin token to Telegram CloudStorage (primary) and localStorage
/// (fallback for plain-browser previews / older clients where CloudStorage is
/// unavailable). Telegram Mini App WebViews do not reliably persist localStorage
/// across restarts, so CloudStorage is required for auto-login to work.
#[cfg(target_arch = "wasm32")]
fn save_admin_token(token: &str, telegram_id: i64) {
    set_admin_token_cache(token);
    let tg = crate::ui::telegram::TelegramApp;
    tg.cloud_storage_set("wwb_admin_token", token);
    tg.cloud_storage_set("wwb_admin_telegram_id", &telegram_id.to_string());
    if let Some(window) = web_sys::window() {
        if let Ok(Some(storage)) = window.local_storage() {
            let _ = storage.set_item("wwb_admin_token", token);
            let _ = storage.set_item("wwb_admin_telegram_id", &telegram_id.to_string());
        }
    }
}

#[cfg(not(target_arch = "wasm32"))]
fn save_admin_token(_token: &str, _telegram_id: i64) {}

/// Remove the persisted admin token from both CloudStorage and localStorage.
#[cfg(target_arch = "wasm32")]
fn clear_admin_token() {
    clear_admin_token_cache();
    let tg = crate::ui::telegram::TelegramApp;
    tg.cloud_storage_remove("wwb_admin_token");
    tg.cloud_storage_remove("wwb_admin_telegram_id");
    if let Some(window) = web_sys::window() {
        if let Ok(Some(storage)) = window.local_storage() {
            let _ = storage.remove_item("wwb_admin_token");
            let _ = storage.remove_item("wwb_admin_telegram_id");
        }
    }
}

#[cfg(not(target_arch = "wasm32"))]
fn clear_admin_token() {}

#[derive(Clone)]
struct ToastItem {
    id: u64,
    message: String,
    kind: ToastKind,
}

fn push_toast(mut toasts: Signal<Vec<ToastItem>>, message: String, kind: ToastKind) {
    let id = js_sys::Date::now() as u64;
    toasts.write().push(ToastItem { id, message, kind });
    spawn(async move {
        gloo_timers::future::TimeoutFuture::new(4000).await;
        toasts.write().retain(|t| t.id != id);
    });
}

fn render_toasts(mut toasts: Signal<Vec<ToastItem>>) -> Element {
    let items = toasts.read().clone();
    if items.is_empty() {
        return rsx! {};
    }
    rsx! {
        ToastContainer {
            for toast in items {
                Toast {
                    key: "{toast.id}",
                    kind: toast.kind,
                    message: toast.message.clone(),
                    on_close: move |_| { toasts.write().retain(|t| t.id != toast.id); }
                }
            }
        }
    }
}

#[derive(Clone, Deserialize)]
struct AdminCheck {
    is_admin: bool,
    #[serde(default)]
    reason: Option<String>,
}

#[derive(Clone, Copy, PartialEq)]
enum Tab {
    Dashboard,
    Orders,
    ProfileQuests,
    Loyalty,
    Managers,
    Events,
    Tours,
    AgencyQuests,
    Broadcast,
    Ops,
}

// ── File upload helper ─────────────────────────────────────────

/// Result of an upload attempt.
/// - `Ok(Some(url))` — success, server returned a URL
/// - `Ok(None)` — user cancelled / didn't pick a file
/// - `Err(msg)` — server or network error; `msg` is a human-readable Russian string
async fn upload_file(accept: &str) -> Result<Option<String>, String> {
    let accept = accept.to_string();
    let init_data = use_telegram_init_data();
    let telegram_id = use_telegram_id().unwrap_or(0).to_string();
    let token = admin_token();
    if init_data.len() > 4096 {
        return Err("Ошибка загрузки: слишком длинные init_data".into());
    }
    if token.len() > 2048 {
        return Err("Ошибка загрузки: слишком длинный admin token".into());
    }
    fn js_escape(s: &str) -> String {
        s.replace('\\', "\\\\")
            .replace('\'', "\\'")
            .replace('"', "\\\"")
            .replace('`', "\\`")
            .replace('$', "\\$")
            .replace('\n', "\\n")
            .replace('\r', "\\r")
            .replace('\t', "\\t")
            .replace('\0', "\\0")
            .replace("</script>", "<\\/script>")
            .replace("</SCRIPT>", "<\\/SCRIPT>")
    }
    let token_js = js_escape(&token);
    let telegram_id_js = js_escape(&telegram_id);
    let init_data_js = js_escape(&init_data);
    let accept_js = js_escape(&accept);
    // JS resolves one of:
    //   ''                       — user cancelled (no file picked) or timeout
    //   <url>                    — success (plain URL string from server)
    //   'ERROR::<status>::<body>' — HTTP non-2xx; <status> is numeric, <body> truncated server text
    //   'ERROR::0::<message>'     — network/JS exception; <message> is err.message
    let js = format!(
        r#"
new Promise((resolve) => {{
    var input = document.createElement('input');
    input.type = 'file';
    input.accept = '{}';
    input.style.display = 'none';
    document.body.appendChild(input);
    var resolved = false;
    var cleanup = () => {{ try {{ document.body.removeChild(input); }} catch(e) {{}} }};
    input.onchange = async (e) => {{
        if (resolved) return;
        resolved = true;
        var file = e.target.files[0];
        if (!file) {{ cleanup(); resolve(''); return; }}
        var formData = new FormData();
        formData.append('file', file);
        try {{
            var baseUrl = window.location.origin;
            var resp = await fetch(baseUrl + '/api/upload', {{
                method: 'POST',
                body: formData,
                headers: {{
                    'X-Telegram-Init-Data': '{}',
                    'X-Admin-Telegram-Id': '{}',
                    'X-Admin-Token': '{}'
                }}
            }});
            if (!resp.ok) {{
                var bodyText = '';
                try {{ bodyText = await resp.text(); }} catch(_) {{}}
                if (bodyText && bodyText.length > 500) bodyText = bodyText.slice(0, 500) + '...';
                try {{
                    var parsed = JSON.parse(bodyText);
                    if (parsed && (parsed.error || parsed.message)) bodyText = parsed.error || parsed.message;
                }} catch(_) {{}}
                cleanup();
                resolve('ERROR::' + resp.status + '::' + bodyText);
                return;
            }}
            var text = await resp.text();
            var url = '';
            try {{ var data = JSON.parse(text); url = (data && data.url) || ''; }} catch(_) {{}}
            cleanup();
            if (!url) {{
                resolve('ERROR::' + resp.status + '::Пустой ответ сервера');
                return;
            }}
            resolve(url);
        }} catch(err) {{
            cleanup();
            var msg = (err && err.message) ? err.message : String(err);
            if (msg.length > 500) msg = msg.slice(0, 500) + '...';
            resolve('ERROR::0::' + msg);
        }}
    }};
    setTimeout(() => {{ if (!resolved) {{ resolved = true; cleanup(); resolve(''); }} }}, 120000);
    input.click();
}})
"#,
        accept_js, init_data_js, telegram_id_js, token_js
    );
    if js.len() > 100_000 {
        return Err("Ошибка загрузки: внутренний лимит JS".into());
    }
    let promise_val =
        js_sys::eval(&js).map_err(|_| "Ошибка загрузки: не удалось запустить JS".to_string())?;
    let promise = promise_val
        .dyn_into::<js_sys::Promise>()
        .map_err(|_| "Ошибка загрузки: некорректный Promise".to_string())?;
    let result = wasm_bindgen_futures::JsFuture::from(promise)
        .await
        .map_err(|_| "Ошибка загрузки: JS Promise отклонён".to_string())?;
    let raw = result
        .as_string()
        .ok_or_else(|| "Ошибка загрузки: неожиданный тип результата".to_string())?;
    if raw.is_empty() {
        return Ok(None);
    }
    if let Some(rest) = raw.strip_prefix("ERROR::") {
        let mut parts = rest.splitn(2, "::");
        let status = parts.next().unwrap_or("0");
        let body = parts.next().unwrap_or("");
        let trimmed = body.trim();
        return Err(if trimmed.is_empty() {
            format!("Ошибка загрузки: HTTP {}", status)
        } else {
            format!("Ошибка загрузки: HTTP {} — {}", status, trimmed)
        });
    }
    Ok(Some(raw))
}

async fn upload_image() -> Result<Option<String>, String> {
    upload_file("image/*").await
}
async fn upload_video() -> Result<Option<String>, String> {
    upload_file("video/*").await
}

// ── Main component ────────────────────────────────────────────

#[component]
pub fn AdminScreen() -> Element {
    let active_tab = use_signal(|| Tab::Dashboard);
    let build_version: &'static str = env!("BUILD_VERSION");

    // Admin auth, in two steps: a saved ADMIN_PASSWORD token first, then the
    // Telegram session.
    //
    // The token used to be the *only* accepted credential, because initData
    // is absent in a plain browser and confusing for a Telegram user who is
    // not in ADMIN_IDS — both still true, and both still land on the password
    // form. What it also did, though, was force an owner who opens the panel
    // from inside Telegram — already signed in, already listed in ADMIN_IDS,
    // already accepted by `check_admin` on the server — to type a password
    // anyway, on a WebView keyboard, every time CloudStorage lost the token.
    // The server has answered "yes, this is an admin" to that session all
    // along; the screen simply never asked.
    let password_token = use_signal(admin_token);
    let session_init_data = use_signal(use_telegram_init_data);

    // Cycle #171: load the durable token from Telegram CloudStorage async.
    // WebView localStorage is sandboxed and often does not survive app restart,
    // so the real persistent store for auto-login is CloudStorage. We paint the
    // localStorage-cached token immediately, then upgrade from CloudStorage
    // once it resolves.
    let mut cloud_token = password_token;
    use_future(move || async move {
        #[cfg(target_arch = "wasm32")]
        {
            let tg = TelegramApp;
            if let Some(token) = tg.cloud_storage_get("wwb_admin_token").await {
                if token.len() <= 2048 && !token.is_empty() {
                    set_admin_token_cache(&token);
                    cloud_token.set(token);
                }
            }
        }
    });

    let access_reload = use_signal(|| 0u32);
    let access = use_resource(move || {
        let _ = access_reload.read();
        let token = password_token.read().clone();
        let init = session_init_data.read().clone();
        async move {
            if token.is_empty() && init.is_empty() {
                return Err("no_token".to_string());
            }
            let base = api_base_url();
            // /api/admin/check still requires a telegram_id query param for the
            // diagnostics path (it is not used for auth when X-Admin-Token is
            // present, but Axum rejects the request without it).
            let url = format!("{}/api/admin/check?telegram_id=0", base);
            // Send whichever credentials this session has. `check_admin`
            // accepts either, so an owner inside Telegram needs no password
            // and a plain browser still works with one. The id in the query
            // string is not a credential — the server ignores it for auth and
            // reports back telegram_id 0.
            let resp = HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Admin-Token", token)
                .header("X-Telegram-Init-Data", init)
                .send()
                .await
                .map_err(|e| format!("send to {url}: {e}"))?;
            let status = resp.status();
            if status.is_success() {
                return resp
                    .json::<AdminCheck>()
                    .await
                    .map_err(|e| format!("json: {e}"));
            }
            let reason = resp
                .json::<AdminCheck>()
                .await
                .ok()
                .and_then(|c| c.reason)
                .unwrap_or_else(|| format!("http {}", status.as_u16()));
            Err(reason)
        }
    });

    rsx! {
        div { class: crate::ui::lang::lang_class(), style: "min-height:100vh;background:var(--card);color:var(--text2);padding:16px;padding-bottom:calc(96px + env(safe-area-inset-bottom));",
            h1 { style: "font-size:22px;color:#ff4757;margin-bottom:4px;", "🔧 Admin" }
            div { style: "font-size:10px;color:#64748b;margin-bottom:16px;font-family:monospace;", "v{build_version}" }
            match &*access.read() {
                Some(Ok(check)) if check.is_admin => rsx!(AdminPanel { active_tab, password_token }),
                _ => rsx!(AdminLoginScreen { password_token, access_reload }),
            }
        }
    }
}

#[component]
fn AdminLoginScreen(mut password_token: Signal<String>, mut access_reload: Signal<u32>) -> Element {
    // Cycle #171: restored the two-field login shape (Telegram ID + password)
    // that admins were used to.  The Telegram ID is optional metadata; the
    // real auth is still the shared ADMIN_PASSWORD.  Wrapped in a <form> with
    // a submit button so Enter/Tap works reliably in Telegram WebApp and
    // mobile browsers — the previous bare button missed taps in some WebViews.
    let mut admin_id = use_signal(String::new);
    let mut password = use_signal(String::new);
    let mut error = use_signal(String::new);
    let mut logging_in = use_signal(|| false);
    rsx! {
        div { style: "padding:30px 16px;text-align:center;",
            div { style: "font-size:48px;margin-bottom:12px;", "🔧" }
            h2 { style: "color:var(--text);font-size:18px;margin-bottom:8px;", "Вход в админку" }
            p { style: "color:#64748b;font-size:13px;line-height:1.5;max-width:300px;margin:0 auto;",
                "Введите Telegram ID и общий пароль администратора." }
            form {
                style: "margin-top:20px;max-width:300px;margin-left:auto;margin-right:auto;display:flex;flex-direction:column;gap:8px;",
                onsubmit: move |_| {
                    let pw = password.read().trim().to_string();
                    let id_str = admin_id.read().trim().to_string();
                    if pw.is_empty() { error.set("Введите пароль".into()); return; }
                    let id_parsed = id_str.parse::<i64>().unwrap_or(0);
                    logging_in.set(true);
                    error.set(String::new());
                    let mut token_signal = password_token;
                    let mut error2 = error;
                    let mut logging_in2 = logging_in;
                    spawn(async move {
                        let url = format!("{}/api/admin/login", api_base_url());
                        let res = HTTP_CLIENT.clone().post(&url)
                            .json(&serde_json::json!({"password": pw, "telegram_id": id_parsed}))
                            .send().await;
                        logging_in2.set(false);
                        match res {
                            Ok(r) if r.status().is_success() => {
                                if let Ok(data) = r.json::<serde_json::Value>().await {
                                    if let Some(token) = data["token"].as_str() {
                                        #[cfg(target_arch = "wasm32")]
                                        save_admin_token(token, id_parsed);
                                        token_signal.set(token.to_string());
                                        let new_reload = access_reload.read().wrapping_add(1);
                                        access_reload.set(new_reload);
                                    }
                                }
                            }
                            _ => { error2.set("Неверный пароль".into()); }
                        }
                    });
                },
                input { style: input_style(), r#type: "text", placeholder: "Ваш Telegram ID (число)",
                    "aria-label": "Telegram ID",
                    value: "{admin_id}", oninput: move |e| admin_id.set(e.value()) }
                input { style: input_style(), r#type: "password", placeholder: "Пароль админа",
                    "aria-label": "Пароль админа",
                    value: "{password}", oninput: move |e| password.set(e.value()) }
                if !error.read().is_empty() {
                    div { style: "color:#ff4757;font-size:12px;margin-top:4px;", "{error}" }
                }
                button {
                    r#type: "submit",
                    style: if *logging_in.read() { submit_btn_disabled_style() } else { submit_btn_style() },
                    disabled: *logging_in.read(),
                    if *logging_in.read() { "⏳..." } else { "🔑 Войти по паролю" }
                }
                button {
                    r#type: "button",
                    style: secondary_btn_style(),
                    onclick: move |_| {
                        #[cfg(target_arch = "wasm32")]
                        clear_admin_token();
                        password_token.set(String::new());
                        password.set(String::new());
                        admin_id.set(String::new());
                        let new_reload = access_reload.read().wrapping_add(1);
                        access_reload.set(new_reload);
                    },
                    "🧹 Сбросить сохранённый вход"
                }
            }
        }
    }
}

// ── Tab mount wrapper — brief skeleton when switching heavy tabs ─

#[component]
fn TabMount(tab: Tab, expected: Tab, children: Element) -> Element {
    let mut ready = use_signal(|| tab != expected);
    use_future(move || async move {
        if tab == expected {
            // Brief yield so the tab bar paints before heavy DOM drops
            gloo_timers::future::TimeoutFuture::new(40).await;
            ready.set(true);
        }
    });
    if tab == expected && ready() {
        rsx! { {children} }
    } else if tab == expected {
        rsx! {
            div { style: "
                min-height: 200px;
                display: flex; flex-direction: column;
                align-items: center; justify-content: center;
                gap: 12px; padding: 24px;
            ",
                div { style: "
                    width: 32px; height: 32px;
                    border: 3px solid var(--border);
                    border-top-color: var(--green-text);
                    border-radius: 50%;
                    animation: tab-spin 0.8s linear infinite;
                " }
                div { style: "font-size: 12px; color: #888;", "Загрузка вкладки…" }
                style { {r#"
                    @keyframes tab-spin {
                        to { transform: rotate(360deg); }
                    }
                "#} }
            }
        }
    } else {
        rsx! {}
    }
}

// ── Admin panel with tabs ─────────────────────────────────────

#[component]
fn AdminPanel(active_tab: Signal<Tab>, mut password_token: Signal<String>) -> Element {
    let tab_btn = |t: Tab, label: &str| -> Element {
        let is_active = *active_tab.read() == t;
        let label = label.to_string();
        rsx! {
            button {
                class: if is_active { "admin-tab active" } else { "admin-tab" },
                onclick: move |_| active_tab.set(t),
                "{label}"
            }
        }
    };
    let current = *active_tab.read();
    rsx! {
        div { class: "admin-page",
            // Top bar: logout on right
            div { class: "admin-toolbar",
                button {
                    class: "admin-btn secondary admin-btn-sm",
                    onclick: move |_| {
                        #[cfg(target_arch = "wasm32")]
                        clear_admin_token();
                        password_token.set(String::new());
                    },
                    "🚪 Выйти"
                }
            }
            // PHI LOOP tick 60 (owner order 2026-12-16): the legacy shop and
            // game tabs are out of the interface — Strains / Gear / Tea /
            // Sets / Acc.Sets / Tea Sets and the garden were the old bot's
            // catalogue. Data and API stay untouched (old orders reference
            // those products), only the navigation is gone.
            div { class: "admin-tab-bar",
                {tab_btn(Tab::Dashboard, "📊 Дашборд")}
                {tab_btn(Tab::Events, "📅 События")}
                {tab_btn(Tab::AgencyQuests, "🧭 Квесты")}
                {tab_btn(Tab::Orders, "📦 Заказы")}
                {tab_btn(Tab::Loyalty, "💎 Лояльность")}
                {tab_btn(Tab::ProfileQuests, "🎯 Квесты профиля")}
                {tab_btn(Tab::Managers, "👥 Менеджеры")}
                {tab_btn(Tab::Broadcast, "📣 Рассылка")}
                {tab_btn(Tab::Tours, "🗺 Туры")}
                {tab_btn(Tab::Ops, "🛠 Ops")}
            }
            match current {
                Tab::Dashboard => rsx!(TabMount { tab: current, expected: Tab::Dashboard, DashboardTab {} }),
                Tab::Orders => rsx!(TabMount { tab: current, expected: Tab::Orders, OrdersTab {} }),
                Tab::Ops => rsx!(TabMount { tab: current, expected: Tab::Ops, crate::ui::screens::admin_ops_screen::OpsTab {} }),
                Tab::ProfileQuests => rsx!(TabMount { tab: current, expected: Tab::ProfileQuests, crate::ui::screens::profile_quests_admin::ProfileQuestsAdmin {} }),
                Tab::Loyalty => rsx!(TabMount { tab: current, expected: Tab::Loyalty, LoyaltyTab {} }),
                Tab::Managers => rsx!(TabMount { tab: current, expected: Tab::Managers, ManagersTab {} }),
                Tab::Events => rsx!(TabMount { tab: current, expected: Tab::Events, EventsTab {} }),
                Tab::AgencyQuests => rsx!(TabMount { tab: current, expected: Tab::AgencyQuests, crate::ui::screens::quests_admin::QuestsAdmin {} }),
                Tab::Broadcast => rsx!(TabMount { tab: current, expected: Tab::Broadcast, BroadcastTab {} }),
                Tab::Tours => rsx!(TabMount { tab: current, expected: Tab::Tours, crate::ui::screens::tours_screen::ToursScreen {} }),
            }
        }
    }
}

// ── Shared UI helpers ─────────────────────────────────────────
// ── Shared UI helpers ─────────────────────────────────────────

fn auto_scroll_to_list() {
    let _ = js_sys::eval("setTimeout(()=>{var el=document.querySelector('[data-list]');if(el)el.scrollIntoView({behavior:'smooth'});},100);");
}

fn upload_error_style() -> &'static str {
    "margin-top:6px;padding:8px 10px;background:#2a0f15;color:#ff6b7a;border:1px solid #ff4757;border-radius:4px;font-size:12px;line-height:1.4;word-break:break-word;"
}

#[component]
pub(crate) fn ImageUpload(image_url: String, on_change: EventHandler<String>) -> Element {
    let mut uploading = use_signal(|| false);
    let mut error_msg = use_signal(String::new);
    let img_url = image_url.clone();
    rsx! {
        div { style: "display:flex;gap:6px;align-items:center;",
            input { style: "flex:1;{input_style()}", placeholder: "URL картинки", value: "{image_url}",
                oninput: move |e| on_change.call(e.value()) }
            if *uploading.read() {
                div { style: "padding:10px 12px;background:var(--bg2);color:#6699ff;border:1px dashed var(--border);border-radius:4px;font-size:13px;white-space:nowrap;", "⏳ Загрузка..." }
            } else {
                button { style: upload_btn_style(),
                    onclick: move |_| {
                        uploading.set(true);
                        error_msg.set(String::new());
                        spawn(async move {
                            let result = upload_image().await;
                            uploading.set(false);
                            match result {
                                Ok(Some(url)) => on_change.call(url),
                                Ok(None) => {}
                                Err(msg) => error_msg.set(msg),
                            }
                        });
                    },
                    "📷 Upload"
                }
            }
        }
        if !error_msg.read().is_empty() {
            div { style: upload_error_style(),
                "❌ {error_msg}"
                button {
                    style: "margin-left:8px;background:transparent;color:#ff6b7a;border:1px solid #ff4757;border-radius:3px;font-size:11px;padding:1px 6px;cursor:pointer;",
                    "aria-label": "Закрыть",
                    onclick: move |_| error_msg.set(String::new()),
                    "✕"
                }
            }
        }
        if !image_url.is_empty() && (image_url.starts_with("http://") || image_url.starts_with("https://") || (image_url.starts_with("/") && !image_url.starts_with("//"))) {
            div { style: "margin-top:4px;",
                img { src: "{image_url}", alt: "Превью", style: "width:64px;height:64px;object-fit:cover;border-radius:6px;border: 1px solid var(--border);cursor:pointer;", onclick: move |_| {
                    if img_url.starts_with("http://") || img_url.starts_with("https://") || (img_url.starts_with("/") && !img_url.starts_with("//")) {
                        let _ = web_sys::window().and_then(|w| w.open_with_url_and_target(&img_url, "_blank").ok());
                    }
                } }
            }
        }
    }
}

#[component]
pub(crate) fn VideoUpload(video_url: String, on_change: EventHandler<String>) -> Element {
    let mut uploading = use_signal(|| false);
    let mut error_msg = use_signal(String::new);
    rsx! {
        div { style: "display:flex;gap:6px;align-items:center;",
            input { style: "flex:1;{input_style()}", placeholder: "URL видео", value: "{video_url}",
                oninput: move |e| on_change.call(e.value()) }
            if *uploading.read() {
                div { style: "padding:10px 12px;background:var(--bg2);color:#6699ff;border:1px dashed var(--border);border-radius:4px;font-size:13px;white-space:nowrap;", "⏳ Загрузка..." }
            } else {
                button { style: upload_btn_style(),
                    onclick: move |_| {
                        uploading.set(true);
                        error_msg.set(String::new());
                        spawn(async move {
                            let result = upload_video().await;
                            uploading.set(false);
                            match result {
                                Ok(Some(url)) => on_change.call(url),
                                Ok(None) => {}
                                Err(msg) => error_msg.set(msg),
                            }
                        });
                    },
                    "🎥 Upload"
                }
            }
        }
        if !error_msg.read().is_empty() {
            div { style: upload_error_style(),
                "❌ {error_msg}"
                button {
                    style: "margin-left:8px;background:transparent;color:#ff6b7a;border:1px solid #ff4757;border-radius:3px;font-size:11px;padding:1px 6px;cursor:pointer;",
                    "aria-label": "Закрыть",
                    onclick: move |_| error_msg.set(String::new()),
                    "✕"
                }
            }
        }
        if !video_url.is_empty() {
            div { style: "margin-top:4px;",
                video { src: "{video_url}", controls: true, style: "width:120px;height:80px;object-fit:cover;border-radius:6px;border: 1px solid var(--border);" }
            }
        }
    }
}

fn render_search(mut search_query: Signal<String>) -> Element {
    rsx! {
        input {
            style: "width:100%;padding:8px 12px;background:var(--bg2);color:var(--text2);border: 1px solid var(--border);border-radius:4px;font-size:13px;margin-bottom:8px;",
            placeholder: "🔍 Поиск...",
            value: "{search_query}",
            oninput: move |e: Event<FormData>| search_query.set(e.value())
        }
    }
}

fn render_status(mut status: Signal<String>) -> Element {
    rsx! {
        if !status.read().is_empty() {
            {
                let msg = status.read().clone();
                let color = if msg.starts_with("✅") { "#39ff14" } else if msg.starts_with("❌") { "#ff4757" } else { "#39ff14" };
                rsx! {
                    div {
                        style: "padding:10px;background:{color}10;color:{color};font-size:13px;border-radius:4px;border:1px solid {color}30;display:flex;justify-content:space-between;align-items:center;margin-top:4px;",
                        span { "{msg}" }
                        button { style: "background:none;border:none;color:{color};cursor:pointer;font-size:16px;padding:0 4px;",
                            "aria-label": "Закрыть",
                            onclick: move |_| status.set(String::new()), "✕" }
                    }
                }
            }
        }
    }
}

#[component]
fn DeleteConfirmModal(
    target: Signal<Option<String>>,
    item_name: String,
    on_confirm: EventHandler<String>,
) -> Element {
    rsx! {
        Modal {
            open: target.read().is_some(),
            title: Some("Подтвердите удаление".to_string()),
            show_close: true,
            on_close: move |_| target.set(None),
            div { style: "padding:16px;text-align:center;",
                div { style: "font-size:32px;margin-bottom:8px;", "🗑️" }
                div { style: "color:var(--text2);font-size:14px;margin-bottom:16px;",
                    "Этот {item_name} будет удалён навсегда. Продолжить?"
                }
                div { style: "display:flex;gap:8px;justify-content:center;",
                    button { style: "padding:10px 20px;background:#ff4757;color:#fff;border:none;border-radius:4px;font-size:14px;cursor:pointer;font-weight:600;",
                        onclick: move |_| {
                            if let Some(id) = target.read().as_ref() {
                                on_confirm.call(id.clone());
                            }
                            target.set(None);
                        },
                        "Удалить"
                    }
                    button { style: cancel_btn_style(),
                        onclick: move |_| target.set(None),
                        "Отмена"
                    }
                }
            }
        }
    }
}

#[component]
fn FormCard(title: String, children: Element) -> Element {
    rsx! {
        div { style: "background:var(--bg2);padding:16px;border-radius:8px;margin-bottom:20px;border: 1px solid var(--border);",
            h3 { style: "color:var(--text);font-size:15px;margin-bottom:12px;", "{title}" }
            div { style: "display:flex;flex-direction:column;gap:8px;", {children} }
        }
    }
}

#[component]
fn ItemRow(
    name: String,
    sub: String,
    is_available: bool,
    image_url: Option<String>,
    #[props(default)] video_url: Option<String>,
    on_edit: EventHandler<()>,
    on_toggle: EventHandler<()>,
    on_delete: EventHandler<()>,
    #[props(default)] on_sotd: Option<EventHandler<()>>,
) -> Element {
    let badge = if is_available {
        ("#39ff14", "ВКЛ")
    } else {
        ("#666", "ВЫКЛ")
    };
    let toggle_icon = if is_available { "👁️" } else { "🚫" };
    let toggle_label = if is_available {
        "Скрыть"
    } else {
        "Показать"
    };
    let mut show_video = use_signal(|| false);
    let mut menu_open = use_signal(|| false);
    let thumb = match image_url.as_deref() {
        Some(url)
            if !url.is_empty()
                && (url.starts_with("http://")
                    || url.starts_with("https://")
                    || (url.starts_with("/") && !url.starts_with("//"))) =>
        {
            rsx! { img { src: "{url}", alt: "{name}", style: "width:28px;height:28px;object-fit:cover;border-radius:4px;border: 1px solid var(--border);flex-shrink:0;" } }
        }
        _ => {
            rsx! { div { style: "width:28px;height:28px;background:var(--bg2);border-radius:4px;display:flex;align-items:center;justify-content:center;flex-shrink:0;font-size:14px;", "📦" } }
        }
    };
    rsx! {
        div { style: "background:var(--bg2);padding:4px 6px;border-radius:6px;display:flex;align-items:center;gap:4px;flex-wrap:nowrap;overflow:hidden;",
            {thumb}
            div { style: "flex:1;min-width:0;overflow:hidden;cursor:pointer;",
                onclick: move |_| on_edit.call(()),
                div { style: "font-weight:600;font-size:12px;color:var(--text2);overflow:hidden;text-overflow:ellipsis;white-space:nowrap;", "{name}" }
                div { style: "font-size:10px;color:#64748b;margin-top:1px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;", "{sub}" }
            }
            span { style: "font-size:9px;padding:1px 4px;background:{badge.0}20;color:{badge.0};border-radius:8px;font-weight:600;flex-shrink:0;", "{badge.1}" }
            button { style: "flex-shrink:0;min-width:44px;min-height:44px;padding:8px;background:var(--bg2);color:var(--text2);border:none;border-radius:4px;font-size:16px;cursor:pointer;line-height:1;display:flex;align-items:center;justify-content:center;",
                "aria-label": "{toggle_label}",
                onclick: move |e: Event<MouseData>| { e.stop_propagation(); on_toggle.call(()); }, "{toggle_icon}" }
            button { style: "flex-shrink:0;min-width:44px;min-height:44px;padding:8px;background:#1a2a3a;color:var(--text2);border:none;border-radius:4px;font-size:18px;cursor:pointer;line-height:1;display:flex;align-items:center;justify-content:center;",
                "aria-label": "Действия",
                onclick: move |e: Event<MouseData>| { e.stop_propagation(); menu_open.set(true); }, "⋮" }
        }
        Modal {
            open: menu_open(),
            title: Some(name.clone()),
            show_close: true,
            on_close: move |_| menu_open.set(false),
            div { style: "display:flex;flex-direction:column;gap:8px;padding:8px 0;",
                button { style: "width:100%;padding:10px;background:var(--bg2);color:var(--text2);border:none;border-radius:4px;font-size:14px;cursor:pointer;text-align:left;",
                    onclick: move |_| { menu_open.set(false); on_edit.call(()); },
                    "✏️ Редактировать" }
                {if let Some(handler) = on_sotd {
                    rsx! {
                        button { style: "width:100%;padding:10px;background:#2a2a1a;color:#ffe600;border:none;border-radius:4px;font-size:14px;cursor:pointer;text-align:left;",
                            onclick: move |e: Event<MouseData>| { e.stop_propagation(); menu_open.set(false); handler.call(()); },
                            "🌟 Сорт дня" }
                    }
                } else {
                    rsx! {}
                }}
                {if let Some(ref url) = video_url {
                    let url = url.clone();
                    rsx! {
                        button { style: "width:100%;padding:10px;background:#1a2a3a;color:#4fc3f7;border:none;border-radius:4px;font-size:14px;cursor:pointer;text-align:left;",
                            onclick: move |e: Event<MouseData>| { e.stop_propagation(); menu_open.set(false); show_video.set(true); },
                            "▶️ Смотреть видео" }
                        {show_video().then(|| rsx! {
                            VideoModal { url: url.clone(), on_close: move |_| show_video.set(false) }
                        })}
                    }
                } else {
                    rsx! {}
                }}
                button { style: "width:100%;padding:10px;background:#3a1a1a;color:#ff8888;border:none;border-radius:4px;font-size:14px;cursor:pointer;text-align:left;",
                    onclick: move |_| { menu_open.set(false); on_delete.call(()); },
                    "🗑 Удалить" }
            }
        }
    }
}

// ── 7 NEW TABS ────────────────────────────────────────────────
// ══════════════════════════════════════════════════════════════

// ─── Dashboard ───────────────────────────────────────────────

#[derive(Debug, Clone, Deserialize)]
struct AdminStats {
    #[serde(default)]
    total_orders: i64,
    #[serde(default)]
    total_revenue: Option<f64>,
    #[serde(default)]
    top_strains: Option<Vec<serde_json::Value>>,
    #[serde(default)]
    active_strains: Option<i64>,
}

#[component]
fn DashboardTab() -> Element {
    let telegram_id = use_telegram_id().unwrap_or(0);
    let init_data = use_signal(use_telegram_init_data);
    let mut stats: Signal<Option<AdminStats>> = use_signal(|| None);
    let mut loading = use_signal(|| true);
    let mut error = use_signal(String::new);

    let _ = use_resource(move || {
        let init_data = init_data.read().clone();
        async move {
            let url = format!("{}/api/admin/stats", api_base_url());
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Telegram-Init-Data", init_data)
                .header("X-Admin-Token", admin_token())
                .header("X-Admin-Telegram-Id", telegram_id.to_string())
                .send()
                .await
            {
                Ok(resp) => {
                    if resp.status().is_success() {
                        match resp.json::<AdminStats>().await {
                            Ok(data) => {
                                stats.set(Some(data));
                            }
                            Err(e) => {
                                error.set(format!("Ошибка разбора: {e}"));
                            }
                        }
                    } else {
                        error.set(format!("HTTP {}", resp.status().as_u16()));
                    }
                }
                Err(e) => {
                    error.set(format!("Сеть: {e}"));
                }
            }
            loading.set(false);
            Some(())
        }
    });

    let stat_card = |label: &str, value: String, color_cls: &str| -> Element {
        let (label, color_cls) = (label.to_string(), color_cls.to_string());
        rsx! {
            div { class: "admin-stat-card {color_cls}",
                div { class: "value", "{value}" }
                div { class: "label", "{label}" }
            }
        }
    };

    rsx! {
        div { class: "admin-page",
            div { class: "admin-section",
                div {
                    h2 { class: "admin-section-title", "📊 Дашборд" }
                    p { class: "admin-card-meta", "Общая статистика за сегодня" }
                }
            }
            if *loading.read() {
                div { class: "admin-stats-grid",
                    for _ in 0..4 {
                        div { class: "admin-skeleton",
                            div { class: "admin-skeleton-avatar" }
                            div { class: "admin-skeleton-title" }
                            div { class: "admin-skeleton-text" }
                        }
                    }
                }
            } else if !error.read().is_empty() {
                div { class: "admin-card",
                    div { class: "admin-badge danger", "Ошибка загрузки: {error}" }
                    button { class: "admin-btn primary admin-btn-sm", onclick: move |_| { error.set(String::new()); }, "Повторить" }
                }
            } else if let Some(s) = stats.read().clone() {
                div { class: "admin-stats-grid",
                    {stat_card("Всего заказов", s.total_orders.to_string(), "cyan")}
                    {stat_card("Выручка (Бат)", s.total_revenue.map(|v| format!("{:.0}", v)).unwrap_or_else(|| "—".to_string()), "yellow")}
                    {stat_card("Активных страйнов", s.active_strains.unwrap_or(0).to_string(), "green")}
                    {stat_card("Клиентов", s.total_orders.to_string(), "purple")}
                }
                if let Some(top) = s.top_strains.clone() {
                    if !top.is_empty() {
                        div { class: "admin-card",
                            div { class: "admin-section",
                                h3 { class: "admin-card-title", "🌿 Топ страйнов" }
                            }
                            for item in top {
                                div { class: "admin-list-item",
                                    div { class: "admin-list-item-main",
                                        div { class: "admin-list-item-title", "{item[\"name\"].as_str().unwrap_or(\"-\")}" }
                                        div { class: "admin-list-item-sub", "Популярный товар" }
                                    }
                                    div { class: "admin-list-item-actions",
                                        div { class: "admin-badge success", "{item[\"count\"].as_i64().unwrap_or(0)}" }
                                    }
                                }
                            }
                        }
                    }
                }
                if stats.read().clone().is_none() && !*loading.read() {
                    div { class: "admin-empty-enhanced",
                        div { class: "icon", "📭" }
                        h3 { "Нет данных" }
                        p { "Статистика пока недоступна. Начните с заказов или событий." }
                    }
                }
            } else {
                div { class: "admin-empty-enhanced",
                    div { class: "icon", "📭" }
                    h3 { "Нет данных" }
                    p { "Статистика пока недоступна. Начните с заказов или событий." }
                }
            }
        }
    }
}

// ─── Orders ───────────────────────────────────────────────────

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
struct AdminOrder {
    id: String,
    #[serde(default)]
    telegram_id: Option<i64>,
    #[serde(default)]
    customer_name: Option<String>,
    #[serde(default)]
    customer_phone: Option<String>,
    #[serde(default)]
    customer_telegram: Option<String>,
    #[serde(default)]
    items: Vec<AdminOrderItem>,
    #[serde(default)]
    subtotal: f64,
    #[serde(default)]
    bonus_used: f64,
    #[serde(default)]
    stars_used: i64,
    total: f64,
    status: String,
    #[serde(default)]
    shop_id: Option<String>,
    #[serde(rename = "created_at", default)]
    created_at: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
struct AdminOrderItem {
    #[serde(default)]
    strain_id: Option<String>,
    #[serde(default)]
    strain_name: Option<String>,
    #[serde(default)]
    accessory_id: Option<String>,
    #[serde(default)]
    accessory_name: Option<String>,
    #[serde(default)]
    tea_id: Option<String>,
    #[serde(default)]
    tea_name: Option<String>,
    #[serde(default)]
    set_id: Option<String>,
    #[serde(default)]
    set_name: Option<String>,
    #[serde(default)]
    quantity: f64,
    /// A3: per-drink dine-in/takeaway.
    #[serde(default)]
    fulfillment: Option<String>,
}

#[derive(Debug, Deserialize)]
struct OrdersResp {
    orders: Vec<AdminOrder>,
}

/// Full delivery pipeline statuses. `completed` is kept as a legacy alias
/// for `delivered`.
const ORDER_PIPELINE: &[&str] = &[
    "pending",
    "confirmed",
    "preparing",
    "ready",
    "out_for_delivery",
    "delivered",
];

fn admin_status_label(status: &str) -> &str {
    match status {
        "pending" => "⏳ Ожидает",
        "confirmed" => "✓ Подтверждён",
        "preparing" => "🔥 Готовится",
        "ready" => "📦 Готов",
        "out_for_delivery" => "🚗 В доставке",
        "delivered" | "completed" => "✅ Выполнен",
        "cancelled" | "rejected" => "✖ Отменён",
        _ => status,
    }
}

fn admin_status_badge_class(status: &str) -> &'static str {
    match status {
        "pending" => "admin-badge warn",
        "confirmed" => "admin-badge info",
        "preparing" => "admin-badge info",
        "ready" => "admin-badge info",
        "out_for_delivery" => "admin-badge info",
        "delivered" | "completed" => "admin-badge success",
        "cancelled" | "rejected" => "admin-badge danger",
        _ => "admin-badge muted",
    }
}

/// Next status in the delivery pipeline, if the order is not terminal.
fn next_pipeline_status(status: &str) -> Option<&'static str> {
    let pos = ORDER_PIPELINE.iter().position(|&s| s == status);
    pos.and_then(|i| ORDER_PIPELINE.get(i + 1).copied())
}

fn is_terminal_status(status: &str) -> bool {
    matches!(status, "delivered" | "completed" | "rejected" | "cancelled")
}

#[component]
fn OrderDetailModal(order: AdminOrder, on_close: EventHandler<()>) -> Element {
    let status_label = admin_status_label(&order.status);
    let status_cls = admin_status_badge_class(&order.status);
    let suffix: String = order
        .id
        .chars()
        .rev()
        .take(4)
        .collect::<Vec<_>>()
        .into_iter()
        .rev()
        .collect();
    let order_title = format!(
        "Заказ #{}...{}",
        order.id.get(0..4).unwrap_or(&order.id),
        suffix
    );
    rsx! {
        div { style: "position:fixed;inset:0;background:rgba(0,0,0,0.8);display:flex;align-items:center;justify-content:center;z-index:2000;padding:16px;",
            onclick: move |_| on_close.call(()),
            div { style: "background:var(--bg2);border: 2px solid var(--border);border-radius:8px;max-width:480px;width:100%;max-height:90vh;overflow-y:auto;padding:20px;display:flex;flex-direction:column;gap:12px;",
                onclick: move |e: Event<MouseData>| e.stop_propagation(),
                div { style: "display:flex;justify-content:space-between;align-items:center;",
                    h3 { style: "margin:0;color:var(--text);font-size:17px;", "{order_title}" }
                    button { style: "background:none;border:none;color:#64748b;font-size:20px;cursor:pointer;", "aria-label": "Закрыть", onclick: move |_| on_close.call(()), "✕" }
                }
                div { style: "display:flex;align-items:center;gap:8px;",
                    span { class: "{status_cls}", "{status_label}" }
                    if let Some(ref dt) = order.created_at {
                        span { style: "font-size:12px;color:#64748b;", "{dt}" }
                    }
                }
                if let Some(ref name) = order.customer_name {
                    div { style: "display:flex;flex-direction:column;gap:4px;",
                        div { style: "font-size:14px;font-weight:600;color:var(--text2);", "👤 {name}" }
                        if let Some(ref phone) = order.customer_phone {
                            div { style: "font-size:13px;color:#64748b;", "📞 {phone}" }
                        }
                        if let Some(ref tg) = order.customer_telegram {
                            div { style: "font-size:13px;color:#64748b;", "📱 @{tg}" }
                        }
                    }
                }
                div { style: "border-top:1px solid var(--border);padding-top:12px;display:flex;flex-direction:column;gap:8px;",
                    h4 { style: "margin:0;color:#00e5ff;font-size:14px;", "📋 Товары" }
                    for item in order.items.clone() {
                        div { style: "display:flex;justify-content:space-between;align-items:center;background:var(--bg2);padding:8px 10px;border-radius:6px;",
                            span { style: "font-size:13px;color:var(--text2);",
                                {
                                    let name = item.strain_name.clone()
                                        .or(item.accessory_name.clone())
                                        .or(item.tea_name.clone())
                                        .or(item.set_name.clone())
                                        .unwrap_or_else(|| "Неизвестно".into());
                                    let f = match item.fulfillment.as_deref() {
                                        Some("dine_in") => " 🍽 на месте",
                                        Some("takeaway") => " 🥡 с собой",
                                        _ => "",
                                    };
                                    format!("{} × {:.0}{}", name, item.quantity, f)
                                }
                            }
                        }
                    }
                }
                div { style: "border-top:1px solid var(--border);padding-top:12px;display:flex;flex-direction:column;gap:4px;",
                    div { style: "display:flex;justify-content:space-between;font-size:13px;color:#64748b;",
                        span { "Подытог" }
                        span { "{order.subtotal:.0} Бат" }
                    }
                    if order.bonus_used > 0.0 {
                        div { style: "display:flex;justify-content:space-between;font-size:13px;color:#ffe600;",
                            span { "Бонусы" }
                            span { "-{order.bonus_used:.0} Бат" }
                        }
                    }
                    if order.stars_used > 0 {
                        div { style: "display:flex;justify-content:space-between;font-size:13px;color:#7dd3fc;",
                            span { "⭐ Stars" }
                            span { "-{order.stars_used} ฿" }
                        }
                    }
                    div { style: "display:flex;justify-content:space-between;font-size:16px;font-weight:700;color:var(--text);",
                        span { "Итого" }
                        span { "{order.total:.0} Бат" }
                    }
                }
                if let Some(ref shop) = order.shop_id {
                    div { style: "font-size:12px;color:#64748b;", "🏪 Магазин: {shop}" }
                }
            }
        }
    }
}

#[component]
fn OrdersTab() -> Element {
    let telegram_id = use_telegram_id().unwrap_or(0);
    let init_data = use_signal(use_telegram_init_data);
    let mut orders: Signal<Vec<AdminOrder>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut filter = use_signal(|| "all".to_string());
    let mut search = use_signal(String::new);
    let mut updating_id: Signal<Option<String>> = use_signal(|| None);
    let mut error = use_signal(String::new);
    let toasts: Signal<Vec<ToastItem>> = use_signal(Vec::new);
    let mut selected_order: Signal<Option<AdminOrder>> = use_signal(|| None);
    let mut offset = use_signal(|| 0i64);
    let mut limit = use_signal(|| 20i64);
    let reload = use_signal(|| 0u32);
    let mut auto_refresh = use_signal(|| true);
    let mut tick = use_signal(|| 0u32);
    let mut prev_pending_count = use_signal(|| 0usize);

    let _poll = use_resource(move || {
        let enabled = auto_refresh();
        async move {
            if !enabled {
                return Some(());
            }
            loop {
                gloo_timers::future::TimeoutFuture::new(10000).await;
                tick.set(tick() + 1);
            }
        }
    });

    let _ = use_resource(move || {
        let init_data = init_data.read().clone();
        let off = *offset.read();
        let lim = *limit.read();
        let _r = *reload.read();
        let _t = *tick.read();
        let toasts2 = toasts;
        async move {
            loading.set(true);
            let url = format!("{}/api/orders?limit={}&offset={}", api_base_url(), lim, off);
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Telegram-Init-Data", init_data)
                .header("X-Admin-Token", admin_token())
                .header("X-Admin-Telegram-Id", telegram_id.to_string())
                .send()
                .await
            {
                Ok(resp) if resp.status().is_success() => {
                    if let Ok(data) = resp.json::<OrdersResp>().await {
                        let new_pending =
                            data.orders.iter().filter(|o| o.status == "pending").count();
                        let old_pending = *prev_pending_count.read();
                        if new_pending > old_pending && old_pending > 0 {
                            let diff = new_pending - old_pending;
                            push_toast(
                                toasts2,
                                format!("🛎️ {} новых заказов!", diff),
                                ToastKind::Info,
                            );
                        }
                        prev_pending_count.set(new_pending);
                        orders.set(data.orders);
                    }
                }
                Ok(resp) => {
                    error.set(format!("HTTP {}", resp.status().as_u16()));
                }
                Err(e) => {
                    error.set(format!("Сеть: {e}"));
                }
            }
            loading.set(false);
            Some(())
        }
    });

    let filtered: Vec<AdminOrder> = {
        let f = filter.read().clone();
        let q = search.read().to_lowercase();
        orders
            .read()
            .iter()
            .filter(|o| {
                let status_ok = f == "all" || o.status == f;
                let search_ok = q.is_empty()
                    || o.id.to_lowercase().contains(&q)
                    || o.customer_name
                        .as_deref()
                        .unwrap_or("")
                        .to_lowercase()
                        .contains(&q)
                    || o.customer_telegram
                        .as_deref()
                        .unwrap_or("")
                        .to_lowercase()
                        .contains(&q);
                status_ok && search_ok
            })
            .cloned()
            .collect()
    };

    let count_by = |s: &str| -> usize {
        let s = s.to_string();
        orders.read().iter().filter(|o| o.status == s).count()
    };

    let export_csv = move || {
        let mut csv =
            "ID,Дата,Статус,Клиент,Телефон,Telegram,Товары,Подытог,Бонусы,Итого\n".to_string();
        for o in orders.read().iter() {
            let items_str = o
                .items
                .iter()
                .map(|i| {
                    i.strain_name
                        .clone()
                        .or(i.accessory_name.clone())
                        .or(i.tea_name.clone())
                        .or(i.set_name.clone())
                        .unwrap_or_else(|| "Неизвестно".into())
                })
                .collect::<Vec<_>>()
                .join("; ");
            let status_ru = admin_status_label(&o.status);
            csv.push_str(&format!(
                "\"{}\",\"{}\",\"{}\",\"{}\",\"{}\",\"{}\",\"{}\",{},{},{},{}\n",
                o.id.replace('"', "\"\""),
                o.created_at.as_deref().unwrap_or(""),
                status_ru,
                o.customer_name
                    .as_deref()
                    .unwrap_or("")
                    .replace('"', "\"\""),
                o.customer_phone.as_deref().unwrap_or(""),
                o.customer_telegram.as_deref().unwrap_or(""),
                items_str.replace('"', "\"\""),
                o.subtotal,
                o.bonus_used,
                o.stars_used,
                o.total,
            ));
        }
        #[cfg(target_arch = "wasm32")]
        {
            if let Some(window) = web_sys::window() {
                let arr = js_sys::Array::new();
                arr.push(&js_sys::JsString::from(csv).into());
                if let Ok(blob) = web_sys::Blob::new_with_str_sequence(&arr) {
                    if let Ok(url) = web_sys::Url::create_object_url_with_blob(&blob) {
                        if let Some(document) = window.document() {
                            if let Ok(a) = document.create_element("a") {
                                let _ = a.set_attribute("href", &url);
                                let _ = a.set_attribute("download", "orders.csv");
                                let _ = a.dyn_into::<web_sys::HtmlElement>().map(|el| el.click());
                            }
                        }
                        let _ = web_sys::Url::revoke_object_url(&url);
                    }
                }
            }
        }
    };

    rsx! {
        div {
            {render_toasts(toasts)}
            div { style: "display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;",
                h3 { class: "admin-card-title", style: "margin:0;", "📦 Заказы" }
                div { style: "display:flex;align-items:center;gap:8px;",
                    button {
                        style: "padding:6px 12px;background:#1a3a1a;color:var(--text);border:1px solid #2a5a2a;border-radius:4px;font-size:12px;cursor:pointer;",
                        onclick: move |_| export_csv(),
                        "📥 CSV"
                    }
                    label { style: "display:flex;align-items:center;gap:6px;cursor:pointer;font-size:12px;color:#64748b;",
                        input { r#type: "checkbox", checked: auto_refresh(),
                            onchange: move |e| auto_refresh.set(e.checked()) }
                        "🔄 Авто"
                    }
                }
            }
            if !error.read().is_empty() {
                div { class: "admin-badge danger", "{error}" }
            }
            // Filter bar
            div { class: "admin-filter-bar", style: "flex-wrap: wrap;",
                button {
                    class: if *filter.read() == "all" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("all".into()), "Все ({orders.read().len()})" }
                button {
                    class: if *filter.read() == "pending" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("pending".into()), "⏳ {count_by(\"pending\")}" }
                button {
                    class: if *filter.read() == "confirmed" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("confirmed".into()), "✓ {count_by(\"confirmed\")}" }
                button {
                    class: if *filter.read() == "preparing" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("preparing".into()), "🔥 {count_by(\"preparing\")}" }
                button {
                    class: if *filter.read() == "ready" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("ready".into()), "📦 {count_by(\"ready\")}" }
                button {
                    class: if *filter.read() == "out_for_delivery" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("out_for_delivery".into()), "🚗 {count_by(\"out_for_delivery\")}" }
                button {
                    class: if *filter.read() == "delivered" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("delivered".into()), "✅ {count_by(\"delivered\")}" }
                button {
                    class: if *filter.read() == "rejected" { "admin-btn primary admin-btn-sm" } else { "admin-btn secondary admin-btn-sm" },
                    onclick: move |_| filter.set("rejected".into()), "✖ {count_by(\"rejected\")}" }
            }
            input {
                class: "admin-input",
                placeholder: "🔍 Поиск по ID, имени, telegram...",
                value: "{search}",
                oninput: move |e| search.set(e.value())
            }
            if *loading.read() {
                div { style: "display:flex;flex-direction:column;gap:8px;",
                    for _ in 0..4 {
                        div { style: "background:var(--bg2);padding:8px 10px;border-radius:6px;display:flex;align-items:center;gap:6px;",
                            Skeleton { shape: SkeletonShape::Avatar }
                            div { style: "flex:1;display:flex;flex-direction:column;gap:4px;",
                                Skeleton { shape: SkeletonShape::Text, width: Some("60%".into()) }
                                Skeleton { shape: SkeletonShape::TextSm, width: Some("40%".into()) }
                            }
                        }
                    }
                }
            } else if filtered.is_empty() {
                EmptyState {
                    icon: "📦",
                    title: if *filter.read() == "all" { "Заказов нет".to_string() } else { "Нет заказов с таким статусом".to_string() },
                    description: "Заказы будут отображаться здесь",
                }
            } else {
                div {
                    for order in filtered.iter().cloned() {
                        {
                            let order_id = order.id.clone();
                            let order_id3 = order.id.clone();
                            let order_id_href = order.id.clone();
                            let status = order.status.clone();
                            let status3 = order.status.clone();
                            let init_data2 = init_data;
                            let status_label_str = admin_status_label(&order.status).to_string();
                            let status_badge_cls = admin_status_badge_class(&order.status);
                            let short_id: String = order.id.chars().rev().take(6).collect::<Vec<_>>().into_iter().rev().collect();
                            rsx! {
                                div { class: "admin-card", style: "cursor:pointer;",
                                    onclick: {
                                        let o = order.clone();
                                        move |_| selected_order.set(Some(o.clone()))
                                    },
                                    div { class: "admin-row",
                                        div { class: "admin-row-main",
                                            div { class: "admin-card-title", "#{short_id}" }
                                            if let Some(name) = order.customer_name.clone() {
                                                div { class: "admin-card-meta", "{name}"
                                                    if let Some(tg) = order.customer_telegram.clone() {
                                                        span { class: "admin-badge info", " @{tg}" }
                                                    }
                                                }
                                            }
                                        }
                                        span { class: "{status_badge_cls}",
                                            "{status_label_str}"
                                        }
                                    }
                                    div { class: "admin-badge success",
                                        "{order.total:.0}Б"
                                        if order.bonus_used > 0.0 {
                                            span { class: "admin-badge warn",
                                                "-{order.bonus_used:.0}Б бонусов"
                                            }
                                        }
                                        if order.stars_used > 0 {
                                            span { class: "admin-badge info",
                                                "-{order.stars_used}⭐"
                                            }
                                        }
                                    }
                                    div { class: "admin-row-actions",
                                        if let Some(next) = next_pipeline_status(&status) {
                                            button {
                                                class: "admin-btn secondary admin-btn-sm",
                                                disabled: updating_id.read().as_deref() == Some(&order_id),
                                                onclick: move |_| {
                                                    let oid = order_id.clone();
                                                    let id2 = init_data2.read().clone();
                                                    let next_status = next.to_string();
                                                    let next_label = admin_status_label(next).to_string();
                                                    updating_id.set(Some(oid.clone()));
                                                    let mut orders2 = orders;
                                                    let mut updating2 = updating_id;
                                                    let toasts2 = toasts;
                                                    spawn(async move {
                                                        let url = format!("{}/api/orders/{}/status", api_base_url(), oid);
                                                        let res = HTTP_CLIENT.clone().put(&url)
                                                            .header("X-Telegram-Init-Data", id2)
                                                            .header("X-Admin-Token", admin_token())
                                                            .header("X-Admin-Telegram-Id", telegram_id.to_string())
                                                            .json(&json!({"status": next_status}))
                                                            .send().await;
                                                        updating2.set(None);
                                                        match res {
                                                            Ok(r) if r.status().is_success() => {
                                                                if let Some(o) = orders2.write().iter_mut().find(|o| o.id == oid) { o.status = next_status.clone(); }
                                                                push_toast(toasts2, format!("→ {next_label}"), ToastKind::Success);
                                                            }
                                                            _ => { push_toast(toasts2, "Ошибка смены статуса".into(), ToastKind::Error); }
                                                        }
                                                    });
                                                },
                                                "→ {admin_status_label(next)}"
                                            }
                                        }
                                        if !is_terminal_status(&status3) {
                                            button {
                                                class: "admin-btn danger admin-btn-sm",
                                                onclick: move |_| {
                                                    let oid = order_id3.clone();
                                                    let id_c = init_data.read().clone();
                                                    let mut orders_c = orders;
                                                    let toasts_c = toasts;
                                                    spawn(async move {
                                                        let url = format!("{}/api/orders/{}/status", api_base_url(), oid);
                                                        let res = HTTP_CLIENT.clone().put(&url)
                                                            .header("X-Telegram-Init-Data", id_c)
                                                            .header("X-Admin-Token", admin_token())
                                                            .header("X-Admin-Telegram-Id", telegram_id.to_string())
                                                            .json(&json!({"status": "rejected"}))
                                                            .send().await;
                                                        match res {
                                                            Ok(r) if r.status().is_success() => {
                                                                if let Some(o) = orders_c.write().iter_mut().find(|o| o.id == oid) { o.status = "rejected".into(); }
                                                                push_toast(toasts_c, "Заказ отменён".into(), ToastKind::Success);
                                                            }
                                                            _ => { push_toast(toasts_c, "Ошибка отмены".into(), ToastKind::Error); }
                                                        }
                                                    });
                                                },
                                                "✖ Отмена"
                                            }
                                        }
                                        a {
                                            style: "padding:6px 12px;background:#1a3a1a;color:var(--text);border:1px solid #2a5a2a;border-radius:4px;font-size:12px;text-decoration:none;cursor:pointer;",
                                            href: "{api_base_url()}/api/orders/{order_id_href}/promptpay-qr",
                                            target: "_blank",
                                            "QR"
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                {
                    let page = (*offset.read() / (*limit.read()).max(1)) + 1;
                    let lim = *limit.read();
                    let has_prev = *offset.read() > 0;
                    let has_next = orders.read().len() >= lim as usize;
                    rsx! {
                        div { style: "display:flex;justify-content:center;align-items:center;gap:12px;margin-top:16px;",
                            button {
                                style: if !has_prev { "padding:8px 16px;background:var(--bg2);color:#64748b;border:none;border-radius:4px;font-size:13px;cursor:not-allowed;" } else { "padding:8px 16px;background:var(--bg2);color:var(--text2);border:none;border-radius:4px;font-size:13px;cursor:pointer;" },
                                disabled: !has_prev,
                                onclick: move |_| {
                                    let new_off = (*offset.read() - *limit.read()).max(0);
                                    offset.set(new_off);
                                },
                                "← Назад"
                            }
                            span { style: "font-size:13px;color:#64748b;", "Страница {page} (по {lim})" }
                            select {
                                style: "padding:6px 10px;background:var(--bg2);color:var(--text2);border: 1px solid var(--border);border-radius:4px;font-size:13px;",
                                value: "{lim}",
                                onchange: move |e| {
                                    if let Ok(v) = e.value().parse::<i64>() {
                                        limit.set(v);
                                        offset.set(0);
                                    }
                                },
                                option { value: "20", "20" }
                                option { value: "50", "50" }
                                option { value: "100", "100" }
                            }
                            button {
                                style: if !has_next { "padding:8px 16px;background:var(--bg2);color:#64748b;border:none;border-radius:4px;font-size:13px;cursor:not-allowed;" } else { "padding:8px 16px;background:var(--bg2);color:var(--text2);border:none;border-radius:4px;font-size:13px;cursor:pointer;" },
                                disabled: !has_next,
                                onclick: move |_| {
                                    let current = *offset.read();
                                    offset.set(current + *limit.read());
                                },
                                "Вперёд →"
                            }
                        }
                    }
                }
            }
            if let Some(o) = selected_order.read().clone() {
                OrderDetailModal { order: o.clone(), on_close: move |_| selected_order.set(None) }
            }
        }
    }
}

// ─── Loyalty ──────────────────────────────────────────────────

#[derive(Debug, Clone, Deserialize, PartialEq)]
struct LoyaltyTier {
    tier: String,
    name: String,
    min_points: i64,
    discount_percent: i64,
    #[serde(default)]
    icon: Option<String>,
    #[serde(default)]
    color: Option<String>,
}

#[derive(Debug, Clone, Deserialize, PartialEq)]
struct LeaderboardEntry {
    #[serde(default)]
    telegram_id: Option<i64>,
    #[serde(default)]
    first_name: Option<String>,
    #[serde(default)]
    total_spent: Option<f64>,
    #[serde(default)]
    tier: Option<String>,
}

#[derive(Debug, Deserialize)]
struct LoyaltyConfigResp {
    #[serde(default)]
    tiers: Vec<LoyaltyTier>,
}

#[derive(Debug, Deserialize)]
struct LeaderboardResp {
    #[serde(default)]
    leaderboard: Vec<LeaderboardEntry>,
}

#[component]
fn LoyaltyTab() -> Element {
    let telegram_id = use_telegram_id().unwrap_or(0);
    let init_data = use_signal(use_telegram_init_data);
    let mut tiers: Signal<Vec<LoyaltyTier>> = use_signal(Vec::new);
    let mut leaderboard: Signal<Vec<LeaderboardEntry>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut active_sub = use_signal(|| "config".to_string());
    let toasts: Signal<Vec<ToastItem>> = use_signal(Vec::new);

    let _ = use_resource(move || {
        let init_data = init_data.read().clone();
        async move {
            let base = api_base_url();
            // Fetch config/tiers
            if let Ok(resp) = HTTP_CLIENT
                .clone()
                .get(&format!("{}/api/loyalty/tiers", base))
                .header("X-Telegram-Init-Data", init_data.clone())
                .header("X-Admin-Token", admin_token())
                .header("X-Admin-Telegram-Id", telegram_id.to_string())
                .send()
                .await
            {
                if resp.status().is_success() {
                    if let Ok(data) = resp.json::<LoyaltyConfigResp>().await {
                        tiers.set(data.tiers);
                    }
                }
            }
            // Fetch leaderboard
            if let Ok(resp) = HTTP_CLIENT
                .clone()
                .get(&format!("{}/api/loyalty/leaderboard", base))
                .header("X-Telegram-Init-Data", init_data.clone())
                .header("X-Admin-Token", admin_token())
                .header("X-Admin-Telegram-Id", telegram_id.to_string())
                .send()
                .await
            {
                if resp.status().is_success() {
                    if let Ok(data) = resp.json::<LeaderboardResp>().await {
                        leaderboard.set(data.leaderboard);
                    }
                }
            }
            loading.set(false);
            Some(())
        }
    });

    rsx! {
        div {
            {render_toasts(toasts)}
            h3 { class: "admin-card-title", "💎 Лояльность" }
            div { class: "admin-subtabs",
                button {
                    class: if *active_sub.read() == "config" { "admin-subtab active" } else { "admin-subtab" },
                    onclick: move |_| active_sub.set("config".into()),
                    "🎟️ Тиры"
                }
                button {
                    class: if *active_sub.read() == "leaderboard" { "admin-subtab active" } else { "admin-subtab" },
                    onclick: move |_| active_sub.set("leaderboard".into()),
                    "🏆 Лидерборд"
                }
            }
            if *loading.read() {
                EmptyState { icon: "⏳".to_string(), title: "Загрузка...".to_string(), description: "Получаем данные с сервера".to_string() }
            } else if *active_sub.read() == "config" {
                if tiers.read().is_empty() {
                    div { class: "admin-empty", "Нет тиров" }
                } else {
                    div {
                        for tier in tiers.read().clone() {
                            div { class: "admin-row",
                                div { class: "admin-emoji-lg",
                                    "{tier.icon.clone().unwrap_or_else(|| \"💎\".to_string())}"
                                }
                                div { class: "admin-row-main",
                                    div { class: "admin-card-title", "{tier.name}" }
                                    div { class: "admin-card-meta",
                                        "От {tier.min_points} баллов • Скидка {tier.discount_percent}%"
                                    }
                                }
                                span { class: "admin-badge success",
                                    "{tier.tier}"
                                }
                            }
                        }
                    }
                }
            } else {
                // Leaderboard
                if leaderboard.read().is_empty() {
                    div { class: "admin-empty", "Лидерборд пустой" }
                } else {
                    div {
                        for (idx, entry) in leaderboard.read().clone().iter().enumerate() {
                            {
                                let medal = match idx {
                                    0 => "🥇",
                                    1 => "🥈",
                                    2 => "🥉",
                                    _ => "",
                                };
                                let name = entry.first_name.clone().unwrap_or_else(|| "Unknown".to_string());
                                let spent = entry.total_spent.unwrap_or(0.0);
                                let tier_label = entry.tier.clone().unwrap_or_default();
                                rsx! {
                                    div { class: "admin-row",
                                        div { class: "admin-medal",
                                            if medal.is_empty() {
                                                span { class: "admin-badge muted", "{idx+1}" }
                                            } else {
                                                "{medal}"
                                            }
                                        }
                                        div { class: "admin-row-main",
                                            div { class: "admin-card-title", "{name}" }
                                            div { class: "admin-card-meta", "{tier_label}" }
                                        }
                                        div { class: "admin-badge success",
                                            "{spent:.0}Б"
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
}

// ─── Managers ─────────────────────────────────────────────────

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
struct AdminManager {
    telegram_id: i64,
    #[serde(default)]
    name: Option<String>,
    #[serde(default)]
    username: Option<String>,
    #[serde(default)]
    ref_code: Option<String>,
    #[serde(default)]
    commission_rate: Option<f64>,
}

#[derive(Debug, Deserialize)]
struct ManagersResp {
    managers: Vec<AdminManager>,
}

#[component]
fn ManagersTab() -> Element {
    let telegram_id = use_telegram_id().unwrap_or(0);
    let init_data = use_signal(use_telegram_init_data);
    let mut managers: Signal<Vec<AdminManager>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut error = use_signal(String::new);
    let mut show_form = use_signal(|| false);
    let mut form_tg_id = use_signal(String::new);
    let mut form_name = use_signal(String::new);
    let mut form_commission = use_signal(|| "10".to_string());
    let mut submitting = use_signal(|| false);
    let toasts: Signal<Vec<ToastItem>> = use_signal(Vec::new);
    let reload = use_signal(|| 0u32);
    let mut selected_manager: Signal<Option<AdminManager>> = use_signal(|| None);

    let _ = use_resource(move || {
        let _ = reload.read();
        let init_data = init_data.read().clone();
        async move {
            let url = format!("{}/api/admin/managers", api_base_url());
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Telegram-Init-Data", init_data)
                .header("X-Admin-Token", admin_token())
                .header("X-Admin-Telegram-Id", telegram_id.to_string())
                .send()
                .await
            {
                Ok(resp) if resp.status().is_success() => match resp.json::<ManagersResp>().await {
                    Ok(data) => {
                        managers.set(data.managers);
                    }
                    Err(e) => {
                        error.set(format!("Ошибка разбора: {e}"));
                    }
                },
                Ok(resp) => {
                    error.set(format!("HTTP {}", resp.status().as_u16()));
                }
                Err(e) => {
                    error.set(format!("Сеть: {e}"));
                }
            }
            loading.set(false);
            Some(())
        }
    });

    rsx! {
        div {
            {render_toasts(toasts)}
            h3 { class: "admin-card-title", "👥 Менеджеры" }
            if !error.read().is_empty() {
                div { class: "admin-badge danger", "{error}" }
            }
            button {
                class: "admin-btn primary",
                class: "admin-btn-full",
                onclick: move |_| { let v = !*show_form.read(); show_form.set(v); },
                if *show_form.read() { "✖ Скрыть форму" } else { "+ Добавить менеджера" }
            }
            if *show_form.read() {
                div { class: "admin-card",
                    div { class: "admin-modal-title", "➕ Новый менеджер" }
                    div { class: "admin-form-group",
                        input { class: "admin-input", placeholder: "Telegram ID", value: "{form_tg_id}",
                            r#type: "number", oninput: move |e| form_tg_id.set(e.value()) }
                    }
                    div { class: "admin-form-group",
                        input { class: "admin-input", placeholder: "Имя", value: "{form_name}",
                            oninput: move |e| form_name.set(e.value()) }
                    }
                    div { class: "admin-form-group",
                        input { class: "admin-input", placeholder: "Commission % (напр. 10)", value: "{form_commission}",
                            r#type: "number", oninput: move |e| form_commission.set(e.value()) }
                    }
                    button {
                        class: if *submitting.read() { "admin-btn" } else { "admin-btn primary" },
                        disabled: *submitting.read(),
                        onclick: move |_| {
                            let tg_id_str = form_tg_id.read().trim().to_string();
                            let tg_id = match tg_id_str.parse::<i64>() {
                                Ok(v) => v,
                                Err(_) => { push_toast(toasts, "Неверный Telegram ID".into(), ToastKind::Error); return; }
                            };
                            let name = form_name.read().trim().to_string();
                            let commission = form_commission.read().trim().parse::<f64>().unwrap_or(10.0);
                            if !commission.is_finite() { push_toast(toasts, "Неверное значение комиссии".into(), ToastKind::Error); return; }
                            let id_data = init_data.read().clone();
                            submitting.set(true);
                            let mut submitting2 = submitting;
                            let mut show_form2 = show_form;
                            let toasts2 = toasts;
                            let mut reload2 = reload;
                            let mut form_tg_id2 = form_tg_id;
                            let mut form_name2 = form_name;
                            spawn(async move {
                                let body = json!({
                                    "telegram_id": tg_id,
                                    "name": if name.is_empty() { serde_json::Value::Null } else { name.into() },
                                    "commission_rate": commission,
                                });
                                let url = format!("{}/api/admin/managers", api_base_url());
                                let res = HTTP_CLIENT.clone().post(&url)
                                    .header("X-Telegram-Init-Data", id_data)
                                    .header("X-Admin-Token", admin_token())
                                    .header("X-Admin-Telegram-Id", telegram_id.to_string())
                                    .json(&body).send().await;
                                submitting2.set(false);
                                match res {
                                    Ok(r) if r.status().is_success() => {
                                        show_form2.set(false);
                                        form_tg_id2.set(String::new());
                                        form_name2.set(String::new());
                                        { let v = reload2.read().wrapping_add(1); reload2.set(v); }
                                        push_toast(toasts2, "✓ Менеджер добавлен".into(), ToastKind::Success);
                                    }
                                    _ => { push_toast(toasts2, "Ошибка сохранения".into(), ToastKind::Error); }
                                }
                            });
                        },
                        if *submitting.read() { "⏳ Сохранение..." } else { "💾 Сохранить" }
                    }
                }
            }
            if *loading.read() {
                EmptyState { icon: "⏳".to_string(), title: "Загрузка...".to_string(), description: "Получаем данные с сервера".to_string() }
            } else if managers.read().is_empty() {
                div { class: "admin-empty", "Нет менеджеров" }
            } else {
                div {
                    for mgr in managers.read().clone() {
                        {
                            let mgr_clone = mgr.clone();
                            rsx! {
                                div {
                                    class: "admin-card",
                                    style: "cursor:pointer;",
                                    onclick: move |_| { selected_manager.set(Some(mgr_clone.clone())); },
                                    div { class: "admin-card-title",
                                        "👤 {mgr.name.clone().unwrap_or_else(|| \"—\".to_string())}"
                                        if let Some(uname) = mgr.username.clone() {
                                            span { class: "admin-badge info",
                                                "(@{uname})"
                                            }
                                        }
                                    }
                                    div { class: "admin-card-meta",
                                        "Telegram ID: {mgr.telegram_id}"
                                        if let Some(rate) = mgr.commission_rate {
                                            span { class: "admin-badge warn", " • {rate}% комиссия" }
                                        }
                                        if let Some(ref_code) = mgr.ref_code.clone() {
                                            div { class: "admin-badge info",
                                                "Реф. код: {ref_code}"
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            if let Some(mgr) = selected_manager.read().clone() {
                ManagerDetailModal {
                    manager: mgr,
                    on_close: move |_| { selected_manager.set(None); },
                    init_data: init_data.read().clone(),
                }
            }
        }
    }
}

// ── ManagerDetailModal ────────────────────────────────────────

#[derive(Props, Clone, PartialEq)]
struct ManagerDetailModalProps {
    manager: AdminManager,
    on_close: EventHandler<()>,
    init_data: String,
}

#[component]
fn ManagerDetailModal(props: ManagerDetailModalProps) -> Element {
    let telegram_id = use_telegram_id().unwrap_or(0);
    let mgr = props.manager.clone();
    let mut editing = use_signal(|| false);
    let mut edit_name = use_signal(|| mgr.name.clone().unwrap_or_default());
    let mut edit_ref_code = use_signal(|| mgr.ref_code.clone().unwrap_or_default());
    let mut saving = use_signal(|| false);
    let stats_text = use_signal(|| "Загрузка...".to_string());
    let manager_id = mgr.telegram_id;
    let init_data = props.init_data.clone();

    // Fetch stats (endpoint may not exist yet — OK)
    let stats_signal = stats_text;
    let init_data2 = init_data.clone();
    use_effect(move || {
        let url = format!("{}/api/admin/managers/{}/stats", api_base_url(), manager_id);
        let id_data = init_data2.clone();
        spawn(async move {
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Telegram-Init-Data", id_data)
                .header("X-Admin-Token", admin_token())
                .header("X-Admin-Telegram-Id", telegram_id.to_string())
                .send()
                .await
            {
                Ok(r) if r.status().is_success() => {
                    if let Ok(text) = r.text().await {
                        stats_signal.clone().set(text);
                    }
                }
                _ => {}
            }
        });
    });

    rsx! {
        div {
            class: "admin-overlay",
            onclick: move |_| { props.on_close.call(()); },
            div {
                class: "admin-modal",
                onclick: move |e| { e.stop_propagation(); },
                // Header
                div { class: "admin-modal-header",
                    span { class: "admin-modal-title", "👤 Карточка менеджера" }
                    button {
                        class: "admin-modal-close",
                        "aria-label": "Закрыть",
                        onclick: move |_| { props.on_close.call(()); },
                        "✖"
                    }
                }
                // Info section
                if !*editing.read() {
                    div { class: "admin-form-group",
                        div { class: "admin-card-meta", "Telegram ID: {mgr.telegram_id}" }
                        div { class: "admin-card-meta",
                            "Имя: {mgr.name.clone().unwrap_or_else(|| \"—\".to_string())}"
                        }
                        div { class: "admin-card-meta",
                            "@{mgr.username.clone().unwrap_or_else(|| \"—\".to_string())}"
                        }
                        div { class: "admin-card-meta",
                            "Реф-код: {mgr.ref_code.clone().unwrap_or_else(|| \"—\".to_string())}"
                        }
                    }
                    // Stats section
                    div { class: "admin-card-title", "📊 Статистика" }
                    div { class: "admin-card-meta", "{stats_text}" }
                    // Actions
                    button {
                        class: "admin-btn secondary",
                        onclick: move |_| { editing.set(true); },
                        "✏️ Редактировать"
                    }
                } else {
                    // Edit mode
                    div { class: "admin-form-group",
                        input {
                            class: "admin-input",
                            placeholder: "Имя",
                            value: "{edit_name}",
                            oninput: move |e| edit_name.set(e.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        input {
                            class: "admin-input",
                            placeholder: "Реф-код",
                            value: "{edit_ref_code}",
                            oninput: move |e| edit_ref_code.set(e.value()),
                        }
                    }
                    div { class: "admin-row",
                        button {
                            class: if *saving.read() { "admin-btn" } else { "admin-btn primary" },
                            disabled: *saving.read(),
                            onclick: {
                                let init_data = init_data.clone();
                                let tg_id = mgr.telegram_id;
                                move |_| {
                                    let name = edit_name.read().trim().to_string();
                                    let ref_code = edit_ref_code.read().trim().to_string();
                                    let id_data = init_data.clone();
                                    saving.set(true);
                                    let mut saving2 = saving;
                                    let mut editing2 = editing;
                                    spawn(async move {
                                        let body = json!({
                                            "name": if name.is_empty() { serde_json::Value::Null } else { name.into() },
                                            "ref_code": if ref_code.is_empty() { serde_json::Value::Null } else { ref_code.into() },
                                        });
                                        let url = format!("{}/api/admin/managers/{}", api_base_url(), tg_id);
                                        let _ = HTTP_CLIENT.clone().put(&url)
                                            .header("X-Telegram-Init-Data", id_data)
                                            .header("X-Admin-Token", admin_token())
                                            .header("X-Admin-Telegram-Id", telegram_id.to_string())
                                            .json(&body).send().await;
                                        saving2.set(false);
                                        editing2.set(false);
                                    });
                                }
                            },
                            if *saving.read() { "⏳ Сохранение..." } else { "💾 Сохранить" }
                        }
                        button {
                            class: "admin-btn",
                            onclick: move |_| { editing.set(false); },
                            "❌ Отмена"
                        }
                    }
                }
            }
        }
    }
}

// ── Styles ────────────────────────────────────────────────────

fn input_style() -> &'static str {
    "padding:10px 12px;background:var(--bg2);color:var(--text2);border: 1px solid var(--border);border-radius:4px;font-size:14px;"
}
fn submit_btn_style() -> &'static str {
    "padding:12px;background:var(--text);color:var(--bg);border:none;border-radius:4px;font-weight:700;font-size:14px;cursor:pointer;margin-top:4px;"
}
fn submit_btn_disabled_style() -> &'static str {
    "padding:12px;background:#666;color:#999;border:none;border-radius:4px;font-weight:700;font-size:14px;cursor:not-allowed;margin-top:4px;"
}
fn upload_btn_style() -> &'static str {
    "padding:10px 12px;background:var(--bg2);color:#6699ff;border:1px dashed #6699ff;border-radius:4px;font-size:13px;cursor:pointer;white-space:nowrap;"
}
fn list_title_style() -> &'static str {
    "color:#64748b;font-size:13px;margin:16px 0 8px;text-transform:uppercase;letter-spacing:1px;"
}
fn en_section_style() -> &'static str {
    "padding:6px 0 2px;color:#6699ff;font-size:12px;font-weight:600;border-top:1px solid var(--border);margin-top:4px;"
}
fn cancel_btn_style() -> &'static str {
    "padding:10px;background:var(--bg2);color:var(--text2);border:none;border-radius:4px;font-weight:600;font-size:13px;cursor:pointer;margin-top:4px;"
}
fn secondary_btn_style() -> &'static str {
    "padding:10px;background:var(--bg2);color:#64748b;border: 1px solid var(--border);border-radius:4px;font-weight:600;font-size:13px;cursor:pointer;margin-top:8px;"
}
fn danger_btn_style() -> &'static str {
    "padding:10px;background:#ff4757;color:#fff;border:none;border-radius:4px;font-weight:600;font-size:13px;cursor:pointer;margin-top:4px;"
}
fn edit_card_style() -> &'static str {
    "background:var(--bg2);border:1px solid #6699ff;border-radius:8px;padding:12px;display:flex;flex-direction:column;gap:8px;"
}
fn edit_header_style() -> &'static str {
    "color:#6699ff;font-size:13px;font-weight:700;text-transform:uppercase;letter-spacing:1px;"
}
fn textarea_style() -> &'static str {
    "padding:10px 12px;background:var(--bg2);color:var(--text2);border: 1px solid var(--border);border-radius:4px;font-size:14px;min-height:80px;resize:vertical;font-family:inherit;"
}

// ── Events admin tab ─────────────────────────────────────────────

#[component]
fn EventsTab() -> Element {
    let telegram_id = use_telegram_id().unwrap_or(0);
    let init_data = use_signal(use_telegram_init_data);
    let mut cache: Signal<Vec<AdminEvent>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut reload = use_signal(|| 0u32);
    let toasts: Signal<Vec<ToastItem>> = use_signal(Vec::new);
    let mut search_query = use_signal(String::new);

    let mut title = use_signal(String::new);
    let mut title_en = use_signal(String::new);
    let mut title_he = use_signal(String::new);
    let mut description = use_signal(String::new);
    let mut description_en = use_signal(String::new);
    let mut description_he = use_signal(String::new);
    let mut starts_at = use_signal(String::new);
    let mut ends_at = use_signal(String::new);
    let mut location_text = use_signal(String::new);
    let mut image_url = use_signal(String::new);
    let mut video_url = use_signal(String::new);
    let mut photos: Signal<Vec<String>> = use_signal(Vec::new);
    let mut max_seats = use_signal(String::new);
    let mut price_baht = use_signal(String::new);
    let mut price_stars = use_signal(String::new);
    let mut is_public = use_signal(|| true);
    let mut is_secret = use_signal(|| false);
    let mut confirmation_required = use_signal(|| false);
    let mut hidden_location = use_signal(|| false);
    let mut location_lat = use_signal(String::new);
    let mut location_lon = use_signal(String::new);
    let mut place_id = use_signal(String::new);
    let mut editing_id: Signal<Option<String>> = use_signal(|| None);
    let mut delete_target_id: Signal<Option<String>> = use_signal(|| None);
    let mut submitting = use_signal(|| false);

    let mut booking_target: Signal<Option<AdminEvent>> = use_signal(|| None);
    let mut bookings: Signal<Vec<EventBooking>> = use_signal(Vec::new);
    let mut bookings_loading = use_signal(|| false);
    // Result of the "send guest list to Telegram" action, shown under the button.
    let send_list_status = use_signal(String::new);

    fn admin_event_headers(init: String, telegram_id: i64) -> Vec<(&'static str, String)> {
        vec![
            ("X-Telegram-Init-Data", init),
            ("X-Admin-Token", admin_token()),
            ("X-Admin-Telegram-Id", telegram_id.to_string()),
        ]
    }

    let clear_form = use_callback(move |()| {
        title.set(String::new());
        title_en.set(String::new());
        title_he.set(String::new());
        description.set(String::new());
        description_en.set(String::new());
        description_he.set(String::new());
        starts_at.set(String::new());
        ends_at.set(String::new());
        location_text.set(String::new());
        image_url.set(String::new());
        video_url.set(String::new());
        photos.set(Vec::new());
        max_seats.set(String::new());
        price_baht.set(String::new());
        price_stars.set(String::new());
        is_public.set(true);
        is_secret.set(false);
        confirmation_required.set(false);
        hidden_location.set(false);
        location_lat.set(String::new());
        location_lon.set(String::new());
        place_id.set(String::new());
        editing_id.set(None);
    });

    let _ = use_resource(move || {
        let _ = reload.read();
        let init = init_data.read().clone();
        async move {
            let url = format!("{}/api/admin/events", api_base_url());
            if let Ok(resp) = HTTP_CLIENT
                .clone()
                .get(&url)
                .headers(admin_event_headers(init, telegram_id))
                .send()
                .await
            {
                if let Ok(data) = resp.json::<serde_json::Value>().await {
                    let events = data
                        .get("events")
                        .and_then(|v| v.as_array())
                        .map(|arr| {
                            arr.iter()
                                .filter_map(|v| serde_json::from_value(v.clone()).ok())
                                .collect::<Vec<AdminEvent>>()
                        })
                        .unwrap_or_default();
                    cache.set(events);
                }
            }
            loading.set(false);
            Some(())
        }
    });

    let load_bookings = use_callback(move |event_id: String| {
        bookings_loading.set(true);
        let init = init_data.read().clone();
        spawn(async move {
            let url = format!(
                "{}/api/admin/events/{}/bookings",
                api_base_url(),
                urlencoding::encode(&event_id)
            );
            let mut list = Vec::new();
            if let Ok(resp) = HTTP_CLIENT
                .clone()
                .get(&url)
                .headers(admin_event_headers(init, telegram_id))
                .send()
                .await
            {
                if let Ok(data) = resp.json::<serde_json::Value>().await {
                    list = data
                        .get("bookings")
                        .and_then(|v| v.as_array())
                        .map(|arr| {
                            arr.iter()
                                .filter_map(|v| serde_json::from_value(v.clone()).ok())
                                .collect::<Vec<EventBooking>>()
                        })
                        .unwrap_or_default();
                }
            }
            bookings.set(list);
            bookings_loading.set(false);
        });
    });

    let create_or_update = move |_| {
        if title.read().trim().is_empty() || starts_at.read().trim().is_empty() {
            push_toast(
                toasts,
                "Название и дата обязательны".into(),
                ToastKind::Error,
            );
            return;
        }
        // Build the timestamps BEFORE `submitting` is latched: an early return
        // past that point would leave the Save button disabled for good.
        //
        // Admin input is interpreted as Asia/Bangkok (UTC+7), not browser local
        // time. The conversion is shared and tested (`trios::calendar`) rather
        // than a `format!` here — a datetime-local value carrying seconds used
        // to be concatenated into an unparseable timestamp and rejected by the
        // server with an error nobody could see.
        const SHOP_OFFSET: &str = "+07:00";
        let starts_at_api =
            match crate::trios::calendar::datetime_local_to_rfc3339(&starts_at.read(), SHOP_OFFSET)
            {
                Some(s) => s,
                None => {
                    push_toast(
                        toasts,
                        format!("Не понял дату начала: «{}»", starts_at.read()),
                        ToastKind::Error,
                    );
                    return;
                }
            };
        let ends_at_raw = ends_at.read().trim().to_string();
        let ends_at_api = if ends_at_raw.is_empty() {
            None
        } else {
            match crate::trios::calendar::datetime_local_to_rfc3339(&ends_at_raw, SHOP_OFFSET) {
                Some(s) => Some(s),
                None => {
                    push_toast(
                        toasts,
                        format!("Не понял дату окончания: «{ends_at_raw}»"),
                        ToastKind::Error,
                    );
                    return;
                }
            }
        };

        submitting.set(true);
        let init = init_data.read().clone();
        // "Add" opens the modal with editing_id = Some(""), so treat an empty id as create.
        let id_opt = editing_id.read().clone().filter(|id| !id.is_empty());
        // Snapshot form values for optimistic cache update after API success.
        let title_clone = title.read().clone();
        let title_en_clone = title_en.read().clone();
        let title_he_clone = title_he.read().clone();
        let description_clone = description.read().clone();
        let description_en_clone = description_en.read().clone();
        let description_he_clone = description_he.read().clone();
        let location_text_clone = location_text.read().clone();
        let image_url_clone = image_url.read().clone();
        let video_url_clone = video_url.read().clone();
        let photos_clone = photos.read().clone();
        let max_seats_clone = max_seats.read().clone();
        let price_baht_clone = price_baht.read().clone();
        let price_stars_clone = price_stars.read().clone();
        let is_public_clone = *is_public.read();
        let body = json!({
            "title": title.read().clone(),
            "title_en": if title_en.read().trim().is_empty() { serde_json::Value::Null } else { title_en.read().clone().into() },
            "title_he": if title_he.read().trim().is_empty() { serde_json::Value::Null } else { title_he.read().clone().into() },
            "description": if description.read().trim().is_empty() { serde_json::Value::Null } else { description.read().clone().into() },
            "description_en": if description_en.read().trim().is_empty() { serde_json::Value::Null } else { description_en.read().clone().into() },
            "description_he": if description_he.read().trim().is_empty() { serde_json::Value::Null } else { description_he.read().clone().into() },
            // Reuse the values validated above — building them a second time
            // here let the request and the optimistic cache entry drift apart.
            "starts_at": starts_at_api.clone(),
            "ends_at": match ends_at_api.clone() { Some(s) => serde_json::Value::String(s), None => serde_json::Value::Null },
            "location_text": if location_text.read().trim().is_empty() { serde_json::Value::Null } else { location_text.read().clone().into() },
            "image_url": if image_url.read().trim().is_empty() { serde_json::Value::Null } else { image_url.read().clone().into() },
            "video_url": if video_url.read().trim().is_empty() { serde_json::Value::Null } else { video_url.read().clone().into() },
            "photos": serde_json::Value::Array(photos.read().iter().map(|s| serde_json::Value::String(s.clone())).collect()),
            "max_seats": if max_seats.read().trim().is_empty() { serde_json::Value::Null } else { max_seats.read().parse::<i32>().unwrap_or(0).into() },
            "price_baht": if price_baht.read().trim().is_empty() { serde_json::Value::Null } else { price_baht.read().parse::<f64>().unwrap_or(0.0).into() },
            "price_stars": if price_stars.read().trim().is_empty() { serde_json::Value::Null } else { price_stars.read().parse::<i64>().unwrap_or(0).into() },
            "is_public": *is_public.read(),
            "is_secret": *is_secret.read(),
            "confirmation_required": *confirmation_required.read(),
            "hidden_location": *hidden_location.read(),
            "location_lat": location_lat.read().parse::<f64>().ok(),
            "location_lon": location_lon.read().parse::<f64>().ok(),
            "place_id": if place_id.read().trim().is_empty() { serde_json::Value::Null } else { place_id.read().clone().into() },
        });
        spawn(async move {
            let base = api_base_url();
            let res = if let Some(ref id) = id_opt {
                let url = format!("{}/api/admin/events/{}", base, urlencoding::encode(id));
                HTTP_CLIENT
                    .clone()
                    .put(&url)
                    .headers(admin_event_headers(init, telegram_id))
                    .json(&body)
                    .send()
                    .await
            } else {
                let url = format!("{}/api/admin/events", base);
                HTTP_CLIENT
                    .clone()
                    .post(&url)
                    .headers(admin_event_headers(init, telegram_id))
                    .json(&body)
                    .send()
                    .await
            };
            submitting.set(false);
            match res {
                Ok(r) if r.status().is_success() => {
                    let is_create = id_opt.is_none();
                    let returned_id = if is_create {
                        r.json::<serde_json::Value>()
                            .await
                            .ok()
                            .and_then(|v| v.get("id").and_then(|i| i.as_str()).map(String::from))
                    } else {
                        id_opt.clone()
                    };
                    clear_form.call(());
                    // Optimistic refresh: rebuild the cache entry from form values
                    // so the event appears immediately without waiting for use_resource.
                    cache.with_mut(|list| {
                        let empty_or_none = |s: &str| {
                            if s.trim().is_empty() {
                                None
                            } else {
                                Some(s.to_string())
                            }
                        };
                        let new_event = AdminEvent {
                            id: returned_id.unwrap_or_default(),
                            title: title_clone.clone(),
                            title_en: empty_or_none(&title_en_clone),
                            title_he: empty_or_none(&title_he_clone),
                            description: empty_or_none(&description_clone),
                            description_en: empty_or_none(&description_en_clone),
                            description_he: empty_or_none(&description_he_clone),
                            starts_at: starts_at_api.clone(),
                            ends_at: ends_at_api.clone().filter(|s| !s.is_empty()),
                            location_text: empty_or_none(&location_text_clone),
                            image_url: empty_or_none(&image_url_clone),
                            video_url: empty_or_none(&video_url_clone),
                            photos: photos_clone.clone(),
                            videos: if video_url_clone.trim().is_empty() {
                                vec![]
                            } else {
                                vec![video_url_clone.clone()]
                            },
                            max_seats: max_seats_clone.parse::<i32>().ok(),
                            price_baht: price_baht_clone.parse::<f64>().ok(),
                            price_stars: price_stars_clone.parse::<i64>().ok(),
                            is_public: is_public_clone,
                            is_secret: *is_secret.read(),
                            confirmation_required: *confirmation_required.read(),
                            hidden_location: *hidden_location.read(),
                            location_lat: location_lat.read().parse::<f64>().ok(),
                            location_lon: location_lon.read().parse::<f64>().ok(),
                            place_id: Some(place_id.read().clone()),
                            seats_taken: 0,
                            seats_available: max_seats_clone.parse::<i32>().ok(),
                            created_at: None,
                        };
                        if let Some(existing) = id_opt {
                            if let Some(idx) = list.iter().position(|e| e.id == existing) {
                                list[idx] = new_event;
                                return;
                            }
                        }
                        list.push(new_event);
                    });
                    let next = *reload.read() + 1;
                    reload.set(next);
                    push_toast(toasts, "Сохранено".into(), ToastKind::Success);
                }
                // The server already explains itself — `validate_event_request`
                // returns messages like "starts_at не ISO-8601" or
                // "photos[2] невалиден". Collapsing every failure into a bare
                // "Ошибка сохранения" threw that away and left a failed save
                // undiagnosable from either end. Show status + reason.
                Ok(r) => {
                    let status = r.status().as_u16();
                    let body = r.text().await.unwrap_or_default();
                    let reason = body.trim();
                    let msg = if reason.is_empty() {
                        format!("Ошибка сохранения ({status})")
                    } else {
                        // Bodies are short validation strings; cap anyway so a
                        // stray HTML error page cannot fill the screen.
                        let short: String = reason.chars().take(300).collect();
                        format!("Ошибка сохранения ({status}): {short}")
                    };
                    push_toast(toasts, msg, ToastKind::Error);
                }
                Err(e) => {
                    push_toast(
                        toasts,
                        format!("Сеть недоступна, событие не сохранено: {e}"),
                        ToastKind::Error,
                    );
                }
            }
        });
    };

    let confirm_delete = move |_| {
        let id = delete_target_id.read().clone();
        if let Some(id) = id {
            let init = init_data.read().clone();
            delete_target_id.set(None);
            spawn(async move {
                let url = format!(
                    "{}/api/admin/events/{}",
                    api_base_url(),
                    urlencoding::encode(&id)
                );
                match HTTP_CLIENT
                    .clone()
                    .delete(&url)
                    .headers(admin_event_headers(init, telegram_id))
                    .send()
                    .await
                {
                    Ok(r) if r.status().is_success() => {
                        let next = *reload.read() + 1;
                        reload.set(next);
                        push_toast(toasts, "Удалено".into(), ToastKind::Success);
                    }
                    _ => {
                        push_toast(toasts, "Ошибка удаления".into(), ToastKind::Error);
                    }
                }
            });
        }
    };

    let filtered: Vec<AdminEvent> = {
        let q = search_query.read().to_lowercase();
        cache
            .read()
            .iter()
            .filter(|e| {
                e.title.to_lowercase().contains(&q)
                    || e.location_text
                        .as_deref()
                        .unwrap_or("")
                        .to_lowercase()
                        .contains(&q)
            })
            .cloned()
            .collect()
    };

    let mut open_bookings = move |ev: AdminEvent| {
        load_bookings.call(ev.id.clone());
        booking_target.set(Some(ev));
    };

    let mut start_edit = move |ev: AdminEvent| {
        title.set(ev.title.clone());
        title_en.set(ev.title_en.clone().unwrap_or_default());
        title_he.set(ev.title_he.clone().unwrap_or_default());
        description.set(ev.description.clone().unwrap_or_default());
        description_en.set(ev.description_en.clone().unwrap_or_default());
        description_he.set(ev.description_he.clone().unwrap_or_default());
        starts_at.set(
            parse_event_start(&ev.starts_at)
                .map(|dt| dt.format("%Y-%m-%dT%H:%M").to_string())
                .unwrap_or_default(),
        );
        ends_at.set(
            ev.ends_at
                .as_deref()
                .and_then(parse_event_start)
                .map(|dt| dt.format("%Y-%m-%dT%H:%M").to_string())
                .unwrap_or_default(),
        );
        location_text.set(ev.location_text.clone().unwrap_or_default());
        image_url.set(ev.image_url.clone().unwrap_or_default());
        video_url.set(ev.video_url.clone().unwrap_or_default());
        photos.set(ev.photos.clone());
        max_seats.set(ev.max_seats.map(|v| v.to_string()).unwrap_or_default());
        price_baht.set(ev.price_baht.map(|v| format!("{}", v)).unwrap_or_default());
        price_stars.set(ev.price_stars.map(|v| v.to_string()).unwrap_or_default());
        is_public.set(ev.is_public);
        is_secret.set(ev.is_secret);
        confirmation_required.set(ev.confirmation_required);
        hidden_location.set(ev.hidden_location);
        location_lat.set(ev.location_lat.map(|v| v.to_string()).unwrap_or_default());
        location_lon.set(ev.location_lon.map(|v| v.to_string()).unwrap_or_default());
        place_id.set(ev.place_id.clone().unwrap_or_default());
        editing_id.set(Some(ev.id.clone()));
    };

    let booking_rows = {
        let list = bookings.read().clone();
        if list.is_empty() {
            rsx! {
                div { class: "admin-empty-enhanced",
                    div { class: "icon", "🎫" }
                    h3 { "Бронирований нет" }
                    p { "Участники появятся здесь после первой брони" }
                }
            }
        } else {
            rsx! {
                div { class: "admin-list",
                    {
                        list.into_iter().map(move |b| {
                            let cancel_id = b.id.clone();
                            let event_id = b.event_id.clone();
                            let approve_cid = b.id.clone();
                            let reject_cid = b.id.clone();
                            let approve_eid = b.event_id.clone();
                            let reject_eid = b.event_id.clone();
                            // Show a handle the owner can tap to message the person,
                            // not a bare telegram_id that identifies nobody.
                            let who = crate::trios::attendees::attendee_link(
                                b.username.as_deref(),
                                b.first_name.as_deref(),
                                b.telegram_id,
                            );
                            let who_color = if who.reachable_by_handle { "var(--green)" } else { "var(--text2)" };
                            let status_cls = match b.status.as_str() {
                                "confirmed" => "admin-badge success",
                                "pending_confirmation" => "admin-badge warn",
                                "cancelled" => "admin-badge danger",
                                _ => "admin-badge muted",
                            };
                            rsx! {
                                div { key: "{b.id}", class: "admin-list-item",
                                    div { class: "admin-list-item-main",
                                        div { class: "admin-list-item-title",
                                            if who.reachable_by_handle {
                                                a {
                                                    href: "{who.url}",
                                                    target: "_blank",
                                                    style: "color:{who_color};font-weight:700;text-decoration:underline;word-break:break-all;",
                                                    "{who.label}"
                                                }
                                            } else {
                                                span { style: "color:{who_color};font-weight:700;word-break:break-all;", "{who.label}" }
                                            }
                                        }
                                        div { class: "admin-list-item-sub",
                                            span { style: "margin-right:8px;", "{b.status}" }
                                            span { style: "color:var(--text);", "+{b.seats} мест" }
                                        }
                                    }
                                    div { class: "admin-list-item-actions",
                                        div { class: status_cls, "{b.status}" }
                                        if b.status == "confirmed" {
                                            button {
                                                class: "admin-btn danger admin-btn-sm",
                                                onclick: move |_| {
                                                    let init = init_data.read().clone();
                                                    let cid = cancel_id.clone();
                                                    let eid = event_id.clone();
                                                    spawn(async move {
                                                        let url = format!("{}/api/admin/events/{}/bookings/{}/cancel", api_base_url(), urlencoding::encode(&eid), urlencoding::encode(&cid));
                                                        match HTTP_CLIENT.clone().put(&url).headers(admin_event_headers(init, telegram_id)).send().await {
                                                            Ok(r) if r.status().is_success() => {
                                                                load_bookings.call(eid.clone());
                                                                push_toast(toasts, "Бронь отменена".into(), ToastKind::Success);
                                                            }
                                                            _ => {
                                                                push_toast(toasts, "Ошибка отмены".into(), ToastKind::Error);
                                                            }
                                                        }
                                                    });
                                                },
                                                "Отменить"
                                            }
                                        }
                                        if b.status == "pending_confirmation" {
                                            div { style: "display:flex;gap:6px;flex-shrink:0;",
                                                button {
                                                    class: "admin-btn primary admin-btn-sm",
                                                    onclick: move |_| {
                                                        let init = init_data.read().clone();
                                                        let cid = approve_cid.clone();
                                                        let eid = approve_eid.clone();
                                                        spawn(async move {
                                                            let url = format!("{}/api/admin/events/{}/bookings/{}/approve", api_base_url(), urlencoding::encode(&eid), urlencoding::encode(&cid));
                                                            match HTTP_CLIENT.clone().put(&url).headers(admin_event_headers(init, telegram_id)).send().await {
                                                                Ok(r) if r.status().is_success() => {
                                                                    load_bookings.call(eid.clone());
                                                                    push_toast(toasts, "Заявка подтверждена — локация открыта участнику".into(), ToastKind::Success);
                                                                }
                                                                _ => {
                                                                    push_toast(toasts, "Ошибка подтверждения заявки".into(), ToastKind::Error);
                                                                }
                                                            }
                                                        });
                                                    },
                                                    "✓ Подтвердить"
                                                }
                                                button {
                                                    class: "admin-btn danger admin-btn-sm",
                                                    onclick: move |_| {
                                                        let init = init_data.read().clone();
                                                        let cid = reject_cid.clone();
                                                        let eid = reject_eid.clone();
                                                        spawn(async move {
                                                            let url = format!("{}/api/admin/events/{}/bookings/{}/reject", api_base_url(), urlencoding::encode(&eid), urlencoding::encode(&cid));
                                                            match HTTP_CLIENT.clone().put(&url).headers(admin_event_headers(init, telegram_id)).send().await {
                                                                Ok(r) if r.status().is_success() => {
                                                                    load_bookings.call(eid.clone());
                                                                    push_toast(toasts, "Заявка отклонена".into(), ToastKind::Success);
                                                                }
                                                                _ => {
                                                                    push_toast(toasts, "Ошибка отклонения заявки".into(), ToastKind::Error);
                                                                }
                                                            }
                                                        });
                                                    },
                                                    "✕ Отклонить"
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        })
                    }
                }
            }
        }
    };

    let event_rows = {
        let list = filtered.clone();
        if list.is_empty() {
            rsx! {
                div { class: "admin-empty-enhanced",
                    div { class: "icon", "📅" }
                    h3 { "Нет событий" }
                    p { "Создайте первое событие — нажмите «➕ Событие»" }
                }
            }
        } else {
            rsx! {
                div { class: "admin-list",
                    {
                        list.into_iter().map(move |ev| {
                            let ev_id = ev.id.clone();
                            let ev_clone = ev.clone();
                            let ev_clone2 = ev.clone();
                            let date_label = parse_event_start(&ev.starts_at).map(|s| s.format("%d %b %Y %H:%M").to_string()).unwrap_or_else(|| ev.starts_at.clone());
                            let cap_label = ev.max_seats.map(|cap| format!("{}/{}", ev.seats_taken, cap)).unwrap_or_else(|| "∞".to_string());
                            let price_label = if let Some(s) = ev.price_stars.filter(|s| *s > 0) {
                                format!("{} ⭐", s)
                            } else if let Some(p) = ev.price_baht.filter(|p| *p > 0.0) {
                                format!("{:.0} ฿", p)
                            } else {
                                "бесплатно".to_string()
                            };
                            let public_label = if ev.is_public { "публично" } else { "скрыто" };
                            let secret_cls = if ev.is_secret { "admin-badge warn" } else { "admin-badge muted" };
                            let ev_id_key = ev_id.clone();
                            rsx! {
                                div { key: "{ev_id_key}", class: "admin-list-item",
                                    div { class: "admin-list-item-main",
                                        div { class: "admin-list-item-title", "{ev.title}" }
                                        div { class: "admin-list-item-sub",
                                            "{date_label} • {cap_label} • {price_label} • {public_label}"
                                            if let Some(ref loc) = ev.location_text {
                                                span { style: "margin-left:8px;color:#6699ff;font-size:12px;", "📍 {loc}" }
                                            }
                                        }
                                    }
                                    div { class: "admin-list-item-actions",
                                        div { class: secret_cls, if ev.is_secret { "секрет" } else { "публично" } }
                                        button {
                                            class: "admin-btn secondary admin-btn-sm",
                                            onclick: move |_| open_bookings(ev_clone.clone()),
                                            "Брони"
                                        }
                                        button {
                                            class: "admin-btn secondary admin-btn-sm",
                                            "aria-label": "Редактировать",
                                            onclick: move |_| start_edit(ev_clone2.clone()),
                                            "✎"
                                        }
                                        button {
                                            class: "admin-btn danger admin-btn-sm",
                                            "aria-label": "Удалить",
                                            onclick: move |_| delete_target_id.set(Some(ev_id.clone())),
                                            "🗑"
                                        }
                                    }
                                }
                            }
                        })
                    }
                }
            }
        }
    };

    let modal_open = editing_id.read().is_some();

    if let Some((msg, kind)) = take_global_toast() {
        push_toast(toasts, msg, kind);
    }

    rsx! {
        div { class: "admin-page",
            div { class: "admin-section",
                div {
                    h2 { class: "admin-section-title", "📅 События" }
                    p { class: "admin-card-meta", "Управление расписанием и бронированиями" }
                }
            }
            div { class: "admin-toolbar",
                div { class: "admin-filter-bar",
                    input {
                        class: "admin-input",
                        r#type: "text",
                        placeholder: "Поиск событий…",
                        value: "{search_query}",
                        oninput: move |evt| search_query.set(evt.value()),
                    }
                }
                button {
                    class: "admin-btn primary admin-btn-sm",
                    onclick: move |_| {
                        clear_form.call(());
                        editing_id.set(Some(String::new()));
                    },
                    "➕ Событие"
                }
            }
            { render_toasts(toasts) }
            if *loading.read() {
                div { class: "admin-list",
                    for _ in 0..3 {
                        div { class: "admin-list-item",
                            div { class: "admin-list-item-main",
                                div { class: "admin-skeleton-title" }
                                div { class: "admin-skeleton-text" }
                            }
                            div { class: "admin-list-item-actions",
                                div { class: "admin-skeleton", style: "width:60px;height:24px;" }
                            }
                        }
                    }
                }
            } else {
                { event_rows }
            }
        }

        Modal {
            open: modal_open,
            title: if editing_id.read().as_deref() == Some("") { Some("Новое событие".to_string()) } else { Some("Редактировать событие".to_string()) },
            show_close: true,
            on_close: move |_| {
                clear_form.call(());
                editing_id.set(None);
            },
            div { class: "admin-page",
                div { class: "admin-section",
                    h3 { class: "admin-card-title", "Форма события" }
                }
                div { class: "admin-form-group",
                    label { class: "admin-label", "Название" }
                    input { class: "admin-input", r#type: "text", placeholder: "Название события", value: "{title}", oninput: move |evt| title.set(evt.value()) }
                }
                div { class: "admin-form-row-2col",
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название (EN)" }
                        input { class: "admin-input", r#type: "text", placeholder: "Title (EN)", value: "{title_en}", oninput: move |evt| title_en.set(evt.value()) }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название (HE)" }
                        input { class: "admin-input", r#type: "text", placeholder: "כותרת (HE)", value: "{title_he}", oninput: move |evt| title_he.set(evt.value()) }
                    }
                }
                div { class: "admin-form-group",
                    label { class: "admin-label", "Описание" }
                    textarea { class: "admin-textarea", placeholder: "Описание события", value: "{description}", oninput: move |evt| description.set(evt.value()) }
                }
                div { class: "admin-form-row-2col",
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание (EN)" }
                        textarea { class: "admin-textarea", placeholder: "Description (EN)", value: "{description_en}", oninput: move |evt| description_en.set(evt.value()) }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание (HE)" }
                        textarea { class: "admin-textarea", placeholder: "תיאור (HE)", value: "{description_he}", oninput: move |evt| description_he.set(evt.value()) }
                    }
                }
                div { class: "admin-form-row-2col",
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Начало (дата и время)" }
                        input { class: "admin-input", r#type: "datetime-local", value: "{starts_at}", oninput: move |evt| starts_at.set(evt.value()) }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Окончание (необязательно)" }
                        input { class: "admin-input", r#type: "datetime-local", value: "{ends_at}", oninput: move |evt| ends_at.set(evt.value()) }
                    }
                }
                div { class: "admin-form-group",
                    label { class: "admin-label", "Место" }
                    input { class: "admin-input", r#type: "text", placeholder: "Название места", value: "{location_text}", oninput: move |evt| location_text.set(evt.value()) }
                }
                div { class: "admin-form-group",
                    div { class: "admin-label", "Изображение (обложка)" }
                    ImageUpload { image_url: image_url.read().clone(), on_change: move |url: String| image_url.set(url) }
                }
                div { class: "admin-form-group",
                    div { class: "admin-label", "Видео" }
                    VideoUpload { video_url: video_url.read().clone(), on_change: move |url: String| video_url.set(url) }
                }
                div { class: "admin-form-group",
                    div { class: "admin-label", "Галерея фото" }
                    PhotoGalleryEditor { photos: photos, on_change: move |next: Vec<String>| photos.set(next) }
                }
                div { class: "admin-form-row-2col",
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Мест" }
                        input { class: "admin-input", r#type: "number", placeholder: "Мест", value: "{max_seats}", oninput: move |evt| max_seats.set(evt.value()) }
                    }
                    div { class: "admin-form-row-2col",
                        div { class: "admin-form-group",
                            label { class: "admin-label", "Цена (бат)" }
                            input { class: "admin-input", r#type: "number", placeholder: "฿", value: "{price_baht}", oninput: move |evt| price_baht.set(evt.value()) }
                        }
                        div { class: "admin-form-group",
                            label { class: "admin-label", "Цена (Stars)" }
                            input { class: "admin-input", r#type: "number", placeholder: "⭐", value: "{price_stars}", oninput: move |evt| price_stars.set(evt.value()) }
                        }
                    }
                }
                div { class: "admin-form-group",
                    div { style: "display:flex;align-items:center;gap:8px;font-size:13px;color:var(--text2);",
                        input { r#type: "checkbox", checked: *is_public.read(), onchange: move |evt| is_public.set(evt.checked()) }
                        "Публичное событие"
                    }
                }
                div { class: "admin-form-group",
                    div { style: "display:flex;align-items:center;gap:8px;font-size:13px;color:var(--text2);",
                        input { r#type: "checkbox", checked: *is_secret.read(), onchange: move |evt| is_secret.set(evt.checked()) }
                        "🔒 Секретное мероприятие"
                    }
                }
                div { class: "admin-form-group",
                    div { style: "display:flex;align-items:center;gap:8px;font-size:13px;color:var(--text2);",
                        input { r#type: "checkbox", checked: *confirmation_required.read(), onchange: move |evt| confirmation_required.set(evt.checked()) }
                        "✍️ Заявки требует подтверждения организатора"
                    }
                }
                div { class: "admin-form-group",
                    div { style: "display:flex;align-items:center;gap:8px;font-size:13px;color:var(--text2);",
                        input { r#type: "checkbox", checked: *hidden_location.read(), onchange: move |evt| hidden_location.set(evt.checked()) }
                        "📍 Скрывать точную локацию до подтверждения"
                    }
                }
                div { class: "admin-form-row-2col",
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Широта (lat)" }
                        input { class: "admin-input", r#type: "text", placeholder: "Широта", value: "{location_lat}", oninput: move |evt| location_lat.set(evt.value()) }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Долгота (lon)" }
                        input { class: "admin-input", r#type: "text", placeholder: "Долгота", value: "{location_lon}", oninput: move |evt| location_lon.set(evt.value()) }
                    }
                }
                div { class: "admin-form-group",
                    label { class: "admin-label", "Место (id площадки)" }
                    input { class: "admin-input", r#type: "text", placeholder: "ID площадки", value: "{place_id}", oninput: move |evt| place_id.set(evt.value()) }
                }
                div { style: "display:flex;gap:8px;justify-content:flex-end;margin-top:var(--space-lg);",
                    button { class: "admin-btn secondary admin-btn-sm", onclick: move |_| { clear_form.call(()); editing_id.set(None); }, "Отмена" }
                    button {
                        class: "admin-btn primary admin-btn-sm",
                        disabled: *submitting.read(),
                        onclick: create_or_update,
                        if *submitting.read() { "⏳ Сохранение…" } else { "💾 Сохранить" }
                    }
                }
            }
        }

        if let Some(ev) = booking_target.read().clone() {
            Modal {
                open: true,
                title: Some(format!("Брони: {}", ev.title)),
                show_close: true,
                on_close: move |_| booking_target.set(None),
                div { class: "admin-page",
                    div { class: "admin-section",
                        h3 { class: "admin-card-title", "Брони: {ev.title}" }
                        p { class: "admin-card-meta", "Управление участниками события" }
                    }
                    if *bookings_loading.read() {
                        div { class: "admin-skeleton", style: "width:100%;height:48px;" }
                    } else {
                        { booking_rows }
                        div { class: "admin-toolbar",
                            button {
                                class: "admin-btn primary",
                                onclick: move |_| {
                                    let init = init_data.read().clone();
                                    let eid = ev.id.clone();
                                    let mut status = send_list_status;
                                    spawn(async move {
                                        status.set("Отправляю…".to_string());
                                        let url = format!(
                                            "{}/api/admin/events/{}/bookings/send",
                                            api_base_url(), eid
                                        );
                                        let res = HTTP_CLIENT.clone().post(&url)
                                            .headers(admin_event_headers(init, telegram_id))
                                            .send().await;
                                        match res {
                                            Ok(r) if r.status().is_success() =>
                                                status.set("✅ Список отправлен вам в Telegram".to_string()),
                                            Ok(r) =>
                                                status.set(format!("Не отправилось ({})", r.status().as_u16())),
                                            Err(_) => status.set("Не отправилось (нет связи)".to_string()),
                                        }
                                    });
                                },
                                "📨 Прислать список в Telegram"
                            }
                        }
                        if !send_list_status.read().is_empty() {
                            div { class: "admin-badge info", "{send_list_status}" }
                        }
                    }
                }
            }
        }

        if delete_target_id.read().is_some() {
            Modal {
                open: true,
                title: Some("Удалить событие?".to_string()),
                show_close: true,
                on_close: move |_| delete_target_id.set(None),
                div { style: "display:flex;flex-direction:column;gap:12px;",
                    p { style: "color:var(--text2);font-size:14px;", "Это также отменит все бронирования. Продолжить?" }
                    div { style: "display:flex;gap:8px;justify-content:flex-end;",
                        button { style: cancel_btn_style(), onclick: move |_| delete_target_id.set(None), "Отмена" }
                        button { style: danger_btn_style(), onclick: confirm_delete, "Удалить" }
                    }
                }
            }
        }
    }
}

#[component]
fn ToursTab() -> Element {
    let telegram_id = use_telegram_id_or_admin();
    let init_data = use_signal(use_telegram_init_data);
    let mut cache: Signal<Vec<Tour>> = use_signal(Vec::new);
    let mut loading = use_signal(|| true);
    let mut reload = use_signal(|| 0u32);
    let toasts: Signal<Vec<ToastItem>> = use_signal(Vec::new);
    let mut search_query = use_signal(String::new);

    // Form fields for tour creation/editing
    let mut title = use_signal(String::new);
    let mut title_en = use_signal(String::new);
    let mut title_he = use_signal(String::new);
    let mut description = use_signal(String::new);
    let mut description_en = use_signal(String::new);
    let mut description_he = use_signal(String::new);
    let mut slug = use_signal(String::new);
    let mut duration = use_signal(String::new);
    let mut price = use_signal(String::new);
    let mut image_url = use_signal(String::new);
    let mut photos: Signal<Vec<String>> = use_signal(Vec::new);
    let mut is_active = use_signal(|| true);
    let mut editing_id: Signal<Option<String>> = use_signal(|| None);
    let mut delete_target_id: Signal<Option<String>> = use_signal(|| None);
    let mut submitting = use_signal(|| false);

    // Handle API headers for admin requests
    fn admin_tour_headers(init: String, telegram_id: i64) -> Vec<(&'static str, String)> {
        vec![
            ("X-Telegram-Init-Data", init),
            ("X-Admin-Token", admin_token()),
            ("X-Admin-Telegram-Id", telegram_id.to_string()),
        ]
    }

    // Clear form when cancelling or creating new tour
    let clear_form = use_callback(move |()| {
        title.set(String::new());
        title_en.set(String::new());
        title_he.set(String::new());
        description.set(String::new());
        description_en.set(String::new());
        description_he.set(String::new());
        slug.set(String::new());
        duration.set(String::new());
        price.set(String::new());
        image_url.set(String::new());
        photos.set(Vec::new());
        is_active.set(true);
        editing_id.set(None);
    });

    // Load tours from API using use_resource
    let _ = use_resource(move || {
        let _ = reload.read();
        let init = init_data.read().clone();
        async move {
            let url = format!("{}/api/admin/tours", api_base_url());
            if let Ok(resp) = HTTP_CLIENT
                .clone()
                .get(&url)
                .headers(admin_tour_headers(init, telegram_id))
                .send()
                .await
            {
                if let Ok(data) = resp.json::<serde_json::Value>().await {
                    let tours = data
                        .get("tours")
                        .and_then(|v| v.as_array())
                        .map(|arr| {
                            arr.iter()
                                .filter_map(|v| serde_json::from_value(v.clone()).ok())
                                .collect::<Vec<Tour>>()
                        })
                        .unwrap_or_default();
                    cache.set(tours);
                }
            }
            loading.set(false);
            Some(())
        }
    });

    // Handle tour creation/update
    let create_or_update = move |_| {
        if title.read().trim().is_empty() || description.read().trim().is_empty() {
            push_toast(
                toasts,
                "Название и описание обязательны".into(),
                ToastKind::Error,
            );
            return;
        }

        if slug.read().trim().is_empty() || slug.read().len() > 100 {
            push_toast(toasts, "Slug обязателен (max 100 символов)".into(), ToastKind::Error);
            return;
        }

        submitting.set(true);
        let init = init_data.read().clone();
        let id_opt = editing_id.read().clone().filter(|id| !id.is_empty());
        
        // Snapshot form values for optimistic cache update
        let title_clone = title.read().clone();
        let title_en_clone = title_en.read().clone();
        let title_he_clone = title_he.read().clone();
        let description_clone = description.read().clone();
        let description_en_clone = description_en.read().clone();
        let description_he_clone = description_he.read().clone();
        let slug_clone = slug.read().clone();
        let duration_clone = duration.read().clone();
        let price_clone = price.read().clone();
        let image_url_clone = image_url.read().clone();
        let photos_clone = photos.read().clone();
        let is_active_clone = *is_active.read();

        let body = json!({
            "slug": slug.read().trim(),
            "title": title.read().clone(),
            "title_en": if title_en.read().trim().is_empty() { serde_json::Value::Null } else { title_en.read().clone().into() },
            "title_he": if title_he.read().trim().is_empty() { serde_json::Value::Null } else { title_he.read().clone().into() },
            "description": description.read().clone(),
            "description_en": if description_en.read().trim().is_empty() { serde_json::Value::Null } else { description_en.read().clone().into() },
            "description_he": if description_he.read().trim().is_empty() { serde_json::Value::Null } else { description_he.read().clone().into() },
            "duration": duration.read().parse::<i32>().ok().map(|d| d.max(1).min(30)),
            "price": price.read().parse::<f64>().ok().filter(|v| *v >= 0.0),
            "image_url": if image_url.read().trim().is_empty() { serde_json::Value::Null } else { image_url.read().clone().into() },
            "photos": serde_json::Value::Array(photos.read().iter().map(|s| serde_json::Value::String(s.clone())).collect()),
            "is_active": is_active_clone,
        });

        spawn(async move {
            let res = if let Some(ref id) = id_opt {
                let url = format!("{}/api/admin/tours/{}", api_base_url(), urlencoding::encode(id));
                HTTP_CLIENT
                    .clone()
                    .put(&url)
                    .headers(admin_tour_headers(init, telegram_id))
                    .json(&body)
                    .send()
                    .await
            } else {
                let url = format!("{}/api/admin/tours", api_base_url());
                HTTP_CLIENT
                    .clone()
                    .post(&url)
                    .headers(admin_tour_headers(init, telegram_id))
                    .json(&body)
                    .send()
                    .await
            };
            submitting.set(false);
            match res {
                Ok(r) if r.status().is_success() => {
                    let is_create = id_opt.is_none();
                    let returned_id = if is_create {
                        r.json::<serde_json::Value>()
                            .await
                            .ok()
                            .and_then(|v| v.get("id").and_then(|i| i.as_str()).map(String::from))
                    } else {
                        id_opt.clone()
                    };
                    clear_form.call(());
                    // Optimistic refresh: rebuild the cache entry from form values
                    cache.with_mut(|list| {
                        let empty_or_none = |s: &str| {
                            if s.trim().is_empty() {
                                None
                            } else {
                                Some(s.to_string())
                            }
                        };
                        let new_tour = Tour {
                            id: returned_id.unwrap_or_default(),
                            slug: slug_clone,
                            title: title_clone,
                            title_en: empty_or_none(&title_en_clone),
                            title_he: empty_or_none(&title_he_clone),
                            description: description_clone,
                            description_en: empty_or_none(&description_en_clone),
                            description_he: empty_or_none(&description_he_clone),
                            duration: duration_clone.parse::<i32>().unwrap_or(5),
                            price: price_clone.parse::<f64>().ok(),
                            image_url: empty_or_none(&image_url_clone),
                            photos: photos_clone,
                            is_active: is_active_clone,
                        };
                        if let Some(existing) = id_opt {
                            if let Some(idx) = list.iter().position(|t| t.id == existing) {
                                list[idx] = new_tour;
                                return;
                            }
                        }
                        list.push(new_tour);
                    });
                    let next = *reload.read() + 1;
                    reload.set(next);
                    push_toast(toasts, "Сохранено".into(), ToastKind::Success);
                }
                Ok(r) => {
                    let status = r.status().as_u16();
                    let body = r.text().await.unwrap_or_default();
                    let reason = body.trim();
                    let msg = if reason.is_empty() {
                        format!("Ошибка сохранения ({status})")
                    } else {
                        let short: String = reason.chars().take(300).collect();
                        format!("Ошибка сохранения ({status}): {short}")
                    };
                    push_toast(toasts, msg, ToastKind::Error);
                }
                Err(e) => {
                    push_toast(
                        toasts,
                        format!("Сеть недоступна, тур не сохранен: {e}"),
                        ToastKind::Error,
                    );
                }
            }
        });
    };

    // Handle tour deletion
    let confirm_delete = move |_| {
        let id = delete_target_id.read().clone();
        if let Some(id) = id {
            let init = init_data.read().clone();
            delete_target_id.set(None);
            spawn(async move {
                let url = format!(
                    "{}/api/admin/tours/{}",
                    api_base_url(),
                    urlencoding::encode(&id)
                );
                match HTTP_CLIENT
                    .clone()
                    .delete(&url)
                    .headers(admin_tour_headers(init, telegram_id))
                    .send()
                    .await
                {
                    Ok(r) if r.status().is_success() => {
                        let next = *reload.read() + 1;
                        reload.set(next);
                        push_toast(toasts, "Удалено".into(), ToastKind::Success);
                    }
                    _ => {
                        push_toast(toasts, "Ошибка удаления".into(), ToastKind::Error);
                    }
                }
            });
        }
    };

    // Filter tours based on search query
    let filtered: Vec<Tour> = {
        let q = search_query.read().to_lowercase();
        cache
            .read()
            .iter()
            .filter(|t| {
                t.title.to_lowercase().contains(&q)
                    || t.description.to_lowercase().contains(&q)
                    || t.slug.to_lowercase().contains(&q)
                    || t.title_en.as_ref().unwrap_or(&"".to_string()).to_lowercase().contains(&q)
                    || t.title_he.as_ref().unwrap_or(&"".to_string()).to_lowercase().contains(&q)
            })
            .cloned()
            .collect()
    };

    // Handle starting to edit a tour
    let mut start_edit = move |tour: Tour| {
        title.set(tour.title.clone());
        title_en.set(tour.title_en.clone().unwrap_or_default());
        title_he.set(tour.title_he.clone().unwrap_or_default());
        description.set(tour.description.clone());
        description_en.set(tour.description_en.clone().unwrap_or_default());
        description_he.set(tour.description_he.clone().unwrap_or_default());
        slug.set(tour.slug.clone());
        duration.set(tour.duration.to_string());
        price.set(tour.price.map(|v| format!("{}", v)).unwrap_or_default());
        image_url.set(tour.image_url.clone().unwrap_or_default());
        photos.set(tour.photos.clone());
        is_active.set(tour.is_active);
        editing_id.set(Some(tour.id.clone()));
    };

    // Render tours list
    let tour_rows = {
        if filtered.is_empty() {
            rsx! {
                div { class: "admin-empty-enhanced",
                    div { class: "icon", "🗺" }
                    h3 { "Нет туров" }
                    p { "Создайте первый тур — нажмите «➕ Тур»" }
                }
            }
        } else {
            rsx! {
                div { class: "admin-list",
                    {
                        filtered.into_iter().map(move |tour| {
                            let tour_id = tour.id.clone();
                            let tour_clone2 = tour.clone();
                            let price_label = tour.price.map(|p| format!("{:.0} ฿", p)).unwrap_or_else(|| "бесплатно".to_string());
                            let active_cls = if tour.is_active { "admin-badge success" } else { "admin-badge muted" };
                            rsx! {
                                div { key: "{tour.id}", class: "admin-list-item",
                                    div { class: "admin-list-item-main",
                                        div { class: "admin-list-item-title", "{tour.title}" }
                                        div { class: "admin-list-item-sub",
                                            "{tour.slug} • {price_label}"
                                            if let Some(en) = &tour.title_en {
                                                span { style: "margin-left:8px;color:#6699ff;font-size:12px;", "[EN: {en}]" }
                                            }
                                            if let Some(he) = &tour.title_he {
                                                span { style: "margin-left:8px;color:#ff6699;font-size:12px;", "[HE: {he}]" }
                                            }
                                        }
                                    }
                                    div { class: "admin-list-item-actions",
                                        div { class: active_cls, if tour.is_active { "активен" } else { "неактивен" } }
                                        button {
                                            class: "admin-btn secondary admin-btn-sm",
                                            "aria-label": "Редактировать",
                                            onclick: move |_| start_edit(tour_clone2.clone()),
                                            "✎"
                                        }
                                        button {
                                            class: "admin-btn danger admin-btn-sm",
                                            "aria-label": "Удалить",
                                            onclick: move |_| delete_target_id.set(Some(tour_id.clone())),
                                            "🗑"
                                        }
                                    }
                                }
                            }
                        })
                    }
                }
            }
        }
    };

    // Render form modal
    let modal_open = editing_id.read().is_some();

    if let Some((msg, kind)) = take_global_toast() {
        push_toast(toasts, msg, kind);
    }

    rsx! {
        div { class: "admin-page",
            div { class: "admin-section",
                div {
                    h2 { class: "admin-section-title", "🗺 Туры" }
                    p { class: "admin-card-meta", "Управление экскурсиями и турами" }
                }
            }
            div { class: "admin-toolbar",
                div { class: "admin-filter-bar",
                    input {
                        class: "admin-input",
                        r#type: "text",
                        placeholder: "Поиск туров…",
                        value: "{search_query}",
                        oninput: move |evt| search_query.set(evt.value()),
                    }
                }
                button {
                    class: "admin-btn primary admin-btn-sm",
                    onclick: move |_| {
                        clear_form.call(());
                        editing_id.set(Some(String::new()));
                    },
                    "➕ Тур"
                }
            }
            { render_toasts(toasts) }
            if *loading.read() {
                div { class: "admin-list",
                    for _ in 0..3 {
                        div { class: "admin-list-item",
                            div { class: "admin-list-item-main",
                                div { class: "admin-skeleton-title" }
                                div { class: "admin-skeleton-text" }
                            }
                            div { class: "admin-list-item-actions",
                                div { class: "admin-skeleton", style: "width:60px;height:24px;" }
                            }
                        }
                    }
                }
            } else {
                { tour_rows }
            }
        }

        if modal_open {
            Modal {
                open: true,
                title: if editing_id.read().is_some() && !editing_id.read().as_ref().unwrap().is_empty() {
                    "Редактировать тур".to_string()
                } else {
                    "Новый тур".to_string()
                },
                show_close: true,
                on_close: move |_| { clear_form.call(()); editing_id.set(None); },
                div { class: "admin-form",
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Slug URL *" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "tour-slug-name",
                            value: "{slug}",
                            oninput: move |evt| slug.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название *" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "Название тура",
                            value: "{title}",
                            oninput: move |evt| title.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название (EN)" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "Tour name in English",
                            value: "{title_en}",
                            oninput: move |evt| title_en.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Название (HE)" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "שם הסיור בעברית",
                            value: "{title_he}",
                            oninput: move |evt| title_he.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание *" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "Описание тура",
                            value: "{description}",
                            oninput: move |evt| description.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание (EN)" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "Tour description in English",
                            value: "{description_en}",
                            oninput: move |evt| description_en.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Описание (HE)" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "תיאור הסיור בעברית",
                            value: "{description_he}",
                            oninput: move |evt| description_he.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-row-2col",
                        div { class: "admin-form-group",
                            label { class: "admin-label", "Продолжительность (мин)" }
                            input {
                                class: "admin-input",
                                r#type: "number",
                                placeholder: "60",
                                value: "{duration}",
                                oninput: move |evt| duration.set(evt.value()),
                            }
                        }
                        div { class: "admin-form-group",
                            label { class: "admin-label", "Цена (฿)" }
                            input {
                                class: "admin-input",
                                r#type: "number",
                                placeholder: "1500",
                                value: "{price}",
                                oninput: move |evt| price.set(evt.value()),
                            }
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "URL главной картинки" }
                        input {
                            class: "admin-input",
                            r#type: "text",
                            placeholder: "https://example.com/tour-image.jpg",
                            value: "{image_url}",
                            oninput: move |evt| image_url.set(evt.value()),
                        }
                    }
                    div { class: "admin-form-group",
                        label { class: "admin-label", "Фотографии (URL, по одной в строке)" }
                        textarea {
                            class: "admin-textarea",
                            placeholder: "https://example.com/photo1.jpg\nhttps://example.com/photo2.jpg",
                            value: photos.read().join("\n"),
                            oninput: move |evt| {
                                let urls = evt.value()
                                    .lines()
                                    .map(|line| line.trim().to_string())
                                    .filter(|line| !line.is_empty())
                                    .collect();
                                photos.set(urls);
                            },
                        }
                    }
                    div { class: "admin-form-group",
                        div {
                            class: "admin-checkbox",
                            input {
                                r#type: "checkbox",
                                checked: "{*is_active.read()}",
                                onchange: move |evt| is_active.set(evt.checked()),
                            }
                            span { "Активен" }
                        }
                    }
                    div { style: "display:flex;gap:8px;justify-content:flex-end;margin-top:var(--space-lg);",
                        button { 
                            class: "admin-btn secondary admin-btn-sm", 
                            onclick: move |_| { clear_form.call(()); editing_id.set(None); }, 
                            "Отмена" 
                        }
                        button {
                            class: "admin-btn primary admin-btn-sm",
                            disabled: *submitting.read(),
                            onclick: create_or_update,
                            if *submitting.read() { "⏳ Сохранение…" } else { "💾 Сохранить" }
                        }
                    }
                }
            }
        }

        if delete_target_id.read().is_some() {
            Modal {
                open: true,
                title: Some("Удалить тур?".to_string()),
                show_close: true,
                on_close: move |_| delete_target_id.set(None),
                div { style: "display:flex;flex-direction:column;gap:12px;",
                    p { style: "color:var(--text2);font-size:14px;", "Это навсегда удалит тур. Продолжить?" }
                    div { style: "display:flex;gap:8px;justify-content:flex-end;",
                        button { style: cancel_btn_style(), onclick: move |_| delete_target_id.set(None), "Отмена" }
                        button { style: danger_btn_style(), onclick: confirm_delete, "Удалить" }
                    }
                }
            }
        }
    }
}
#[component]
fn PhotoGalleryEditor(
    photos: Signal<Vec<String>>,
    on_change: EventHandler<Vec<String>>,
) -> Element {
    let mut add_url = use_signal(String::new);
    rsx! {
        div { style: "display:flex;flex-direction:column;gap:8px;",
            div { style: "display:flex;gap:6px;align-items:center;",
                input { style: "flex:1;{input_style()}", placeholder: "URL фото", value: "{add_url}",
                    oninput: move |e| add_url.set(e.value()) }
                button { style: upload_btn_style(),
                    onclick: move |_| {
                        let url = add_url.read().trim().to_string();
                        if !url.is_empty() {
                            let mut next = photos.read().clone();
                            next.push(url);
                            on_change.call(next);
                            add_url.set(String::new());
                        }
                    },
                    "➕ Добавить"
                }
            }
            button { style: secondary_btn_style(),
                onclick: move |_| {
                    spawn(async move {
                        match upload_image().await {
                            Ok(Some(url)) => {
                                let mut next = photos.read().clone();
                                next.push(url);
                                on_change.call(next);
                            }
                            Ok(None) => {}
                            Err(msg) => { push_toast_global(msg, ToastKind::Error); }
                        }
                    });
                },
                "📷 Загрузить фото"
            }
            if !photos.read().is_empty() {
                div { style: "display:flex;flex-wrap:wrap;gap:6px;",
                    {
                        let list = photos.read().clone();
                        list.into_iter().enumerate().map(move |(i, url)| {
                            let url_for_img = url.clone();
                            let url_for_open = url.clone();
                            let url_for_del = url.clone();
                            let url_for_up = url.clone();
                            rsx! {
                                div { key: "{i}_{url_for_img}", style: "position:relative;width:64px;height:64px;",
                                    if url_for_img.starts_with("http://") || url_for_img.starts_with("https://") || (url_for_img.starts_with("/") && !url_for_img.starts_with("//")) {
                                        img { src: "{url_for_img}", alt: "", style: "width:64px;height:64px;object-fit:cover;border-radius:6px;border: 1px solid var(--border);cursor:pointer;",
                                            onclick: move |_| {
                                                let u = url_for_open.clone();
                                                let _ = web_sys::window().and_then(|w| w.open_with_url_and_target(&u, "_blank").ok());
                                            }
                                        }
                                    } else {
                                        div { style: "width:64px;height:64px;background:var(--bg2);border-radius:6px;border: 1px solid var(--border);display:flex;align-items:center;justify-content:center;font-size:11px;color:#64748b;", "📷" }
                                    }
                                    div { style: "position:absolute;top:-4px;right:-4px;display:flex;gap:2px;",
                                        button { style: "min-width:44px;min-height:44px;background:transparent;border:none;cursor:pointer;padding:0;display:flex;align-items:center;justify-content:center;",
                                            onclick: move |_| {
                                                let u = url_for_up.clone();
                                                let mut next = photos.read().clone();
                                                if let Some(pos) = next.iter().position(|x| x == &u) {
                                                    if pos > 0 {
                                                        next.swap(pos, pos - 1);
                                                        on_change.call(next);
                                                    }
                                                }
                                            },
                                            span { style: "width:18px;height:18px;background:var(--bg2);color:var(--text2);border-radius:50%;font-size:10px;display:flex;align-items:center;justify-content:center;", "↑" }
                                        }
                                        button {
                                            style: "min-width:44px;min-height:44px;background:transparent;border:none;cursor:pointer;padding:0;display:flex;align-items:center;justify-content:center;",
                                            "aria-label": "Удалить фото",
                                            onclick: move |_| {
                                                let u = url_for_del.clone();
                                                let mut next = photos.read().clone();
                                                next.retain(|x| x != &u);
                                                on_change.call(next);
                                            },
                                            span { style: "width:18px;height:18px;background:#ff4757;color:#fff;border-radius:50%;font-size:10px;display:flex;align-items:center;justify-content:center;", "✕" }
                                        }
                                    }
                                }
                            }
                        })
                    }
                }
            }
        }
    }
}

/// Send a toast from a component that doesn't own the toasts signal.
/// Uses a small module-level mutex so PhotoGalleryEditor can surface
/// upload errors without threading the full ToastContainer signal down.
/// The owner loop should call take_global_toast() each render.
static GLOBAL_TOAST: std::sync::OnceLock<std::sync::Mutex<Option<(String, ToastKind)>>> =
    std::sync::OnceLock::new();

fn push_toast_global(message: String, kind: ToastKind) {
    if let Ok(mut guard) = GLOBAL_TOAST.get_or_init(Default::default).lock() {
        *guard = Some((message, kind));
    }
}

fn take_global_toast() -> Option<(String, ToastKind)> {
    GLOBAL_TOAST
        .get_or_init(Default::default)
        .lock()
        .ok()
        .and_then(|mut guard| guard.take())
}

// ── Telegram Broadcast tab ───────────────────────────────────

#[derive(Clone)]
struct BroadcastPickerProduct {
    id: String,
    name: String,
    image_url: String,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum BroadcastCatalog {
    Strains,
    Accessories,
    Tea,
    Sets,
}

impl BroadcastCatalog {
    fn from_value(s: &str) -> Option<Self> {
        match s {
            "strain" => Some(Self::Strains),
            "accessory" => Some(Self::Accessories),
            "tea" => Some(Self::Tea),
            "set" => Some(Self::Sets),
            _ => None,
        }
    }
    fn value(self) -> &'static str {
        match self {
            Self::Strains => "strain",
            Self::Accessories => "accessory",
            Self::Tea => "tea",
            Self::Sets => "set",
        }
    }
    fn label(self) -> &'static str {
        match self {
            Self::Strains => "🌿 Штаммы",
            Self::Accessories => "💨 Аксессуары",
            Self::Tea => "🍵 Чай",
            Self::Sets => "📦 Наборы",
        }
    }
    fn product_kind(self) -> ProductKind {
        match self {
            Self::Strains | Self::Accessories | Self::Tea | Self::Sets => ProductKind::Event,
        }
    }
}

async fn load_broadcast_products(
    catalog: BroadcastCatalog,
) -> Result<Vec<BroadcastPickerProduct>, String> {
    let base = api_base_url();
    let path = match catalog {
        BroadcastCatalog::Strains => "/api/strains",
        BroadcastCatalog::Accessories => "/api/accessories",
        BroadcastCatalog::Tea => "/api/tea-products",
        BroadcastCatalog::Sets => "/api/sets",
    };
    let url = format!("{base}{path}");
    let resp = HTTP_CLIENT
        .clone()
        .get(&url)
        .send()
        .await
        .map_err(|e| format!("network: {e}"))?;
    if !resp.status().is_success() {
        return Err("Ошибка загрузки каталога".into());
    }
    Ok(match catalog {
        BroadcastCatalog::Strains => {
            #[derive(Deserialize)]
            struct R {
                strains: Vec<Strain>,
            }
            resp.json::<R>()
                .await
                .map_err(|e| format!("json: {e}"))?
                .strains
                .into_iter()
                .map(|s| BroadcastPickerProduct {
                    id: s.id,
                    name: s.name,
                    image_url: s.image_url,
                })
                .collect()
        }
        BroadcastCatalog::Accessories => {
            #[derive(Deserialize)]
            struct R {
                accessories: Vec<Accessory>,
            }
            resp.json::<R>()
                .await
                .map_err(|e| format!("json: {e}"))?
                .accessories
                .into_iter()
                .map(|a| BroadcastPickerProduct {
                    id: a.id,
                    name: a.name,
                    image_url: a.image_url,
                })
                .collect()
        }
        BroadcastCatalog::Tea => {
            #[derive(Deserialize)]
            struct R {
                #[serde(default)]
                products: Vec<TeaProduct>,
                #[serde(default)]
                tea_products: Vec<TeaProduct>,
            }
            let r = resp.json::<R>().await.map_err(|e| format!("json: {e}"))?;
            let items = if !r.products.is_empty() {
                r.products
            } else {
                r.tea_products
            };
            items
                .into_iter()
                .map(|t| BroadcastPickerProduct {
                    id: t.id,
                    name: t.name,
                    image_url: t.image_url,
                })
                .collect()
        }
        BroadcastCatalog::Sets => {
            #[derive(Deserialize)]
            struct R {
                sets: Vec<Set>,
            }
            resp.json::<R>()
                .await
                .map_err(|e| format!("json: {e}"))?
                .sets
                .into_iter()
                .map(|s| BroadcastPickerProduct {
                    id: s.id,
                    name: s.name,
                    image_url: String::new(),
                })
                .collect()
        }
    })
}

#[component]
fn BroadcastTab() -> Element {
    let lang = crate::ui::lang::current_lang();
    let _init_data = use_telegram_init_data();
    let _token = admin_token();
    let mut text = use_signal(String::new);
    let mut photo_url = use_signal(String::new);
    let mut catalog = use_signal(|| "none".to_string());
    let mut selected_product = use_signal(|| None::<BroadcastPickerProduct>);
    let mut button_text = use_signal(String::new);
    let mut sending = use_signal(|| false);
    let mut sent = use_signal(|| false);
    let mut error = use_signal(|| Option::<String>::None);
    let mut result = use_signal(|| Option::<serde_json::Value>::None);

    let products = use_resource(move || {
        let cat_val = catalog.read().clone();
        async move {
            match BroadcastCatalog::from_value(&cat_val) {
                Some(c) => load_broadcast_products(c).await,
                None => Ok(vec![]),
            }
        }
    });

    let select_style = "width:100%;padding:10px 12px;background:var(--bg2);color:var(--text2);border: 1px solid var(--border);border-radius:4px;font-size:14px;cursor:pointer;";

    rsx! {
        div { style: "padding: 16px;",
            div { style: "font-size: 18px; font-weight: 800; color: var(--green-text); margin-bottom: 12px; text-shadow: 2px 2px 0 #000;",
                {t(lang, T_BROADCAST)}
            }
            div { style: "font-size: 13px; color: #8b8b9e; margin-bottom: 12px;",
                " Рассылка с фото и кнопкой на товар всем пользователям бота. "
            }

            // Text
            div { style: "margin-bottom: 12px;",
                div { style: "font-size: 13px; color: #e8e8e8; margin-bottom: 6px;", {t(lang, T_BROADCAST_TEXT)} }
                textarea {
                    style: "width: 100%; min-height: 100px; background: #1a1a2e; border: 2px solid var(--border); color: #e8e8e8; padding: 10px; font-size: 14px; resize: vertical;",
                    value: "{text()}",
                    oninput: move |e: Event<FormData>| {
                        text.set(e.value().clone());
                        error.set(None);
                        result.set(None);
                    },
                }
            }

            // Photo
            div { style: "margin-bottom: 12px;",
                div { style: "font-size: 13px; color: #e8e8e8; margin-bottom: 6px;", {t(lang, T_BROADCAST_PHOTO)} }
                ImageUpload { image_url: photo_url.read().clone(), on_change: move |url: String| photo_url.set(url) }
                div { style: "font-size: 12px; color: #8b8b9e; margin-top: 4px;", {t(lang, T_BROADCAST_PHOTO_HINT)} }
            }

            // Product catalog picker
            div { style: "margin-bottom: 12px;",
                div { style: "font-size: 13px; color: #e8e8e8; margin-bottom: 6px;", {t(lang, T_BROADCAST_PRODUCT)} }
                div { style: "font-size: 12px; color: #8b8b9e; margin-bottom: 6px;", {t(lang, T_BROADCAST_SELECT_CATALOG)} }
                select {
                    style: "{select_style}",
                    value: "{catalog()}",
                    onchange: move |e: Event<FormData>| {
                        catalog.set(e.value().clone());
                        selected_product.set(None);
                        error.set(None);
                        result.set(None);
                    },
                    option { value: "none", {t(lang, T_BROADCAST_PRODUCT_NONE)} }
                    option { value: "{BroadcastCatalog::Strains.value()}", {BroadcastCatalog::Strains.label()} }
                    option { value: "{BroadcastCatalog::Accessories.value()}", {BroadcastCatalog::Accessories.label()} }
                    option { value: "{BroadcastCatalog::Tea.value()}", {BroadcastCatalog::Tea.label()} }
                    option { value: "{BroadcastCatalog::Sets.value()}", {BroadcastCatalog::Sets.label()} }
                }

                if catalog() != "none" {
                    match &*products.read() {
                        Some(Ok(opts)) => rsx! {
                            if opts.is_empty() {
                                div { style: "margin-top:8px;padding:8px;background:var(--bg2);border: 1px solid var(--border);border-radius:4px;color:#8b8b9e;font-size:13px;", { "Каталог пуст" } }
                            } else {
                                select {
                                    style: "{select_style} margin-top:8px;",
                                    value: "{selected_product().as_ref().map(|p| p.id.clone()).unwrap_or_default()}",
                                    onchange: move |e: Event<FormData>| {
                                        let id = e.value();
                                        if let Some(Ok(opts)) = products.read().as_ref() {
                                            selected_product.set(opts.iter().find(|p| p.id == id).cloned());
                                        }
                                        error.set(None);
                                        result.set(None);
                                    },
                                    option { value: "", {t(lang, T_BROADCAST_NO_PRODUCT)} }
                                    for p in opts {
                                        option { value: "{p.id}", "{p.name}" }
                                    }
                                }
                            }
                        },
                        Some(Err(msg)) => rsx! {
                            div { style: "margin-top:8px;padding:8px;background:#2a0f15;border:1px solid #ff4757;border-radius:4px;color:#ff6b7a;font-size:13px;", "❌ {msg}" }
                        },
                        None => rsx! {
                            div { style: "margin-top:8px;", Skeleton { shape: SkeletonShape::Text, width: Some("100%".into()) } }
                        },
                    }
                }
            }

            // Button text
            div { style: "margin-bottom: 12px;",
                div { style: "font-size: 13px; color: #e8e8e8; margin-bottom: 6px;", {t(lang, T_BROADCAST_BUTTON_TEXT)} }
                input {
                    style: "{input_style()} width:100%; box-sizing:border-box;",
                    r#type: "text",
                    placeholder: "Открыть в магазине",
                    value: "{button_text()}",
                    oninput: move |e: Event<FormData>| {
                        button_text.set(e.value().clone());
                        error.set(None);
                        result.set(None);
                    },
                }
            }

            // Preview
            div { style: "margin-bottom: 12px;",
                div { style: "font-size: 13px; color: #e8e8e8; margin-bottom: 6px;", {t(lang, T_BROADCAST_PREVIEW)} }
                div { style: "background:var(--bg2);border: 2px solid var(--border);border-radius:8px;padding:12px;",
                    if !photo_url().is_empty() {
                        img { src: "{photo_url()}", alt: "Preview", style: "width:100%;max-height:240px;object-fit:cover;border-radius:6px;margin-bottom:8px;" }
                    }
                    if !text().trim().is_empty() {
                        div { style: "font-size:14px;color:var(--text2);white-space:pre-wrap;", "{text()}" }
                    } else {
                        div { style: "font-size:13px;color:#8b8b9e;", "Текст сообщения…" }
                    }
                    if let Some(ref p) = selected_product() {
                        if let Some(cat) = BroadcastCatalog::from_value(&catalog()) {
                            { {
                                let label = {
                                    let txt = button_text();
                                    let s = txt.trim();
                                    if s.is_empty() { "Открыть в магазине".to_string() } else { s.to_string() }
                                };
                                let link = product_deep_link(cat.product_kind(), &p.id);
                                rsx! {
                                    div { style: "margin-top:10px;display:flex;flex-direction:column;gap:6px;",
                                        button {
                                            style: "padding:10px 14px;background:#00e5ff;color:#000;border:none;border-radius:6px;font-weight:700;font-size:13px;cursor:default;",
                                            disabled: true,
                                            "{label}"
                                        }
                                        div { style: "font-size:11px;color:#6699ff;word-break:break-all;", "{link}" }
                                    }
                                }
                            } }
                        }
                    }
                }
            }

            if let Some(ref msg) = error() {
                div { style: "padding: 12px; background: #2a0f15; border: 2px solid #ff4757; color: #ff6b7a; font-size: 14px; margin-bottom: 12px;",
                    "❌ {msg}"
                }
            }
            if sent() {
                div { style: "padding: 12px; background: #1a2e1a; border: 2px solid #39ff14; color: var(--green-text); font-size: 14px; margin-bottom: 12px;",
                    {t(lang, T_BROADCAST_SENT)}
                }
            }
            { {
                if let Some(ref r) = result() {
                    let sent_n = r.get("sent").and_then(|v| v.as_u64());
                    let recipients_n = r.get("recipients").and_then(|v| v.as_u64());
                    let is_test = r.get("test").and_then(|v| v.as_bool()).unwrap_or(false);
                    if let (Some(sent_n), Some(recipients_n)) = (sent_n, recipients_n) {
                        if is_test {
                            rsx! {
                                div { style: "padding: 12px; background: #1a2e1a; border: 2px solid #39ff14; color: var(--green-text); font-size: 14px; margin-bottom: 12px;",
                                    "🧪 "
                                    {t(lang, T_BROADCAST_TEST_SENT)}
                                    " ({sent_n}/{recipients_n})"
                                }
                            }
                        } else {
                            rsx! {
                                div { style: "padding: 12px; background: #1a2e1a; border: 2px solid #39ff14; color: var(--green-text); font-size: 14px; margin-bottom: 12px;",
                                    "✅ Отправлено {sent_n} из {recipients_n} пользователей"
                                }
                            }
                        }
                    } else {
                        rsx! {}
                    }
                } else {
                    rsx! {}
                }
            } }
            div { style: "display:flex;gap:10px;flex-wrap:wrap;",
                button {
                    style: "font-size: 14px; font-weight: 700; padding: 12px 24px; background: #00e5ff; color: #000; border: 4px solid #008ba3; box-shadow: 3px 3px 0 #000; cursor: pointer;",
                    disabled: sending() || text().trim().is_empty(),
                    onclick: move |e: Event<MouseData>| {
                        e.stop_propagation();
                        send_broadcast(&mut sending, &mut sent, &mut text, &mut photo_url, &mut catalog, &mut selected_product, &mut button_text, &mut error, &mut result, false);
                    },
                    {t(lang, T_BROADCAST_SEND)}
                }
                button {
                    style: "font-size: 14px; font-weight: 700; padding: 12px 24px; background: #ffaa00; color: #000; border: 4px solid #cc8800; box-shadow: 3px 3px 0 #000; cursor: pointer;",
                    disabled: sending() || text().trim().is_empty(),
                    onclick: move |e: Event<MouseData>| {
                        e.stop_propagation();
                        send_broadcast(&mut sending, &mut sent, &mut text, &mut photo_url, &mut catalog, &mut selected_product, &mut button_text, &mut error, &mut result, true);
                    },
                    {t(lang, T_BROADCAST_SEND_TEST)}
                }
            }
        }
    }
}

fn send_broadcast(
    sending: &mut Signal<bool>,
    sent: &mut Signal<bool>,
    text: &mut Signal<String>,
    photo_url: &mut Signal<String>,
    catalog: &mut Signal<String>,
    selected_product: &mut Signal<Option<BroadcastPickerProduct>>,
    button_text: &mut Signal<String>,
    error: &mut Signal<Option<String>>,
    result: &mut Signal<Option<serde_json::Value>>,
    test_only: bool,
) {
    error.set(None);
    result.set(None);
    let catalog_val = catalog().clone();
    let product = selected_product().as_ref().and_then(|p| {
        BroadcastCatalog::from_value(&catalog_val).map(|cat| BroadcastProduct {
            kind: cat.value().to_string(),
            id: p.id.clone(),
            name: p.name.clone(),
            image_url: if p.image_url.is_empty() {
                None
            } else {
                Some(p.image_url.clone())
            },
        })
    });
    let photo = {
        let s = photo_url().trim().to_string();
        if s.is_empty() {
            None
        } else {
            Some(s)
        }
    };
    let btn = {
        let s = button_text().trim().to_string();
        if s.is_empty() {
            None
        } else {
            Some(s)
        }
    };
    let body = BroadcastRequest {
        text: text().trim().to_string(),
        photo_url: photo,
        product,
        button_text: btn,
    };
    let client = crate::ui::api::local_client::LocalClient::new();
    let base = api_base_url();
    let url = if test_only {
        format!("{base}/api/admin/broadcast/test")
    } else {
        format!("{base}/api/admin/broadcast")
    };
    let init = use_telegram_init_data();
    let tok = admin_token();
    let mut sending = *sending;
    let mut sent = *sent;
    let mut text = *text;
    let mut photo_url = *photo_url;
    let mut catalog = *catalog;
    let mut selected_product = *selected_product;
    let mut button_text = *button_text;
    let mut error = *error;
    let mut result = *result;
    spawn(async move {
        sending.set(true);
        let res = client
            .post(&url)
            .header("X-Telegram-Init-Data", init)
            .header("X-Admin-Token", tok)
            .json(&body)
            .send()
            .await;
        sending.set(false);
        match res {
            Ok(resp) if resp.status().is_success() => {
                let data = resp.json::<serde_json::Value>().await.ok();
                result.set(data);
                sent.set(true);
                if !test_only {
                    text.set(String::new());
                    photo_url.set(String::new());
                    catalog.set("none".to_string());
                    selected_product.set(None);
                    button_text.set(String::new());
                }
            }
            Ok(resp) => {
                let err_text = resp
                    .json::<serde_json::Value>()
                    .await
                    .ok()
                    .and_then(|v| {
                        v.get("error")
                            .and_then(|e| e.as_str())
                            .map(|s| s.to_string())
                    })
                    .unwrap_or_else(|| "Ошибка рассылки".into());
                error.set(Some(err_text));
            }
            Err(_) => {
                error.set(Some("Сеть недоступна".into()));
            }
        }
    });
}

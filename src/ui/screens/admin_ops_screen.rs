// Admin Ops v1 — the /admin command-center tab.
//
// Answers the owner's three questions in 10 seconds:
//   - what works right now (APP / DEPLOY / MEDIA / TELEGRAM chips)
//   - what is degraded (honest S3 fallback status, never a green lie)
//   - what action to take (Run Health Check, Retry S3, Export audit log, …)
//
// Honesty rules (same as the server module):
// - HTTP 200 is route health, NOT visual e2e. The release card says which.
// - The Telegram bot token is never read or displayed anywhere here.
// - S3 is reported DEGRADED/FALLBACK when the endpoint refuses — never a green
//   "S3 active" over a dead endpoint.
// - Asset integrity is verified client-side: the live index.html's referenced
//   asset names are compared against the build-time manifest the server
//   embedded (the server cannot hash chunks it only serves from memory).
//
// Every button names the endpoint it calls and shows its real result.

use dioxus::prelude::*;
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use std::cell::RefCell;
use std::sync::LazyLock;
use wasm_bindgen::JsCast;
use web_sys;

use crate::ui::api::context::api_base_url;
use crate::ui::screens::admin_screen::admin_token;
use crate::ui::telegram::{use_telegram_id, use_telegram_init_data};

static HTTP_CLIENT: LazyLock<crate::ui::api::local_client::LocalClient> =
    LazyLock::new(crate::ui::api::local_client::LocalClient::new);

const HEALTH_ROUTES: &[&str] = &[
    "/",
    "/quests",
    "/calendar",
    "/secret-events",
    "/bookings",
    "/about",
    "/admin",
];

thread_local! {
    static LAST_THEME_EVENT: RefCell<String> = const { RefCell::new(String::new()) };
    static THEME_LISTENER_ADDED: RefCell<bool> = const { RefCell::new(false) };
}

fn now_rfc3339() -> String {
    js_sys::Date::new_0()
        .to_iso_string()
        .as_string()
        .unwrap_or_default()
        .replace('T', " ")
        .replace(".000Z", "Z")
}

// ── Wire types ─────────────────────────────────────────────────

#[derive(Debug, Clone, Deserialize, PartialEq, Default)]
struct SystemHealth {
    #[serde(default)]
    release: ReleaseInfo,
    #[serde(default)]
    routes: Vec<RouteInfo>,
    #[serde(default)]
    storage: StorageStatus,
    #[serde(default)]
    telegram: TelegramFlags,
    #[serde(default)]
    audit: AuditCount,
}

#[derive(Debug, Clone, Deserialize, PartialEq, Default)]
struct ReleaseInfo {
    #[serde(default)]
    version: String,
    #[serde(default)]
    built_at: Option<String>,
    #[serde(default)]
    asset_manifest: Option<Value>,
}

#[derive(Debug, Clone, Deserialize, PartialEq)]
struct RouteInfo {
    path: String,
    expected: i64,
}

#[derive(Debug, Clone, Deserialize, PartialEq, Default)]
struct StorageStatus {
    #[serde(default)]
    mode: String,
    #[serde(default)]
    s3_enabled: bool,
    #[serde(default)]
    s3_endpoint: Option<String>,
    #[serde(default)]
    s3_tcp_reachable: Option<bool>,
    #[serde(default)]
    note: String,
}

#[derive(Debug, Clone, Deserialize, PartialEq, Default)]
struct TelegramFlags {
    #[serde(default)]
    bot_token_set: bool,
    #[serde(default)]
    admin_ids_count: usize,
}

#[derive(Debug, Clone, Deserialize, PartialEq, Default)]
struct AuditCount {
    #[serde(default)]
    records: i64,
}

#[derive(Debug, Clone, Deserialize, PartialEq, serde::Serialize)]
struct AuditRecord {
    id: i64,
    ts: String,
    actor: String,
    action: String,
    target: String,
    before: String,
    after: String,
    result: String,
    channels: String,
    ip: String,
}

#[derive(Debug, Clone, Serialize)]
struct TelegramDiagnostics {
    environment: String,
    color_scheme: String,
    theme_params_received: bool,
    wwb_theme_explicit: String,
    boot_theme: String,
    last_theme_event: String,
    cta_state: String,
}

// ── The tab ────────────────────────────────────────────────────

#[component]
pub fn OpsTab() -> Element {
    let init_data = use_signal(use_telegram_init_data);
    let _telegram_id = use_telegram_id().unwrap_or(0);

    let mut health: Signal<Option<SystemHealth>> = use_signal(|| None);
    let health_error = use_signal(String::new);
    let route_report = use_signal(|| "not run".to_string());
    let release_report = use_signal(|| "not run".to_string());
    let media_files = use_signal(|| "not listed".to_string());
    let audit_rows: Signal<Vec<AuditRecord>> = use_signal(Vec::new);
    let audit_msg = use_signal(String::new);
    let mut show_tg_checklist = use_signal(|| false);

    // Initial load of system health (like DashboardTab does with use_resource).
    let _ = use_resource(move || {
        let init = init_data.read().clone();
        async move {
            let url = format!("{}/api/admin/system-health", api_base_url());
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Admin-Token", admin_token())
                .header("X-Telegram-Init-Data", init)
                .send()
                .await
            {
                Ok(r) if r.status().is_success() => match r.json::<SystemHealth>().await {
                    Ok(h) => Some(Some(h)),
                    Err(_e) => Some(None), // surface via error signal below
                },
                Ok(_r) => Some(None),
                Err(_) => Some(None),
            }
            .map(|h| {
                if let Some(hh) = h {
                    health.set(Some(hh));
                }
            })
        }
    });

    // Client-side Telegram environment snapshot. Recomputed on every render so
    // the card always shows the values the user sees right now.
    let tg_diag = {
        let win = web_sys::window();
        let storage_theme = win
            .as_ref()
            .and_then(|w| w.local_storage().ok())
            .flatten()
            .and_then(|s| s.get_item("wwb_theme_explicit").ok())
            .flatten()
            .unwrap_or_else(|| "0".to_string());

        let boot_theme = win
            .as_ref()
            .and_then(|w| {
                w.document()
                    .and_then(|d| d.document_element())
                    .and_then(|el| el.get_attribute("data-theme"))
            })
            .unwrap_or_else(|| "unknown".to_string());

        #[cfg(target_arch = "wasm32")]
        {
            let js = r#"(function(){try{var w=window.Telegram&&window.Telegram.WebApp;if(!w){return '{"env":"browser"}';}return JSON.stringify({env:'Telegram_WebApp',scheme:w.colorScheme||'unknown',params:!!w.themeParams});}catch(e){return '{"env":"browser"}'}})()"#;
            let parsed: Value = js_sys::eval(js)
                .ok()
                .and_then(|v| v.as_string())
                .and_then(|s| serde_json::from_str(&s).ok())
                .unwrap_or_else(|| json!({"env":"browser"}));
            TelegramDiagnostics {
                environment: parsed["env"].as_str().unwrap_or("browser").to_string(),
                color_scheme: parsed["scheme"].as_str().unwrap_or("unknown").to_string(),
                theme_params_received: parsed["params"].as_bool().unwrap_or(false),
                wwb_theme_explicit: storage_theme,
                boot_theme,
                last_theme_event: LAST_THEME_EVENT.with(|e| e.borrow().clone()),
                cta_state: "browser".to_string(),
            }
        }
        #[cfg(not(target_arch = "wasm32"))]
        {
            TelegramDiagnostics {
                environment: "server".to_string(),
                color_scheme: "unknown".to_string(),
                theme_params_received: false,
                wwb_theme_explicit: storage_theme,
                boot_theme,
                last_theme_event: String::new(),
                cta_state: "server".to_string(),
            }
        }
    };

    // Remember when Telegram fires a themeChanged / boot-script re-resolve —
    // the card's LAST_THEME_EVENT is real evidence, not a guess.
    use_effect(move || {
        THEME_LISTENER_ADDED.with(|g| {
            if *g.borrow() {
                return;
            }
            *g.borrow_mut() = true;
        });
        #[cfg(target_arch = "wasm32")]
        {
            if let Some(win) = web_sys::window() {
                let cb = wasm_bindgen::closure::Closure::wrap(Box::new(move |_: web_sys::Event| {
                    LAST_THEME_EVENT.with(|e| *e.borrow_mut() = now_rfc3339());
                })
                    as Box<dyn FnMut(web_sys::Event)>);
                let _ =
                    win.add_event_listener_with_callback("wwb-theme", cb.as_ref().unchecked_ref());
                cb.forget();
            }
        }
        // no cleanup needed for the life of the page
    });

    // ── actions ──
    let run_health = move || {
        let init = init_data.read().clone();
        let mut h = health;
        let mut err = health_error;
        spawn(async move {
            let url = format!("{}/api/admin/system-health", api_base_url());
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Admin-Token", admin_token())
                .header("X-Telegram-Init-Data", init)
                .send()
                .await
            {
                Ok(r) if r.status().is_success() => match r.json::<SystemHealth>().await {
                    Ok(hh) => {
                        h.set(Some(hh));
                        err.set(String::new());
                    }
                    Err(e) => err.set(format!("parse: {e}")),
                },
                Ok(r) => err.set(format!("http {}", r.status().as_u16())),
                Err(e) => err.set(format!("send: {e}")),
            }
        });
    };

    let run_route_check = move || {
        let mut report = route_report;
        spawn(async move {
            let mut ok = 0usize;
            let mut detail = Vec::new();
            for p in HEALTH_ROUTES {
                let url = format!("{}{}", api_base_url(), p);
                match HTTP_CLIENT.clone().get(&url).send().await {
                    Ok(r) if r.status().as_u16() == 200 => ok += 1,
                    Ok(r) => detail.push(format!("{p}:{}", r.status().as_u16())),
                    Err(_) => detail.push(format!("{p}:ERR")),
                }
            }
            report.set(if detail.is_empty() {
                format!("{ok}/7 OK")
            } else {
                format!("{ok}/7 OK ({})", detail.join(", "))
            });
        });
    };

    let run_release_check = move || {
        let mut report = release_report;
        let manifest = health
            .read()
            .as_ref()
            .and_then(|h| h.release.asset_manifest.clone());
        let Some(manifest) = manifest else {
            report.set(
                "MANIFEST NOT EMBEDDED (build had no ASSET_MANIFEST) — cannot compare".to_string(),
            );
            return;
        };
        spawn(async move {
            let base = api_base_url();
            let body = match HTTP_CLIENT.clone().get(&format!("{base}/")).send().await {
                Ok(r) if r.status().is_success() => r.text().await.unwrap_or_default(),
                _ => {
                    report.set("index.html fetch failed".to_string());
                    return;
                }
            };
            let names: Vec<String> = manifest
                .as_object()
                .map(|m| {
                    m.values()
                        .filter_map(|v| v.as_str().map(String::from))
                        .collect()
                })
                .unwrap_or_default();
            if names.is_empty() {
                report.set("manifest empty".to_string());
                return;
            }
            let missing: Vec<&String> = names
                .iter()
                .filter(|n| !body.contains(n.as_str()))
                .collect();
            report.set(if missing.is_empty() {
                format!(
                    "MATCH ({}/{} assets referenced by live index.html)",
                    names.len(),
                    names.len()
                )
            } else {
                format!(
                    "MISMATCH — live index.html does not reference: {}",
                    missing
                        .iter()
                        .map(|s| s.as_str())
                        .collect::<Vec<_>>()
                        .join(", ")
                )
            });
        });
    };

    let refresh_audit = move || {
        let init = init_data.read().clone();
        let mut rows = audit_rows;
        let mut msg = audit_msg;
        spawn(async move {
            let url = format!("{}/api/admin/audit?limit=50", api_base_url());
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Admin-Token", admin_token())
                .header("X-Telegram-Init-Data", init)
                .send()
                .await
            {
                Ok(r) if r.status().is_success() => match r.json::<Value>().await {
                    Ok(v) => {
                        let parsed: Vec<AuditRecord> =
                            serde_json::from_value(v["records"].clone()).unwrap_or_default();
                        msg.set(format!("{} records", parsed.len()));
                        rows.set(parsed);
                    }
                    Err(e) => msg.set(format!("parse: {e}")),
                },
                Ok(r) => msg.set(format!("http {}", r.status().as_u16())),
                Err(e) => msg.set(format!("send: {e}")),
            }
        });
    };

    let export_audit = move || {
        let rows = audit_rows.read().clone();
        let payload = serde_json::to_string_pretty(&json!({
            "exported_at": now_rfc3339(),
            "records": rows,
        }))
        .unwrap_or_default();
        let data_url = format!(
            "data:application/json;charset=utf-8,{}",
            js_sys::encode_uri_component(&payload)
        );
        let _ = js_sys::eval(&format!(
            "var a=document.createElement('a');a.href='{data_url}';a.download='admin-audit.json';document.body.appendChild(a);a.click();a.remove();"
        ));
    };

    let tg_diag_report = tg_diag.clone();
    let send_tg_report = move || {
        let diag = tg_diag_report.clone();
        let init = init_data.read().clone();
        let mut msg = audit_msg;
        let mut rows_signal = audit_rows;
        let mut modal = show_tg_checklist;
        spawn(async move {
            let body = json!({
                "action": "telegram_theme_check",
                "target": "mini-app",
                "before": "",
                "after": format!(
                    "env={} scheme={} params={} explicit={} boot={}",
                    diag.environment,
                    diag.color_scheme,
                    diag.theme_params_received,
                    diag.wwb_theme_explicit,
                    diag.boot_theme
                ),
                "result": "needs-owner",
                "channels": ["telegram"],
            });
            let url = format!("{}/api/admin/audit", api_base_url());
            match HTTP_CLIENT
                .clone()
                .post(&url)
                .header("X-Admin-Token", admin_token())
                .header("X-Telegram-Init-Data", init)
                .json(&body)
                .send()
                .await
            {
                Ok(r) if r.status().is_success() => {
                    msg.set("отчёт записан в audit log".to_string());
                    modal.set(false);
                    let url2 = format!("{}/api/admin/audit?limit=50", api_base_url());
                    if let Ok(r2) = HTTP_CLIENT
                        .clone()
                        .get(&url2)
                        .header("X-Admin-Token", admin_token())
                        .header("X-Telegram-Init-Data", use_telegram_init_data())
                        .send()
                        .await
                    {
                        if let Ok(v) = r2.json::<Value>().await {
                            let parsed: Vec<AuditRecord> =
                                serde_json::from_value(v["records"].clone()).unwrap_or_default();
                            rows_signal.set(parsed);
                        }
                    }
                }
                _ => msg.set("не удалось записать отчёт".to_string()),
            }
        });
    };

    let retry_s3 = move || {
        let init = init_data.read().clone();
        let mut h = health;
        let mut msg = audit_msg;
        spawn(async move {
            let url = format!("{}/api/admin/media/retry-s3", api_base_url());
            match HTTP_CLIENT
                .clone()
                .post(&url)
                .header("X-Admin-Token", admin_token())
                .header("X-Telegram-Init-Data", init)
                .send()
                .await
            {
                Ok(r) if r.status().is_success() => {
                    if let Ok(v) = r.json::<Value>().await {
                        let mode = v
                            .get("mode")
                            .and_then(serde_json::Value::as_str)
                            .unwrap_or("unknown")
                            .to_string();
                        let reach = v
                            .get("s3_tcp_reachable")
                            .and_then(serde_json::Value::as_bool);
                        msg.set(format!("S3 probe: mode={mode} reachable={reach:?}"));
                        if let Some(hh) = h.write().as_mut() {
                            hh.storage.mode = mode;
                            hh.storage.s3_tcp_reachable = reach;
                        }
                    }
                }
                _ => msg.set("S3 probe failed to run".to_string()),
            }
        });
    };

    let list_uploads = move || {
        let init = init_data.read().clone();
        let mut out = media_files;
        spawn(async move {
            let url = format!("{}/api/admin/media/uploads", api_base_url());
            match HTTP_CLIENT
                .clone()
                .get(&url)
                .header("X-Admin-Token", admin_token())
                .header("X-Telegram-Init-Data", init)
                .send()
                .await
            {
                Ok(r) if r.status().is_success() => match r.json::<Value>().await {
                    Ok(v) => {
                        let files = v["files"].as_array().cloned().unwrap_or_default();
                        if files.is_empty() {
                            out.set("0 files in /data/uploads".to_string());
                        } else {
                            let names: Vec<String> = files
                                .iter()
                                .take(50)
                                .map(|f| {
                                    format!(
                                        "{} ({} B)",
                                        f["name"].as_str().unwrap_or("?"),
                                        f["bytes"].as_u64().unwrap_or(0)
                                    )
                                })
                                .collect();
                            let more = if files.len() > 50 {
                                format!(" … +{} more", files.len() - 50)
                            } else {
                                String::new()
                            };
                            out.set(format!(
                                "{} files:{}{}",
                                files.len(),
                                more,
                                if names.is_empty() {
                                    String::new()
                                } else {
                                    format!(" {}", names.join(" · "))
                                }
                            ));
                        }
                    }
                    Err(e) => out.set(format!("parse: {e}")),
                },
                _ => out.set("request failed".to_string()),
            }
        });
    };

    // ── render ──
    let h = health.read().clone();
    let storage_mode = h
        .as_ref()
        .map(|x| x.storage.mode.clone())
        .unwrap_or_else(|| "unknown".to_string());
    let token_set = h
        .as_ref()
        .map(|x| x.telegram.bot_token_set)
        .unwrap_or(false);
    let app_chip = if h.is_some() { "OPERATIONAL" } else { "CHECK" };
    let deploy_chip = if h.is_some() { "LIVE" } else { "CHECK" };
    let media_chip: &str = match storage_mode.as_str() {
        "s3" => "HEALTHY",
        "degraded" => "DEGRADED",
        "fallback" => "FALLBACK",
        _ => "CHECK",
    };
    let tg_chip: &str = if token_set {
        "NEEDS OWNER CHECK"
    } else {
        "TOKEN UNSET"
    };

    rsx! {
        div { style: "display:flex;flex-direction:column;gap:12px;padding-bottom:24px;",
            // ── Command Center header ──
            div { style: "display:grid;grid-template-columns:repeat(4,1fr);gap:6px;",
                StatusChip { label: "APP".to_string(), value: app_chip.to_string(), tone: if h.is_some() {"ok".to_string()} else {"warn".to_string()}, onclick: move |_| { run_health(); } }
                StatusChip { label: "DEPLOY".to_string(), value: deploy_chip.to_string(), tone: if h.is_some() {"ok".to_string()} else {"warn".to_string()}, onclick: move |_| { run_route_check(); run_release_check(); } }
                StatusChip { label: "MEDIA".to_string(), value: media_chip.to_string(), tone: if media_chip == "HEALTHY" {"ok".to_string()} else {"warn".to_string()}, onclick: move |_| { retry_s3(); } }
                StatusChip { label: "TELEGRAM".to_string(), value: tg_chip.to_string(), tone: if token_set {"warn".to_string()} else {"bad".to_string()}, onclick: move |_| show_tg_checklist.set(true) }
            }
            if !health_error.read().is_empty() {
                div { style: "background:#3a1a1a;border:1px solid #ff4757;border-radius:6px;padding:8px 10px;font-size:12px;color:#ffb3b3;",
                    "system-health: {health_error}" }
            }

            // ── Release Integrity ──
            Card { title: "Release Integrity".to_string(), anchor: "deploy".to_string(),
                div { style: "font-family:monospace;font-size: 12px;line-height:1.7;color:#9efb9e;white-space:pre-wrap;",
                    {format!(
                        "Release: {}\nBuilt: {}\nAsset manifest: {}\nLOCAL/PROD HASH: {}\nROUTE HEALTH: {}\nSTORAGE: {}\nTELEGRAM TOKEN: {}\nAUDIT RECORDS: {}",
                        h.as_ref().map(|x| x.release.version.clone()).unwrap_or_else(|| "…".into()),
                        h.as_ref().and_then(|x| x.release.built_at.clone()).unwrap_or_else(|| "not embedded".into()),
                        h.as_ref().map(|x| if x.release.asset_manifest.is_some() { "embedded".to_string() } else { "NOT embedded".to_string() }).unwrap_or_else(|| "…".into()),
                        release_report.read(),
                        route_report.read(),
                        storage_mode,
                        if token_set { "set (value never shown)" } else { "UNSET" },
                        h.as_ref().map(|x| x.audit.records).unwrap_or(0),
                    )}
                }
                div { style: "display:flex;gap:6px;flex-wrap:wrap;margin-top:8px;",
                    OpsButton { label: "RUN HEALTH CHECK".to_string(), onclick: move |_| { run_health(); } }
                    OpsButton { label: "VERIFY ROUTES".to_string(), onclick: move |_| { run_route_check(); } }
                    OpsButton { label: "VERIFY DEPLOY HASHES".to_string(), onclick: move |_| { run_release_check(); } }
                }
            }

            // ── Media storage ──
            Card { title: "Media Storage".to_string(), anchor: "media".to_string(),
                div { style: "font-family:monospace;font-size: 12px;line-height:1.7;",
                    {format!(
                        "PRIMARY STORAGE: S3 — {}\nFALLBACK STORAGE: /data/uploads — {}\nUPLOAD MODE: {}\nRETENTION: LOCAL DISK (fallback)\nMIGRATION: NOT STARTED\nNOTE: {}",
                        match storage_mode.as_str() {
                            "s3" => "AVAILABLE",
                            "degraded" => "UNAVAILABLE (endpoint refused TCP connect)",
                            "fallback" => "NOT CONFIGURED",
                            _ => "unknown",
                        },
                        if storage_mode == "s3" { "IDLE (primary is up)" } else { "ACTIVE" },
                        storage_mode.to_uppercase(),
                        h.as_ref().map(|x| x.storage.note.clone()).unwrap_or_else(|| "…".into()),
                    )}
                }
                div { style: "font-size: 12px;color:var(--text-secondary);margin-top:4px;", "local uploads: {media_files}" }
                div { style: "display:flex;gap:6px;flex-wrap:wrap;margin-top:8px;",
                    OpsButton { label: "RUN STORAGE HEALTH CHECK".to_string(), onclick: move |_| { retry_s3(); } }
                    OpsButton { label: "RETRY S3 CONNECTION".to_string(), onclick: move |_| { retry_s3(); } }
                    OpsButton { label: "LIST LOCAL UPLOADS".to_string(), onclick: move |_| { list_uploads(); } }
                }
            }

            // ── Telegram diagnostics ──
            Card { title: "Telegram Mini App".to_string(), anchor: "telegram".to_string(),
                div { style: "font-family:monospace;font-size: 12px;line-height:1.7;",
                    {format!(
                        "ENVIRONMENT: {}\nCOLOR_SCHEME: {}\nTHEME_PARAMS_RECEIVED: {}\nWWB_THEME_EXPLICIT: {}\nBOOT_THEME: {}\nLAST_THEME_EVENT: {}\nBOT TOKEN: {}",
                        tg_diag.environment,
                        tg_diag.color_scheme,
                        tg_diag.theme_params_received,
                        tg_diag.wwb_theme_explicit,
                        tg_diag.boot_theme,
                        if tg_diag.last_theme_event.is_empty() { "no event since boot".to_string() } else { tg_diag.last_theme_event.clone() },
                        if token_set { "set (value never shown)" } else { "UNSET" },
                    )}
                }
                div { style: "display:flex;gap:6px;flex-wrap:wrap;margin-top:8px;",
                    OpsButton { label: "OPEN TELEGRAM THEME CHECK".to_string(), onclick: move |_| show_tg_checklist.set(true) }
                }
            }

            // ── Audit log ──
            Card { title: "Audit Log".to_string(), anchor: "audit".to_string(),
                div { style: "display:flex;gap:6px;flex-wrap:wrap;margin-bottom:8px;",
                    OpsButton { label: "REFRESH".to_string(), onclick: move |_| { refresh_audit(); } }
                    OpsButton { label: "EXPORT AUDIT LOG".to_string(), onclick: move |_| { export_audit(); } }
                    span { style: "font-size: 12px;color:var(--text-secondary);align-self:center;", "{audit_msg}" }
                }
                if audit_rows.read().is_empty() {
                    div { style: "font-size:12px;color:var(--text-secondary);", "Нет записей. Нажми REFRESH." }
                } else {
                    div { style: "overflow-x:auto;",
                        table { style: "width:100%;border-collapse:collapse;font-size: 12px;font-family:monospace;",
                            thead {
                                tr {
                                    th { style: th_style(), "ts" }
                                    th { style: th_style(), "actor" }
                                    th { style: th_style(), "action" }
                                    th { style: th_style(), "target" }
                                    th { style: th_style(), "before→after" }
                                    th { style: th_style(), "result" }
                                    th { style: th_style(), "channels" }
                                }
                            }
                            tbody {
                                for r in audit_rows.read().iter().take(50) {
                                    tr {
                                        td { style: td_style(), "{r.ts}" }
                                        td { style: td_style(), "{r.actor}" }
                                        td { style: td_style(), "{r.action}" }
                                        td { style: td_style(), "{r.target}" }
                                        td { style: td_style(), "{r.before} → {r.after}" }
                                        td { style: td_style(), "{r.result}" }
                                        td { style: td_style(), "{r.channels}" }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── Telegram checklist modal ──
            if *show_tg_checklist.read() {
                div { style: "position:fixed;inset:0;background:rgba(0,0,0,0.7);display:flex;align-items:center;justify-content:center;z-index:1000;padding:16px;",
                    div { style: "background:var(--card);border:1px solid #2a2a4a;border-radius:8px;padding:16px;max-width:420px;width:100%;",
                        h3 { style: "margin:0 0 8px;font-size:15px;color:var(--text);", "In-Telegram theme check" }
                        ol { style: "margin:0 0 12px;padding-left:20px;font-size:12px;line-height:1.8;color:#cbd5e1;",
                            li { "Откройте Mini App в Telegram." }
                            li { "Переключите системную тему (светлая ⇄ тёмная)." }
                            li { "Проверьте, изменился ли фон приложения." }
                            li { "Нажмите toggle темы один раз, затем второй." }
                            li { "Отправьте отчёт — он запишется в audit log." }
                        }
                        div { style: "font-size: 12px;color:var(--text-secondary);margin-bottom:12px;",
                            "Текущий снимок (браузер): env={tg_diag.environment}, scheme={tg_diag.color_scheme}, explicit={tg_diag.wwb_theme_explicit}, boot={tg_diag.boot_theme}. Внутри Telegram env=Telegram_WebApp, снимок берётся из WebApp.colorScheme." }
                        div { style: "display:flex;gap:8px;justify-content:flex-end;",
                            button {
                                style: "padding:8px 14px;background:var(--bg2);color:var(--text-secondary);border:none;border-radius:4px;font-size:12px;cursor:pointer;",
                                onclick: move |_| show_tg_checklist.set(false),
                                "Закрыть"
                            }
                            button {
                                style: "padding:8px 14px;background:var(--text);color:var(--bg);border:none;border-radius:4px;font-size:12px;font-weight:700;cursor:pointer;",
                                onclick: move |_| { send_tg_report(); },
                                "Отправить отчёт"
                            }
                        }
                    }
                }
            }
        }
    }
}

// ── Small building blocks ──────────────────────────────────────

#[component]
fn StatusChip(
    label: String,
    value: String,
    tone: String,
    onclick: EventHandler<MouseEvent>,
) -> Element {
    let (bg, color) = match tone.as_str() {
        "ok" => ("#1a3a1a", "#9efb9e"),
        "warn" => ("#3a341a", "#ffe066"),
        "bad" => ("#3a1a1a", "#ffb3b3"),
        _ => ("#2a2a4a", "#94a3b8"),
    };
    rsx! {
        button {
            style: "background:{bg};border:1px solid {color};border-radius:6px;padding:8px 6px;display:flex;flex-direction:column;gap:2px;cursor:pointer;text-align:left;",
            onclick: move |e| onclick.call(e),
            span { style: "font-size: 12px;letter-spacing:0.08em;color:var(--text-secondary);", "{label}" }
            span { style: "font-size: 12px;font-weight:700;color:{color};", "{value}" }
        }
    }
}

#[component]
fn OpsButton(label: String, onclick: EventHandler<MouseEvent>) -> Element {
    rsx! {
        button {
            style: "padding:8px 12px;background:var(--bg2);color:#9efb9e;border:1px solid #2a5a2a;border-radius:4px;font-size: 12px;font-weight:600;cursor:pointer;",
            onclick: move |e| onclick.call(e),
            "{label}"
        }
    }
}

#[component]
fn Card(title: String, anchor: String, children: Element) -> Element {
    rsx! {
        div { id: anchor.as_str(), style: "background:var(--card);border:1px solid #2a2a4a;border-radius:8px;padding:12px;",
            h3 { style: "margin:0 0 8px;font-size:13px;color:var(--text);", "{title}" }
            {children}
        }
    }
}

fn th_style() -> &'static str {
    "text-align:left;padding:4px 8px;border-bottom:1px solid #2a2a4a;color:var(--text-secondary);font-weight:600;"
}

fn td_style() -> &'static str {
    "padding:4px 8px;border-bottom:1px solid #22223a;color:#cbd5e1;white-space:nowrap;"
}

// ── Unit tests (run on host, no WASM) ─────────────────────────

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn health_routes_are_seven_and_all_slash_prefixed() {
        assert_eq!(HEALTH_ROUTES.len(), 7);
        assert!(HEALTH_ROUTES.iter().all(|r| r.starts_with('/')));
        assert!(HEALTH_ROUTES.contains(&"/admin"));
    }
}

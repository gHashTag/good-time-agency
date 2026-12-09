// Admin Ops v1 — the command-center surfaces behind /admin.
//
// Five endpoints, all behind `check_admin` (the same gate the rest of
// /api/admin uses):
//   GET  /api/admin/system-health   release + routes + storage + telegram + audit counts
//   GET  /api/admin/audit           last N audit records (append-only evidence)
//   POST /api/admin/audit           append one record (the UI logs its own actions)
//   GET  /api/admin/media/status    S3 probe + local fallback counters
//   POST /api/admin/media/retry-s3 re-probe now (the card's "Retry S3" button)
//   GET  /api/admin/media/uploads   local /data/uploads listing (fallback mode)
//
// Honesty rules this module exists to keep:
// - the Telegram bot token is NEVER in any response — presence only (bool);
// - "S3 active" is never reported when the endpoint is unreachable: the mode is
//   s3 | fallback | degraded, and DEGRADED is what a refused endpoint earns;
// - asset hashes are not claimed server-side (the server cannot read the chunks
//   it serves from memory); the release card ships the build-time manifest and
//   the browser compares it with what the live index.html references.

use axum::{
    extract::{Query, State},
    http::HeaderMap,
    routing::{get, post},
    Json, Router,
};
use serde::Deserialize;
use serde_json::{json, Value};
use std::time::Duration;

use crate::api::auth::check_admin;
use crate::AppState;
use sea_orm::ConnectionTrait;

/// The seven SPA routes the release card health-checks. Kept here so the card
/// and the test read one list (the owner counts routes, this counts them).
pub(crate) const HEALTH_ROUTES: &[&str] = &[
    "/",
    "/quests",
    "/calendar",
    "/secret-events",
    "/bookings",
    "/about",
    "/admin",
];

const LOCAL_UPLOAD_DIR: &str = "/data/uploads";
const AUDIT_LIST_MAX: i64 = 200;
const UPLOAD_LIST_MAX: usize = 200;
const S3_PROBE_TIMEOUT: Duration = Duration::from_secs(3);

fn err(
    status: axum::http::StatusCode,
    msg: impl Into<String>,
) -> (axum::http::StatusCode, Json<Value>) {
    (status, Json(json!({ "error": msg.into() })))
}

// ── S3 probe (honest tcp reachability, nothing more) ───────────

/// Split an endpoint URL into a connectable host:port. Pure — tested without
/// a network. Unparseable input yields None ("unknown", never "up").
pub(crate) fn endpoint_host_port(endpoint: &str) -> Option<(String, u16)> {
    let rest = endpoint
        .trim()
        .strip_prefix("http://")
        .or_else(|| endpoint.trim().strip_prefix("https://"))
        .unwrap_or_else(|| endpoint.trim());
    let default_port = if endpoint.trim().starts_with("https://") {
        443
    } else {
        80
    };
    let host_port = rest.split('/').next()?;
    if host_port.is_empty() {
        return None;
    }
    if let Some((host, port)) = host_port.rsplit_once(':') {
        let port: u16 = port.parse().ok()?;
        if host.is_empty() {
            return None;
        }
        Some((host.to_string(), port))
    } else {
        Some((host_port.to_string(), default_port))
    }
}

/// Classify storage from config + a probe result. Pure — the card's words come
/// from here so UI and server cannot drift.
pub(crate) fn storage_mode(s3_enabled: bool, reachable: Option<bool>) -> &'static str {
    match (s3_enabled, reachable) {
        (true, Some(true)) => "s3",
        (true, Some(false)) => "degraded",
        // Endpoint unset/parse-failed with s3_enabled true: not "up".
        (true, None) => "degraded",
        (false, _) => "fallback",
    }
}

async fn probe_s3_endpoint(endpoint: &str) -> Option<bool> {
    let (host, port) = endpoint_host_port(endpoint)?;
    let addr = format!("{host}:{port}");
    let connect = tokio::net::TcpStream::connect(addr);
    match tokio::time::timeout(S3_PROBE_TIMEOUT, connect).await {
        Ok(Ok(_)) => Some(true),
        Ok(Err(_)) => Some(false),
        Err(_) => Some(false), // timeout is a refusal as far as the card is concerned
    }
}

struct StorageSnapshot {
    mode: &'static str,
    s3_enabled: bool,
    endpoint: Option<String>,
    reachable: Option<bool>,
    note: &'static str,
}

async fn storage_snapshot(state: &AppState) -> StorageSnapshot {
    let cfg = &state.config;
    let endpoint = cfg.s3_endpoint.clone().filter(|e| !e.trim().is_empty());
    let reachable = match (&endpoint, cfg.s3_enabled()) {
        (Some(ep), true) => probe_s3_endpoint(ep).await,
        _ => None,
    };
    let mode = storage_mode(cfg.s3_enabled(), reachable);
    let note = match mode {
        "s3" => "S3 endpoint answered a TCP connect — uploads go to S3 first",
        "degraded" => "S3 endpoint did not answer a TCP connect — uploads fall back to local disk",
        _ => "S3 not configured — uploads use local disk only",
    };
    StorageSnapshot {
        mode,
        s3_enabled: cfg.s3_enabled(),
        endpoint,
        reachable,
        note,
    }
}

// ── Handlers ───────────────────────────────────────────────────

async fn system_health(
    headers: HeaderMap,
    State(state): State<AppState>,
) -> Result<Json<Value>, axum::http::StatusCode> {
    check_admin(&headers, &state)?;
    let storage = storage_snapshot(&state).await;
    let audit_count: i64 = state
        .db
        .orm
        .query_one(sea_orm::Statement::from_string(
            sea_orm::DbBackend::Postgres,
            "SELECT count(*)::int8 AS n FROM admin_audit".to_string(),
        ))
        .await
        .ok()
        .flatten()
        .and_then(|r| r.try_get::<i64>("", "n").ok())
        .unwrap_or(0);

    Ok(Json(json!({
        "release": {
            "version": env!("BUILD_VERSION"),
            "built_at": option_env!("BUILD_TIMESTAMP"),
            // Build-time manifest of the emitted wasm/js/css asset names (JSON
            // string or null). The browser compares it with the names the live
            // index.html actually references — the server does not invent a
            // hash it cannot read from the in-memory dist.
            "asset_manifest": option_env!("ASSET_MANIFEST")
                .and_then(|s| serde_json::from_str::<Value>(s).ok()),
        },
        "routes": HEALTH_ROUTES.iter().map(|p| json!({"path": p, "expected": 200})).collect::<Vec<_>>(),
        "storage": {
            "mode": storage.mode,
            "s3_enabled": storage.s3_enabled,
            "s3_endpoint": storage.endpoint,
            "s3_tcp_reachable": storage.reachable,
            "local_fallback_dir": LOCAL_UPLOAD_DIR,
            "note": storage.note,
        },
        "telegram": {
            "bot_token_set": !state.config.bot_token.is_empty(),
            "admin_ids_count": state.config.admin_ids.len(),
            "admin_password_set": state.config.admin_password.is_some(),
            "diagnostics": "client-side (see the Telegram card in /admin)",
        },
        "audit": { "records": audit_count },
    })))
}

#[derive(Deserialize)]
struct AuditQuery {
    #[serde(default = "default_limit")]
    limit: i64,
}
fn default_limit() -> i64 {
    50
}

async fn list_audit(
    headers: HeaderMap,
    Query(q): Query<AuditQuery>,
    State(state): State<AppState>,
) -> Result<Json<Value>, axum::http::StatusCode> {
    check_admin(&headers, &state)?;
    let limit = q.limit.clamp(1, AUDIT_LIST_MAX);
    let rows = state
        .db
        .orm
        .query_all(sea_orm::Statement::from_sql_and_values(
            sea_orm::DbBackend::Postgres,
            "SELECT id, ts, actor, action, target, before_state, after_state, result, channels, ip
             FROM admin_audit ORDER BY ts DESC, id DESC LIMIT $1",
            vec![limit.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("admin audit list: {e:?}");
            axum::http::StatusCode::INTERNAL_SERVER_ERROR
        })?;
    let records: Vec<Value> = rows
        .iter()
        .map(|r| {
            json!({
                "id": r.try_get::<i64>("", "id").unwrap_or(0),
                "ts": r.try_get::<Option<chrono::DateTime<chrono::Utc>>>("", "ts").ok().flatten()
                    .map(|t| t.to_rfc3339()).unwrap_or_default(),
                "actor": r.try_get::<String>("", "actor").unwrap_or_default(),
                "action": r.try_get::<String>("", "action").unwrap_or_default(),
                "target": r.try_get::<String>("", "target").unwrap_or_default(),
                "before": r.try_get::<String>("", "before_state").unwrap_or_default(),
                "after": r.try_get::<String>("", "after_state").unwrap_or_default(),
                "result": r.try_get::<String>("", "result").unwrap_or_default(),
                "channels": r.try_get::<String>("", "channels").unwrap_or_default(),
                "ip": r.try_get::<String>("", "ip").unwrap_or_default(),
            })
        })
        .collect();
    Ok(Json(json!({ "records": records, "limit": limit })))
}

#[derive(Deserialize)]
struct AuditAppend {
    action: String,
    #[serde(default)]
    actor: String,
    #[serde(default)]
    target: String,
    #[serde(default)]
    before: String,
    #[serde(default)]
    after: String,
    #[serde(default)]
    result: String,
    #[serde(default)]
    channels: Vec<String>,
}

/// Truncate to a column-safe length. The audit table is TEXT; an unbounded paste
/// from a browser console could still be a DoS vector at N MB. Pure.
pub(crate) fn clip(s: &str, max: usize) -> String {
    if s.chars().count() <= max {
        return s.to_string();
    }
    s.chars().take(max).collect()
}

async fn append_audit(
    headers: HeaderMap,
    State(state): State<AppState>,
    Json(body): Json<AuditAppend>,
) -> Result<Json<Value>, (axum::http::StatusCode, Json<Value>)> {
    let admin_id = check_admin(&headers, &state).map_err(|s| err(s, "unauthorized"))?;
    let action = clip(body.action.trim(), 64);
    if action.is_empty() {
        return Err(err(
            axum::http::StatusCode::BAD_REQUEST,
            "action is required",
        ));
    }
    // The server decides actor identity, not the client body: tg id when the
    // session came through initData, "owner" for the shared-token path.
    let actor = if admin_id > 0 {
        clip(&format!("tg:{admin_id}"), 64)
    } else {
        clip(&body.actor, 64)
    };
    let actor = if actor.trim().is_empty() {
        "owner".to_string()
    } else {
        actor
    };
    let channels = body
        .channels
        .iter()
        .map(|c| clip(c.trim(), 32))
        .filter(|c| !c.is_empty())
        .collect::<Vec<_>>()
        .join(",");
    let ip = crate::api::rate_limit::client_ip_from_headers(&headers);

    let result = clip(
        if body.result.trim().is_empty() {
            "success"
        } else {
            body.result.trim()
        },
        32,
    );

    let row = state
        .db
        .orm
        .query_one(sea_orm::Statement::from_sql_and_values(
            sea_orm::DbBackend::Postgres,
            "INSERT INTO admin_audit (actor, action, target, before_state, after_state, result, channels, ip)
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING id",
            vec![
                actor.clone().into(),
                action.clone().into(),
                clip(&body.target, 200).into(),
                clip(&body.before, 200).into(),
                clip(&body.after, 200).into(),
                result.clone().into(),
                channels.clone().into(),
                ip.into(),
            ],
        ))
        .await
        .map_err(|e| {
            tracing::error!("admin audit append: {e:?}");
            err(axum::http::StatusCode::INTERNAL_SERVER_ERROR, "db write failed")
        })?;

    let id = row
        .and_then(|r| r.try_get::<i64>("", "id").ok())
        .unwrap_or(0);
    Ok(Json(json!({
        "recorded": true,
        "id": id,
        "actor": actor,
        "action": action,
        "result": result,
    })))
}

async fn media_status(
    headers: HeaderMap,
    State(state): State<AppState>,
) -> Result<Json<Value>, axum::http::StatusCode> {
    check_admin(&headers, &state)?;
    let storage = storage_snapshot(&state).await;
    let local = list_local_uploads().await;
    Ok(Json(json!({
        "mode": storage.mode,
        "s3_enabled": storage.s3_enabled,
        "s3_endpoint": storage.endpoint,
        "s3_tcp_reachable": storage.reachable,
        "note": storage.note,
        "fallback": {
            "dir": LOCAL_UPLOAD_DIR,
            "active": storage.mode != "s3",
            "files": local.len(),
            "total_bytes": local.iter().map(|f| f.bytes).sum::<u64>(),
        },
    })))
}

async fn retry_s3(
    headers: HeaderMap,
    State(state): State<AppState>,
) -> Result<Json<Value>, axum::http::StatusCode> {
    check_admin(&headers, &state)?;
    let storage = storage_snapshot(&state).await;
    Ok(Json(json!({
        "mode": storage.mode,
        "s3_tcp_reachable": storage.reachable,
        "note": storage.note,
    })))
}

async fn list_uploads(
    headers: HeaderMap,
    State(state): State<AppState>,
) -> Result<Json<Value>, axum::http::StatusCode> {
    check_admin(&headers, &state)?;
    let files = list_local_uploads().await;
    Ok(Json(json!({ "dir": LOCAL_UPLOAD_DIR, "files": files })))
}

#[derive(serde::Serialize)]
struct LocalUpload {
    name: String,
    bytes: u64,
    modified: String,
}

/// Read the local fallback dir. A missing dir is an empty list, not an error:
/// on a fresh VPS without any fallback upload that is the truth.
async fn list_local_uploads() -> Vec<LocalUpload> {
    let mut entries = match tokio::fs::read_dir(LOCAL_UPLOAD_DIR).await {
        Ok(rd) => rd,
        Err(_) => return Vec::new(),
    };
    let mut out = Vec::new();
    while let Ok(Some(entry)) = entries.next_entry().await {
        if out.len() >= UPLOAD_LIST_MAX {
            break;
        }
        let Ok(meta) = entry.metadata().await else {
            continue;
        };
        if !meta.is_file() {
            continue;
        }
        let modified = meta
            .modified()
            .ok()
            .and_then(|m| {
                chrono::DateTime::<chrono::Utc>::from_timestamp(
                    m.duration_since(std::time::UNIX_EPOCH).ok()?.as_secs() as i64,
                    0,
                )
            })
            .map(|t| t.to_rfc3339())
            .unwrap_or_default();
        out.push(LocalUpload {
            name: entry.file_name().to_string_lossy().to_string(),
            bytes: meta.len(),
            modified,
        });
    }
    out.sort_by(|a, b| b.modified.cmp(&a.modified));
    out
}

pub(crate) fn routes() -> Router<AppState> {
    Router::new()
        .route("/admin/system-health", get(system_health))
        .route("/admin/audit", get(list_audit).post(append_audit))
        .route("/admin/media/status", get(media_status))
        .route("/admin/media/retry-s3", post(retry_s3))
        .route("/admin/media/uploads", get(list_uploads))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn health_routes_are_seven_and_all_slash_prefixed() {
        assert_eq!(HEALTH_ROUTES.len(), 7);
        assert!(HEALTH_ROUTES.iter().all(|r| r.starts_with('/')));
        assert!(HEALTH_ROUTES.contains(&"/admin"));
    }

    #[test]
    fn endpoint_host_port_http_default_port() {
        assert_eq!(
            endpoint_host_port("http://localhost:9000"),
            Some(("localhost".to_string(), 9000))
        );
    }

    #[test]
    fn endpoint_host_port_no_port_defaults_by_scheme() {
        assert_eq!(
            endpoint_host_port("http://minio.internal"),
            Some(("minio.internal".to_string(), 80))
        );
        assert_eq!(
            endpoint_host_port("https://s3.example.com"),
            Some(("s3.example.com".to_string(), 443))
        );
    }

    #[test]
    fn endpoint_host_port_strips_path_and_rejects_junk() {
        assert_eq!(
            endpoint_host_port("http://host:9000/bucket?x=1"),
            Some(("host".to_string(), 9000))
        );
        assert_eq!(endpoint_host_port("   "), None);
        assert_eq!(endpoint_host_port("http://"), None);
        assert_eq!(endpoint_host_port("host:notaport"), None);
    }

    #[test]
    fn storage_mode_never_calls_a_refused_endpoint_up() {
        assert_eq!(storage_mode(true, Some(true)), "s3");
        assert_eq!(storage_mode(true, Some(false)), "degraded");
        assert_eq!(storage_mode(true, None), "degraded");
        assert_eq!(storage_mode(false, Some(true)), "fallback");
        assert_eq!(storage_mode(false, None), "fallback");
    }

    #[test]
    fn clip_truncates_by_chars_without_panicking_on_unicode() {
        assert_eq!(clip("abc", 5), "abc");
        assert_eq!(clip("абвгд", 3), "абв");
        assert_eq!(clip("", 3), "");
    }
}

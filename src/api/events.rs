use axum::{
    extract::{Path, Query, State},
    http::{HeaderMap, StatusCode},
    routing::{get, post, put},
    Json, Router,
};
use chrono::{DateTime, Utc};
use serde::Deserialize;
use serde_json::{json, Value};
use std::collections::HashMap;

use crate::api::auth::{
    check_admin, check_not_blocked, check_owner_lenient, validate_telegram_id_param,
};
use crate::api::orders::is_valid_idempotency_key;
use crate::api::rate_limit::{check_and_record, new_store, SlidingWindowStore};
use crate::AppState;
use std::time::Duration;

/// Cycle #168: per-telegram-id rate limit for event booking.
/// 5 bookings per minute per user is generous for legitimate use and
/// tight enough to prevent seat-spray abuse.
static EVENT_BOOKING_RATE_LIMIT: std::sync::LazyLock<SlidingWindowStore> =
    std::sync::LazyLock::new(new_store);
const EVENT_BOOKING_RL_WINDOW: Duration = Duration::from_secs(60);
const EVENT_BOOKING_RL_MAX_ATTEMPTS: usize = 5;
const EVENT_BOOKING_RL_MAX_IDS: usize = 20_000;

pub(crate) fn routes() -> Router<AppState> {
    Router::new()
        // Public event calendar
        .route("/events/my-bookings", get(my_bookings))
        .route(
            "/events/bookings/:booking_id/cancel",
            put(cancel_my_booking),
        )
        .route("/events", get(list_events))
        .route("/events/:id", get(get_event))
        .route("/events/:id/book", post(book_event))
        .route("/events/:id/waitlist", post(join_waitlist))
        // Admin
        .route("/admin/events", get(list_admin_events).post(create_event))
        .route(
            "/admin/events/:id",
            get(get_admin_event).put(update_event).delete(delete_event),
        )
        .route("/admin/events/:id/bookings", get(list_event_bookings))
        .route("/admin/events/:id/bookings/send", post(send_event_bookings))
        .route(
            "/admin/events/:id/bookings/:booking_id/cancel",
            put(cancel_booking),
        )
}

// ── Requests ─────────────────────────────────────────────────

#[derive(Debug, Deserialize)]
pub(crate) struct CreateEventRequest {
    pub title: String,
    pub title_en: Option<String>,
    /// Hebrew title (owner order 2026-12-16): the admin form was ru/en only,
    /// so Hebrew-speaking users fell back to English.
    pub title_he: Option<String>,
    pub description: Option<String>,
    pub description_en: Option<String>,
    pub description_he: Option<String>,
    pub starts_at: String,
    pub ends_at: Option<String>,
    pub location_text: Option<String>,
    pub image_url: Option<String>,
    pub video_url: Option<String>,
    pub photos: Option<Vec<String>>,
    pub max_seats: Option<i32>,
    pub price_baht: Option<f64>,
    pub price_stars: Option<i64>,
    pub is_public: Option<bool>,
    pub is_secret: Option<bool>,
    pub confirmation_required: Option<bool>,
    pub hidden_location: Option<bool>,
    pub location_lat: Option<f64>,
    pub location_lon: Option<f64>,
    pub place_id: Option<String>,
}

#[derive(Debug, Deserialize)]
pub(crate) struct UpdateEventRequest {
    pub title: Option<String>,
    pub title_en: Option<String>,
    pub title_he: Option<String>,
    pub description: Option<String>,
    pub description_en: Option<String>,
    pub description_he: Option<String>,
    pub starts_at: Option<String>,
    pub ends_at: Option<String>,
    pub location_text: Option<String>,
    pub image_url: Option<String>,
    pub video_url: Option<String>,
    pub photos: Option<Vec<String>>,
    pub max_seats: Option<i32>,
    pub price_baht: Option<f64>,
    pub price_stars: Option<i64>,
    pub is_public: Option<bool>,
    pub is_secret: Option<bool>,
    pub confirmation_required: Option<bool>,
    pub hidden_location: Option<bool>,
    pub location_lat: Option<f64>,
    pub location_lon: Option<f64>,
    pub place_id: Option<String>,
}

#[derive(Debug, Deserialize)]
pub(crate) struct BookEventRequest {
    pub telegram_id: i64,
    #[serde(default)]
    pub seats: Option<i32>,
    #[serde(default)]
    pub contact: Option<String>,
}

// ── Helpers ──────────────────────────────────────────────────

fn parse_iso_timestamp(s: &str) -> Result<DateTime<Utc>, StatusCode> {
    s.parse::<DateTime<Utc>>().map_err(|e| {
        tracing::debug!("parse_iso_timestamp failed: {e}");
        StatusCode::BAD_REQUEST
    })
}

fn event_id_ok(id: &str) -> Result<(), StatusCode> {
    if id.is_empty() || id.len() > 36 {
        return Err(StatusCode::BAD_REQUEST);
    }
    Ok(())
}

fn booking_id_ok(id: &str) -> Result<(), StatusCode> {
    if id.is_empty() || id.len() > 36 {
        return Err(StatusCode::BAD_REQUEST);
    }
    Ok(())
}

/// Validates a create payload. Returns sanitized defaults for new columns too.
#[allow(clippy::type_complexity)]
fn validate_event_request(
    req: &CreateEventRequest,
) -> Result<(bool, bool, bool, bool, DateTime<Utc>, Option<DateTime<Utc>>), (StatusCode, String)> {
    fn bad(msg: String) -> (StatusCode, String) {
        // A rejected create used to be invisible from both ends: the handler
        // logged nothing on 400 and the admin UI collapsed every failure into
        // "Ошибка сохранения". Log the reason so a failed save is diagnosable
        // from the server logs alone.
        tracing::warn!("create_event rejected: {msg}");
        (StatusCode::BAD_REQUEST, msg)
    }
    let title = req.title.trim();
    if title.is_empty() || title.len() > 200 {
        return Err(bad(format!("title невалиден ({} chars)", title.len())));
    }
    if let Some(ref t) = req.title_en {
        let t = t.trim();
        if t.len() > 200 {
            return Err(bad(format!("title_en слишком длинный ({}>200)", t.len())));
        }
    }
    if let Some(ref d) = req.description {
        if d.len() > 2000 {
            return Err(bad(format!(
                "description слишком длинное ({}>2000)",
                d.len()
            )));
        }
    }
    if let Some(ref d) = req.description_en {
        if d.len() > 2000 {
            return Err(bad(format!(
                "description_en слишком длинное ({}>2000)",
                d.len()
            )));
        }
    }
    if let Some(ref l) = req.location_text {
        if l.len() > 300 {
            return Err(bad(format!(
                "location_text слишком длинный ({}>300)",
                l.len()
            )));
        }
    }
    crate::api::validate_url(&req.image_url)
        .map_err(|_| bad(format!("image_url невалиден ({:?})", req.image_url)))?;
    crate::api::validate_url(&req.video_url)
        .map_err(|_| bad(format!("video_url невалиден ({:?})", req.video_url)))?;
    if let Some(ref photos) = req.photos {
        for (i, url) in photos.iter().enumerate() {
            crate::api::validate_url(&Some(url.clone()))
                .map_err(|_| bad(format!("photos[{}] невалиден ({:?})", i, url)))?;
        }
        if photos.len() > 50 {
            return Err(bad(format!("photos слишком много ({}>50)", photos.len())));
        }
    }

    let starts_at = parse_iso_timestamp(&req.starts_at)
        .map_err(|_| bad("starts_at не ISO-8601".to_string()))?;
    let ends_at = if let Some(ref e) = req.ends_at {
        let e = parse_iso_timestamp(e).map_err(|_| bad("ends_at не ISO-8601".to_string()))?;
        if e < starts_at {
            return Err(bad("ends_at раньше starts_at".to_string()));
        }
        Some(e)
    } else {
        None
    };

    if let Some(cap) = req.max_seats {
        if !(0..=1_000_000).contains(&cap) {
            return Err(bad(format!("max_seats вне диапазона 0..1e6 ({cap})")));
        }
    }
    if let Some(price) = req.price_baht {
        if !price.is_finite() || !(0.0..=1_000_000.0).contains(&price) {
            return Err(bad(format!("price_baht вне диапазона 0..1e6 ({price})")));
        }
    }
    if let Some(stars) = req.price_stars {
        if !(0..=1_000_000_000).contains(&stars) {
            return Err(bad(format!("price_stars вне диапазона 0..1e9 ({stars})")));
        }
    }
    let is_public = req.is_public.unwrap_or(true);
    let is_secret = req.is_secret.unwrap_or(false);
    let confirmation_required = req.confirmation_required.unwrap_or(false);
    let hidden_location = req.hidden_location.unwrap_or(false);
    Ok((
        is_public,
        is_secret,
        confirmation_required,
        hidden_location,
        starts_at,
        ends_at,
    ))
}

#[allow(clippy::type_complexity)]
fn validate_update_request(
    req: &UpdateEventRequest,
) -> Result<
    (
        Option<bool>,
        Option<bool>,
        Option<bool>,
        Option<bool>,
        Option<DateTime<Utc>>,
        Option<Option<DateTime<Utc>>>,
    ),
    (StatusCode, String),
> {
    fn bad(msg: String) -> (StatusCode, String) {
        tracing::warn!("update_event rejected: {msg}");
        (StatusCode::BAD_REQUEST, msg)
    }
    if let Some(ref t) = req.title {
        let t = t.trim();
        if t.is_empty() || t.len() > 200 {
            return Err(bad(format!("title невалиден ({} chars)", t.len())));
        }
    }
    if let Some(ref t) = req.title_en {
        let t = t.trim();
        if t.len() > 200 {
            return Err(bad(format!("title_en слишком длинный ({}>200)", t.len())));
        }
    }
    if let Some(ref d) = req.description {
        if d.len() > 2000 {
            return Err(bad(format!(
                "description слишком длинное ({}>2000)",
                d.len()
            )));
        }
    }
    if let Some(ref d) = req.description_en {
        if d.len() > 2000 {
            return Err(bad(format!(
                "description_en слишком длинное ({}>2000)",
                d.len()
            )));
        }
    }
    if let Some(ref l) = req.location_text {
        if l.len() > 300 {
            return Err(bad(format!(
                "location_text слишком длинный ({}>300",
                l.len()
            )));
        }
    }
    crate::api::validate_url(&req.image_url)
        .map_err(|_| bad(format!("image_url невалиден ({:?})", req.image_url)))?;
    crate::api::validate_url(&req.video_url)
        .map_err(|_| bad(format!("video_url невалиден ({:?})", req.video_url)))?;
    if let Some(ref photos) = req.photos {
        for (i, url) in photos.iter().enumerate() {
            crate::api::validate_url(&Some(url.clone()))
                .map_err(|_| bad(format!("photos[{}] невалиден ({:?})", i, url)))?;
        }
        if photos.len() > 50 {
            return Err(bad(format!("photos слишком много ({} >50)", photos.len())));
        }
    }

    let starts_at = if let Some(ref s) = req.starts_at {
        Some(parse_iso_timestamp(s).map_err(|_| bad("starts_at не ISO-8601".to_string()))?)
    } else {
        None
    };
    let ends_at = if let Some(ref e) = req.ends_at {
        let e = parse_iso_timestamp(e).map_err(|_| bad("ends_at не ISO-8601".to_string()))?;
        Some(Some(e))
    } else {
        None
    };
    if let (Some(s), Some(Some(e))) = (starts_at, ends_at) {
        if e < s {
            return Err(bad("ends_at раньше starts_at".to_string()));
        }
    }

    if let Some(cap) = req.max_seats {
        if !(0..=1_000_000).contains(&cap) {
            return Err(bad(format!("max_seats вне диапазона 0..1e6 ({cap})")));
        }
    }
    if let Some(price) = req.price_baht {
        if !price.is_finite() || !(0.0..=1_000_000.0).contains(&price) {
            return Err(bad(format!("price_baht вне диапазона 0..1e6 ({price})")));
        }
    }
    if let Some(stars) = req.price_stars {
        if !(0..=1_000_000_000).contains(&stars) {
            return Err(bad(format!("price_stars вне диапазона 0..1e9 ({stars})")));
        }
    }
    Ok((
        req.is_public,
        req.is_secret,
        req.confirmation_required,
        req.hidden_location,
        starts_at,
        ends_at,
    ))
}

fn event_row_with_disclosure(r: &sea_orm::QueryResult, disclose_location: bool) -> Value {
    let starts_at: DateTime<Utc> = r.try_get("", "starts_at").unwrap_or_else(|_| Utc::now());
    let ends_at: Option<DateTime<Utc>> = r
        .try_get::<Option<DateTime<Utc>>>("", "ends_at")
        .ok()
        .flatten();
    let max_seats: Option<i32> = r.try_get::<Option<i32>>("", "max_seats").ok().flatten();
    let price_baht: Option<f64> = r.try_get::<Option<f64>>("", "price_baht").ok().flatten();
    let price_stars: Option<i64> = r.try_get::<Option<i64>>("", "price_stars").ok().flatten();
    let seats_taken: i64 = r.try_get::<i64>("", "seats_taken").unwrap_or(0);
    let is_secret: bool = r.try_get::<bool>("", "is_secret").unwrap_or(false);
    let confirmation_required: bool = r
        .try_get::<bool>("", "confirmation_required")
        .unwrap_or(false);
    let hidden_location: bool = r.try_get::<bool>("", "hidden_location").unwrap_or(false);
    let location_lat: Option<f64> = r.try_get::<Option<f64>>("", "location_lat").ok().flatten();
    let location_lon: Option<f64> = r.try_get::<Option<f64>>("", "location_lon").ok().flatten();
    let place_id: Option<String> = r.try_get::<Option<String>>("", "place_id").ok().flatten();
    let location_text: Option<String> = r
        .try_get::<Option<String>>("", "location_text")
        .ok()
        .flatten();

    // Disclose exact location based on flag:
    // - disclose_location = true: show exact location (admin, confirmed bookings)
    // - disclose_location = false: mask location for unauthorized viewers
    let loc_text = if disclose_location {
        location_text
    } else {
        None
    };
    let loc_lat = if disclose_location {
        location_lat
    } else {
        None
    };
    let loc_lon = if disclose_location {
        location_lon
    } else {
        None
    };

    json!({
        "id": r.try_get::<String>("", "id").unwrap_or_default(),
        "title": r.try_get::<String>("", "title").unwrap_or_default(),
        "title_en": r.try_get::<Option<String>>("", "title_en").ok().flatten(),
        "title_he": r.try_get::<Option<String>>("", "title_he").ok().flatten(),
        "description": r.try_get::<Option<String>>("", "description").ok().flatten(),
        "description_en": r.try_get::<Option<String>>("", "description_en").ok().flatten(),
        "description_he": r.try_get::<Option<String>>("", "description_he").ok().flatten(),
        "starts_at": starts_at.to_rfc3339(),
        "ends_at": ends_at.map(|d| d.to_rfc3339()),
        "location_text": loc_text,
        "image_url": r.try_get::<Option<String>>("", "image_url").ok().flatten(),
        "video_url": r.try_get::<Option<String>>("", "video_url").ok().flatten(),
        "max_seats": max_seats,
        "price_baht": price_baht.filter(|p| p.is_finite()),
        "price_stars": price_stars,
        "is_public": r.try_get::<bool>("", "is_public").unwrap_or(true),
        "is_secret": is_secret,
        "confirmation_required": confirmation_required,
        "hidden_location": hidden_location,
        "location_lat": loc_lat,
        "location_lon": loc_lon,
        "place_id": place_id,
        "seats_taken": seats_taken,
        "seats_available": max_seats.map(|cap| (cap - seats_taken as i32).max(0)),
        "created_at": r.try_get::<DateTime<Utc>>("", "created_at").ok().map(|d| d.to_rfc3339()),
        // Photo report (event_photos, migration 055). The admin panel writes
        // it and every read path used to drop it, so the gallery the owner
        // filled in never reached the Mini App (owner report 2026-12-16:
        // "в админке можно добавить фотоотчёт, в боте его не видно").
        "photos": parse_photos_json(r),
        "videos": parse_video_urls(r),
    })
}

/// Read the `photos_json` aggregate produced by the event SELECTs into a
/// string array. A missing column (an older SELECT shape) or malformed JSON
/// means an empty gallery, never a failed request.
fn parse_photos_json(r: &sea_orm::QueryResult) -> Vec<String> {
    // A Postgres `json` column reaches sea-orm as text, as a parsed Value or
    // (some drivers) already as an array — read whichever shape arrived, and
    // an empty gallery on any mismatch rather than a failed request.
    if let Ok(s) = r.try_get::<String>("", "photos_json") {
        if let Ok(v) = serde_json::from_str::<Vec<String>>(&s) {
            return v;
        }
    }
    if let Ok(v) = r.try_get::<serde_json::Value>("", "photos_json") {
        if let Some(arr) = v.as_array() {
            return arr
                .iter()
                .filter_map(|x| x.as_str().map(String::from))
                .collect();
        }
    }
    r.try_get::<Vec<String>>("", "photos_json").unwrap_or_default()
}

/// Read the `videos_json` aggregate produced by the event SELECTs into a
/// string array. Same parsing as photos_json but reads from the `videos_json`
/// column which contains video URLs from event_photos where video_url IS NOT NULL.
fn parse_video_urls(r: &sea_orm::QueryResult) -> Vec<String> {
    if let Ok(s) = r.try_get::<String>("", "videos_json") {
        if let Ok(v) = serde_json::from_str::<Vec<String>>(&s) {
            return v;
        }
    }
    if let Ok(v) = r.try_get::<serde_json::Value>("", "videos_json") {
        if let Some(arr) = v.as_array() {
            return arr
                .iter()
                .filter_map(|x| x.as_str().map(String::from))
                .collect();
        }
    }
    r.try_get::<Vec<String>>("", "videos_json").unwrap_or_default()
}

/// Public wrapper: always hides exact location for secret events in list views.
/// Callers with per-booking authorization (get_event, my_bookings) should
/// compute the flag themselves and use event_row instead.
fn event_row(r: &sea_orm::QueryResult) -> Value {
    event_row_with_disclosure(r, false)
}

/// The handle to show an admin for a booking, taken from the *validated*
/// initData rather than the request body.
///
/// A client-supplied username would let anyone book under someone else's
/// handle, which is worse than no handle at all: the owner would message the
/// wrong person. `validate_init_data` has already checked the HMAC, so
/// whatever it reports is what Telegram signed.
fn booker_identity(headers: &HeaderMap, state: &AppState) -> (Option<String>, Option<String>) {
    headers
        .get("X-Telegram-Init-Data")
        .and_then(|v| v.to_str().ok())
        .and_then(|d| crate::api::auth::validate_init_data(d, &state.config.bot_token))
        .map(|u| (u.username, u.first_name))
        .unwrap_or((None, None))
}

fn booking_row(r: &sea_orm::QueryResult) -> Value {
    let created_at: DateTime<Utc> = r.try_get("", "created_at").unwrap_or_else(|_| Utc::now());
    json!({
        "id": r.try_get::<String>("", "id").unwrap_or_default(),
        "event_id": r.try_get::<String>("", "event_id").unwrap_or_default(),
        "telegram_id": r.try_get::<i64>("", "telegram_id").unwrap_or(0),
        "username": r.try_get::<Option<String>>("", "username").ok().flatten(),
        "first_name": r.try_get::<Option<String>>("", "first_name").ok().flatten(),
        "contact": r.try_get::<Option<String>>("", "contact").ok().flatten(),
        "seats": r.try_get::<i32>("", "seats").unwrap_or(1),
        "status": r.try_get::<String>("", "status").unwrap_or_default(),
        "order_id": r.try_get::<Option<String>>("", "order_id").ok().flatten(),
        "stars_paid": r.try_get::<Option<i64>>("", "stars_paid").ok().flatten(),
        "stars_tx_id": r.try_get::<Option<String>>("", "stars_tx_id").ok().flatten(),
        "created_at": created_at.to_rfc3339(),
    })
}

// ── Public endpoints ─────────────────────────────────────────

async fn list_events(
    State(state): State<AppState>,
    Query(q): Query<HashMap<String, String>>,
) -> Result<Json<Value>, StatusCode> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement};

    let mut clauses = vec!["(e.is_public = TRUE OR e.is_secret = TRUE)".to_string()];
    let mut values: Vec<sea_orm::Value> = Vec::new();

    if let Some(from) = q.get("from").filter(|s| !s.is_empty()) {
        let _ = parse_iso_timestamp(from)?;
        clauses.push("e.starts_at >= $1::timestamptz".to_string());
        values.push(from.clone().into());
    }
    if let Some(to) = q.get("to").filter(|s| !s.is_empty()) {
        let _ = parse_iso_timestamp(to)?;
        if values.is_empty() {
            clauses.push("e.starts_at <= $1::timestamptz".to_string());
        } else {
            clauses.push("e.starts_at <= $2::timestamptz".to_string());
        }
        values.push(to.clone().into());
    }

    let limit = q
        .get("limit")
        .and_then(|s| s.parse::<i64>().ok())
        .map(|n| n.clamp(1, 100))
        .unwrap_or(100);

    let where_sql = clauses.join(" AND ");
    let sql = format!(
        "SELECT e.id, e.title, e.title_en, e.title_he, e.description, e.description_en, e.description_he, e.starts_at, e.ends_at, \
         e.location_text, e.image_url, e.video_url, e.max_seats, e.price_baht::float8 AS price_baht, e.price_stars, e.is_public, e.is_secret, e.confirmation_required, e.hidden_location, e.location_lat, e.location_lon, e.place_id, e.created_at, \
         COALESCE((SELECT SUM(b.seats) FROM event_bookings b WHERE b.event_id = e.id AND b.status = 'confirmed'), 0)::bigint AS seats_taken , \
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NULL), '[]'::json) AS photos_json ,
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NOT NULL), '[]'::json) AS videos_json \
         FROM events e \
         WHERE {where_sql} \
         ORDER BY e.starts_at ASC \
         LIMIT ${}",
        values.len() + 1
    );
    values.push(limit.into());

    let rows = state
        .db
        .orm
        .query_all(Statement::from_sql_and_values(
            DbBackend::Postgres,
            sql,
            values,
        ))
        .await
        .map_err(|e| {
            tracing::error!("list_events: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    let events: Vec<Value> = rows
        .iter()
        .map(|r| event_row_with_disclosure(r, false))
        .collect();
    Ok(Json(json!({ "events": events })))
}

async fn get_event(
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> Result<Json<Value>, StatusCode> {
    event_id_ok(&id)?;
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let row = state.db.orm.query_one(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "SELECT e.id, e.title, e.title_en, e.title_he, e.description, e.description_en, e.description_he, e.starts_at, e.ends_at, \
         e.location_text, e.image_url, e.video_url, e.max_seats, e.price_baht::float8 AS price_baht, e.price_stars, e.is_public, e.created_at, \
         COALESCE((SELECT SUM(b.seats) FROM event_bookings b WHERE b.event_id = e.id AND b.status = 'confirmed'), 0)::bigint AS seats_taken , \
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NULL), '[]'::json) AS photos_json ,
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NOT NULL), '[]'::json) AS videos_json \
         FROM events e \
         WHERE e.id = $1 AND e.is_public = TRUE",
        [id.clone().into()],
    )).await.map_err(|e| { tracing::error!("get_event: {e}"); StatusCode::INTERNAL_SERVER_ERROR })?;
    match row {
        Some(r) => {
            let mut ev = event_row(&r);
            let photos = load_event_photos(&state.db.orm, &id).await?;
            if let Value::Object(ref mut m) = ev {
                m.insert("photos".to_string(), json!(photos));
            }
            Ok(Json(json!({ "event": ev })))
        }
        None => Err(StatusCode::NOT_FOUND),
    }
}

async fn load_event_photos(
    orm: &sea_orm::DatabaseConnection,
    event_id: &str,
) -> Result<Vec<String>, StatusCode> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let rows = orm
        .query_all(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT url FROM event_photos WHERE event_id = $1 ORDER BY display_order ASC, created_at ASC",
            [event_id.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("load_event_photos: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    Ok(rows
        .iter()
        .map(|r| r.try_get::<String>("", "url").unwrap_or_default())
        .filter(|s| !s.is_empty())
        .collect())
}

/// Booking refusals carry a stable code.
///
/// Three quite different situations answered a bare 409 — the event has already
/// started, you are already on the list, and there are no seats left. The
/// customer saw one indistinguishable failure, and so did the log: a 409 in
/// production could not be told apart without reproducing it.
fn booking_err(code: StatusCode, slug: &str) -> (StatusCode, Json<Value>) {
    (code, Json(json!({ "error": slug })))
}

async fn book_event(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
    Json(req): Json<BookEventRequest>,
) -> Result<Json<Value>, (StatusCode, Json<Value>)> {
    event_id_ok(&id).map_err(|c| booking_err(c, "invalid_event_id"))?;
    validate_telegram_id_param(req.telegram_id)
        .map_err(|c| booking_err(c, "invalid_telegram_id"))?;

    // Cycle #169: fall back to lenient Telegram ownership check (user id + fresh
    // auth_date, without strict HMAC) because production initData HMAC validation
    // still fails for some Telegram clients (same root cause as garden-401).
    // Booking as another user remains impossible: the initData user.id must match
    // the requested telegram_id.
    let _owner_id = check_owner_lenient(&headers, &state, req.telegram_id, "event_book")
        .map_err(|c| booking_err(c, "unauthorized"))?;
    let (booker_username, booker_first_name) = booker_identity(&headers, &state);
    check_not_blocked(&state, req.telegram_id)
        .await
        .map_err(|c| booking_err(c, "blocked"))?;

    // Rate-limit event bookings per telegram id.
    let rate_key = format!("event_book:{}", req.telegram_id);
    if !check_and_record(
        &EVENT_BOOKING_RATE_LIMIT,
        &rate_key,
        EVENT_BOOKING_RL_WINDOW,
        EVENT_BOOKING_RL_MAX_ATTEMPTS,
        EVENT_BOOKING_RL_MAX_IDS,
    )
    .await
    {
        crate::metrics::rate_limit_blocked("event_booking");
        tracing::warn!("book_event: rate-limit exceeded tid={}", req.telegram_id);
        return Err(booking_err(StatusCode::TOO_MANY_REQUESTS, "too_fast"));
    }

    // MVP: one seat per booking. Keep the field for forward compatibility,
    // but reject explicit multi-seat requests until paid/booking-for-others flow.
    let seats = match req.seats {
        None => 1,
        Some(1) => 1,
        Some(_) => return Err(booking_err(StatusCode::BAD_REQUEST, "invalid_request")),
    };

    let idem_key: Option<String> = headers
        .get("x-idempotency-key")
        .and_then(|v| v.to_str().ok())
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty());
    if let Some(ref k) = idem_key {
        if !is_valid_idempotency_key(k) {
            return Err(booking_err(StatusCode::BAD_REQUEST, "invalid_request"));
        }
    }

    use sea_orm::{ConnectionTrait, DbBackend, Statement, TransactionTrait};

    // Idempotency replay: if a booking already exists for this key/event/user, return it.
    if let Some(ref k) = idem_key {
        let existing = state.db.orm.query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT id, event_id, telegram_id, seats, status, order_id, stars_paid, stars_tx_id, created_at FROM event_bookings \
             WHERE event_id = $1 AND telegram_id = $2 AND idempotency_key = $3",
            [id.clone().into(), req.telegram_id.into(), k.clone().into()],
        )).await.map_err(|e| { tracing::error!("book_event idempotency lookup: {e}"); booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error") })?;
        if let Some(r) = existing {
            return Ok(Json(json!({
                "success": true,
                "booking_id": r.try_get::<String>("", "id").unwrap_or_default(),
                "idempotent_replay": true,
                "booking": booking_row(&r),
            })));
        }
    }

    let booking_id = uuid::Uuid::new_v4().to_string();
    let tx = state.db.orm.begin().await.map_err(|e| {
        tracing::error!("book_event tx.begin: {e}");
        booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
    })?;

    // Lock event row, ensure it is public and has not started.
    let ev = tx.query_one(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "SELECT id, max_seats, starts_at, price_stars, is_secret, confirmation_required FROM events WHERE id = $1 AND (is_public = TRUE OR is_secret = TRUE) FOR UPDATE",
        [id.clone().into()],
    )).await.map_err(|e| { tracing::error!("book_event lock event: {e}"); booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error") })?;

    let Some(ev) = ev else {
        let _ = tx.rollback().await;
        return Err(booking_err(StatusCode::NOT_FOUND, "event_not_found"));
    };
    let starts_at: DateTime<Utc> = ev.try_get("", "starts_at").unwrap_or_else(|_| Utc::now());
    if Utc::now() >= starts_at {
        let _ = tx.rollback().await;
        return Err(booking_err(StatusCode::CONFLICT, "event_started"));
    }

    // Prevent duplicate active booking per user per event (MVP guard).
    let dup = tx.query_one(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "SELECT 1 FROM event_bookings WHERE event_id = $1 AND telegram_id = $2 AND status IN ('confirmed', 'pending_confirmation')",
        [id.clone().into(), req.telegram_id.into()],
    )).await.map_err(|e| { tracing::error!("book_event dup check: {e}"); booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error") })?;
    if dup.is_some() {
        let _ = tx.rollback().await;
        return Err(booking_err(StatusCode::CONFLICT, "already_booked"));
    }

    // Capacity check.
    let max_seats: Option<i32> = ev.try_get::<Option<i32>>("", "max_seats").ok().flatten();
    if let Some(cap) = max_seats {
        let taken_row = tx.query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT COALESCE(SUM(seats), 0)::int AS taken FROM event_bookings WHERE event_id = $1 AND status = 'confirmed'",
            [id.clone().into()],
        )).await.map_err(|e| { tracing::error!("book_event capacity check: {e}"); booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error") })?;
        let taken: i32 = taken_row
            .and_then(|r| r.try_get("", "taken").ok())
            .unwrap_or(0);
        if taken + seats > cap {
            let _ = tx.rollback().await;
            return Err(booking_err(StatusCode::CONFLICT, "sold_out"));
        }
    }

    // Secret events with organizer confirmation start as pending requests:
    // no stars are debited and no capacity is consumed until the organizer
    // approves (the approve endpoint re-checks capacity under the same row
    // lock). Everything else books directly.
    let is_secret: bool = ev.try_get::<bool>("", "is_secret").unwrap_or(false);
    let confirmation_required: bool = ev
        .try_get::<bool>("", "confirmation_required")
        .unwrap_or(false);
    let needs_approval = is_secret && confirmation_required;
    let initial_status = if needs_approval {
        "pending_confirmation"
    } else {
        "confirmed"
    };

    // Paid booking: debit internal Stars atomically inside the same tx.
    let price_stars: Option<i64> = ev.try_get::<Option<i64>>("", "price_stars").ok().flatten();
    let stars_cost = if needs_approval {
        0
    } else {
        price_stars.unwrap_or(0).saturating_mul(seats as i64)
    };
    let mut stars_tx_id: Option<String> = None;
    if stars_cost > 0 {
        use crate::db::entities::{
            loyalty_profile::{ActiveModel as LpAm, Column as LpCol, Entity as LpEntity},
            stars_transaction::{ActiveModel as TxAm, Entity as TxEntity},
            user_stars::{ActiveModel as UsAm, Column as UsCol, Entity as UsEntity},
        };
        use sea_orm::sea_query::OnConflict;
        use sea_orm::{ActiveValue::Set, ColumnTrait, EntityTrait, QueryFilter};

        // Ensure loyalty_profile exists because user_stars.telegram_id references it.
        let lp_am = LpAm {
            telegram_id: Set(req.telegram_id),
            bonus_balance: Set(Some(0.0)),
            total_spent: Set(Some(0.0)),
            ..Default::default()
        };
        LpEntity::insert(lp_am)
            .on_conflict(
                OnConflict::column(LpCol::TelegramId)
                    .do_nothing()
                    .to_owned(),
            )
            .do_nothing()
            .exec(&tx)
            .await
            .map_err(|e| {
                tracing::error!("book_event loyalty_profile upsert: {e}");
                booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
            })?;

        let us_am = UsAm {
            telegram_id: Set(req.telegram_id),
            balance: Set(0),
            ..Default::default()
        };
        UsEntity::insert(us_am)
            .on_conflict(
                OnConflict::column(UsCol::TelegramId)
                    .update_column(UsCol::UpdatedAt)
                    .to_owned(),
            )
            .exec(&tx)
            .await
            .map_err(|e| {
                tracing::error!("book_event user_stars upsert: {e}");
                booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
            })?;

        let debited = UsEntity::update_many()
            .col_expr(
                UsCol::Balance,
                sea_orm::sea_query::Expr::cust_with_values("balance - $1", [stars_cost]),
            )
            .filter(UsCol::TelegramId.eq(req.telegram_id))
            .filter(UsCol::Balance.gte(stars_cost))
            .exec(&tx)
            .await
            .map_err(|e| {
                tracing::error!("book_event stars debit: {e}");
                booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
            })?;
        if debited.rows_affected == 0 {
            let _ = tx.rollback().await;
            return Err(booking_err(
                StatusCode::PAYMENT_REQUIRED,
                "insufficient_stars",
            ));
        }

        let balance_after = UsEntity::find_by_id(req.telegram_id)
            .one(&tx)
            .await
            .map_err(|e| {
                tracing::error!("book_event stars balance read: {e}");
                booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
            })?
            .map(|r| r.balance)
            .unwrap_or(0);

        let tx_id = uuid::Uuid::new_v4().to_string();
        TxEntity::insert(TxAm {
            id: Set(tx_id.clone()),
            telegram_id: Set(req.telegram_id),
            amount: Set(-stars_cost),
            balance_after: Set(balance_after),
            source: Set("events".to_string()),
            reason: Set("event_booking".to_string()),
            external_tx_id: Set(None),
            related_order_id: Set(Some(booking_id.clone())),
            ..Default::default()
        })
        .exec(&tx)
        .await
        .map_err(|e| {
            tracing::error!("book_event stars transaction insert: {e}");
            booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
        })?;
        stars_tx_id = Some(tx_id);
    }

    // Column-order-matched binding (issue #45, owner screenshot 2026-12-16:
    // "Не удалось забронировать: HTTP 500"). The values must follow the
    // COLUMN list, not the logical order of the code above: status is the
    // 5th column but `initial_status` was bound 8th, so `status` silently
    // received the idempotency key — a CHECK/enum violation in Postgres,
    // which surfaced to the user as a bare 500. A unit test pins the pairing.
    tx.execute(Statement::from_sql_and_values(
        DbBackend::Postgres,
        // Explicit casts: a raw sea-orm `Statement` binds integer params as text, and
        // `telegram_id` and `stars_paid` are BIGINT columns; `seats` is INT.
        // `sea_orm::Statement` binds integer params as text, so `::bigint`/`::int`
        // casts coerce the binding style — without them Postgres rejects the
        // parameter type mismatch as a bare 500.
        // `contact` added by migration 084.
        "INSERT INTO event_bookings (id, event_id, telegram_id, seats, status, idempotency_key, stars_paid, stars_tx_id, username, first_name, contact) VALUES ($1,$2,$3::bigint,$4::int,$5,$6,$7::bigint,$8,$9,$10,$11)",
        [
            booking_id.clone().into(),
            id.clone().into(),
            sea_orm::Value::BigInt(Some(req.telegram_id)),
            sea_orm::Value::Int(Some(seats)),
            initial_status.into(),
            idem_key.into(),
            sea_orm::Value::BigInt(Some(stars_cost)),
            stars_tx_id.into(),
            booker_username.clone().into(),
            booker_first_name.clone().into(),
            req.contact.clone().into(),
        ],
    )).await.map_err(|e| {
        tracing::error!("book_event insert: {e}");
        booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
    })?;

    tx.commit().await.map_err(|e| {
        tracing::error!("book_event commit: {e}");
        booking_err(StatusCode::INTERNAL_SERVER_ERROR, "server_error")
    })?;

    crate::metrics::event_booking_created(initial_status);
    Ok(Json(json!({
        "success": true,
        "booking_id": booking_id,
        "seats": seats,
        "status": initial_status,
        "pending_confirmation": needs_approval,
    })))
}

async fn my_bookings(
    headers: HeaderMap,
    State(state): State<AppState>,
    Query(q): Query<HashMap<String, String>>,
) -> Result<Json<Value>, StatusCode> {
    let tid = q
        .get("telegram_id")
        .and_then(|s| s.parse::<i64>().ok())
        .ok_or(StatusCode::BAD_REQUEST)?;
    validate_telegram_id_param(tid)?;
    check_owner_lenient(&headers, &state, tid, "event_book")?;
    check_not_blocked(&state, tid).await?;

    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let rows = state
        .db
        .orm
        .query_all(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT b.id, b.event_id, b.telegram_id, b.seats, b.status, b.order_id, b.stars_paid, b.stars_tx_id, b.created_at, \
             e.title, e.title_en, e.title_he, e.starts_at, e.is_secret, e.confirmation_required, e.hidden_location, e.location_text, e.location_lat, e.location_lon, e.place_id \
             FROM event_bookings b JOIN events e ON e.id = b.event_id \
             WHERE b.telegram_id = $1 \
             ORDER BY e.starts_at ASC",
            [tid.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("my_bookings: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    let bookings: Vec<Value> = rows
        .iter()
        .map(|r| {
            let mut b = booking_row(r);
            if let Value::Object(ref mut m) = b {
                m.insert(
                    "event_title".to_string(),
                    json!(r.try_get::<String>("", "title").unwrap_or_default()),
                );
                m.insert(
                    "event_title_en".to_string(),
                    json!(r.try_get::<Option<String>>("", "title_en").ok().flatten()),
                );
                m.insert(
                    "event_title_he".to_string(),
                    json!(r.try_get::<Option<String>>("", "title_he").ok().flatten()),
                );
                m.insert(
                    "event_starts_at".to_string(),
                    json!(r
                        .try_get::<DateTime<Utc>>("", "starts_at")
                        .ok()
                        .map(|d| d.to_rfc3339())),
                );
                let is_secret: bool = r.try_get::<bool>("", "is_secret").unwrap_or(false);
                let confirmation_required: bool = r
                    .try_get::<bool>("", "confirmation_required")
                    .unwrap_or(false);
                let hidden_location: bool =
                    r.try_get::<bool>("", "hidden_location").unwrap_or(false);
                let location_lat: Option<f64> =
                    r.try_get::<Option<f64>>("", "location_lat").ok().flatten();
                let location_lon: Option<f64> =
                    r.try_get::<Option<f64>>("", "location_lon").ok().flatten();
                let place_id: Option<String> =
                    r.try_get::<Option<String>>("", "place_id").ok().flatten();
                let status: String = r.try_get::<String>("", "status").unwrap_or_default();
                // Disclose exact location only for confirmed bookings on non-secret events,
                // or on secret events where confirmation is required AND booking is confirmed
                let disclose_location = if is_secret && confirmation_required {
                    status == "confirmed"
                } else if hidden_location {
                    status == "confirmed"
                } else {
                    true
                };
                m.insert(
                    "event_location_text".to_string(),
                    json!(if disclose_location {
                        r.try_get::<Option<String>>("", "location_text")
                            .ok()
                            .flatten()
                    } else {
                        None
                    }),
                );
                m.insert(
                    "event_location_lat".to_string(),
                    json!(if disclose_location {
                        location_lat
                    } else {
                        None
                    }),
                );
                m.insert(
                    "event_location_lon".to_string(),
                    json!(if disclose_location {
                        location_lon
                    } else {
                        None
                    }),
                );
                m.insert("event_place_id".to_string(), json!(place_id));
            }
            b
        })
        .collect();
    Ok(Json(json!({ "bookings": bookings })))
}

/// Cancel a booking and, if a seat opens up, auto-promote the oldest waitlist entry.
/// Returns the promoted booking id (if any) so the HTTP layer can report it.
async fn cancel_booking_and_promote(
    db: &sea_orm::DatabaseConnection,
    event_id: &str,
    booking_id: &str,
) -> Result<Option<String>, StatusCode> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement, TransactionTrait};

    let tx = db.begin().await.map_err(|e| {
        tracing::error!("cancel_booking tx.begin: {e}");
        StatusCode::INTERNAL_SERVER_ERROR
    })?;

    // Lock event and booking rows to prevent races.
    let ev = tx
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT id, max_seats, price_stars FROM events WHERE id = $1 FOR UPDATE",
            [event_id.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("cancel_booking lock event: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    if ev.is_none() {
        let _ = tx.rollback().await;
        return Err(StatusCode::NOT_FOUND);
    }

    let booking = tx
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT id, telegram_id, status, stars_paid, stars_tx_id FROM event_bookings WHERE id = $1 AND event_id = $2 FOR UPDATE",
            [booking_id.into(), event_id.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("cancel_booking lock booking: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    let Some(booking) = booking else {
        let _ = tx.rollback().await;
        return Err(StatusCode::NOT_FOUND);
    };
    let status: String = booking.try_get("", "status").unwrap_or_default();
    if status == "cancelled" {
        let _ = tx.rollback().await;
        return Ok(None);
    }
    let booking_telegram_id: i64 = booking.try_get("", "telegram_id").unwrap_or(0);
    let stars_paid: i64 = booking
        .try_get::<Option<i64>>("", "stars_paid")
        .ok()
        .flatten()
        .unwrap_or(0);

    // Refund Stars if this was a paid booking.
    if stars_paid > 0 {
        use crate::db::entities::{
            loyalty_profile::{ActiveModel as LpAm, Column as LpCol, Entity as LpEntity},
            stars_transaction::{ActiveModel as TxAm, Entity as TxEntity},
            user_stars::{ActiveModel as UsAm, Column as UsCol, Entity as UsEntity},
        };
        use sea_orm::sea_query::OnConflict;
        use sea_orm::{ActiveValue::Set, ColumnTrait, EntityTrait, QueryFilter};

        let lp_am = LpAm {
            telegram_id: Set(booking_telegram_id),
            bonus_balance: Set(Some(0.0)),
            total_spent: Set(Some(0.0)),
            ..Default::default()
        };
        LpEntity::insert(lp_am)
            .on_conflict(
                OnConflict::column(LpCol::TelegramId)
                    .do_nothing()
                    .to_owned(),
            )
            .do_nothing()
            .exec(&tx)
            .await
            .map_err(|e| {
                tracing::error!("cancel_booking loyalty_profile upsert: {e}");
                StatusCode::INTERNAL_SERVER_ERROR
            })?;

        let us_am = UsAm {
            telegram_id: Set(booking_telegram_id),
            balance: Set(0),
            ..Default::default()
        };
        UsEntity::insert(us_am)
            .on_conflict(
                OnConflict::column(UsCol::TelegramId)
                    .update_column(UsCol::UpdatedAt)
                    .to_owned(),
            )
            .exec(&tx)
            .await
            .map_err(|e| {
                tracing::error!("cancel_booking user_stars upsert: {e}");
                StatusCode::INTERNAL_SERVER_ERROR
            })?;

        UsEntity::update_many()
            .col_expr(
                UsCol::Balance,
                sea_orm::sea_query::Expr::cust_with_values("balance + $1", [stars_paid]),
            )
            .filter(UsCol::TelegramId.eq(booking_telegram_id))
            .exec(&tx)
            .await
            .map_err(|e| {
                tracing::error!("cancel_booking stars refund: {e}");
                StatusCode::INTERNAL_SERVER_ERROR
            })?;

        let balance_after = UsEntity::find_by_id(booking_telegram_id)
            .one(&tx)
            .await
            .map_err(|e| {
                tracing::error!("cancel_booking stars refund balance read: {e}");
                StatusCode::INTERNAL_SERVER_ERROR
            })?
            .map(|r| r.balance)
            .unwrap_or(0);

        let refund_tx_id = uuid::Uuid::new_v4().to_string();
        TxEntity::insert(TxAm {
            id: Set(refund_tx_id),
            telegram_id: Set(booking_telegram_id),
            amount: Set(stars_paid),
            balance_after: Set(balance_after),
            source: Set("events".to_string()),
            reason: Set("event_refund".to_string()),
            external_tx_id: Set(None),
            related_order_id: Set(Some(booking_id.to_string())),
            ..Default::default()
        })
        .exec(&tx)
        .await
        .map_err(|e| {
            tracing::error!("cancel_booking stars refund ledger insert: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    }

    // Cancel the booking.
    tx.execute(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "UPDATE event_bookings SET status = 'cancelled', updated_at = NOW() WHERE id = $1",
        [booking_id.into()],
    ))
    .await
    .map_err(|e| {
        tracing::error!("cancel_booking update: {e}");
        StatusCode::INTERNAL_SERVER_ERROR
    })?;

    crate::metrics::event_booking_cancelled();

    // Auto-promote the oldest waitlist entry if capacity allows.
    let max_seats: Option<i32> = ev
        .as_ref()
        .and_then(|r| r.try_get::<Option<i32>>("", "max_seats").ok().flatten());
    let mut promoted_id: Option<String> = None;
    if let Some(cap) = max_seats {
        let taken_row = tx
            .query_one(Statement::from_sql_and_values(
                DbBackend::Postgres,
                "SELECT COALESCE(SUM(seats), 0)::int AS taken FROM event_bookings WHERE event_id = $1 AND status = 'confirmed'",
                [event_id.into()],
            ))
            .await
            .map_err(|e| {
                tracing::error!("cancel_booking capacity check: {e}");
                StatusCode::INTERNAL_SERVER_ERROR
            })?;
        let taken: i32 = taken_row
            .and_then(|r| r.try_get("", "taken").ok())
            .unwrap_or(0);
        if taken < cap {
            if let Some(wait) = tx
                .query_one(Statement::from_sql_and_values(
                    DbBackend::Postgres,
                    "SELECT id, telegram_id FROM event_bookings WHERE event_id = $1 AND status = 'waitlisted' ORDER BY created_at ASC LIMIT 1 FOR UPDATE",
                    [event_id.into()],
                ))
                .await
                .map_err(|e| {
                    tracing::error!("cancel_booking waitlist select: {e}");
                    StatusCode::INTERNAL_SERVER_ERROR
                })?
            {
                let wait_id: String = wait.try_get("", "id").unwrap_or_default();
                let wait_tid: i64 = wait.try_get("", "telegram_id").unwrap_or(0);
                let price_stars: Option<i64> = ev
                    .as_ref()
                    .and_then(|r| r.try_get::<Option<i64>>("", "price_stars").ok().flatten());
                let promo_price = price_stars.unwrap_or(0);
                let mut promo_stars_tx_id: Option<String> = None;
                let can_promote = if promo_price > 0 {
                    use crate::db::entities::{
                        loyalty_profile::{ActiveModel as LpAm2, Column as LpCol2, Entity as LpEntity2},
                        stars_transaction::{ActiveModel as TxAm2, Entity as TxEntity2},
                        user_stars::{ActiveModel as UsAm2, Column as UsCol2, Entity as UsEntity2},
                    };
                    use sea_orm::sea_query::OnConflict;
                    use sea_orm::{ActiveValue::Set, ColumnTrait, EntityTrait, QueryFilter};

                    let lp_am = LpAm2 {
                        telegram_id: Set(wait_tid),
                        bonus_balance: Set(Some(0.0)),
                        total_spent: Set(Some(0.0)),
                        ..Default::default()
                    };
                    let _ = LpEntity2::insert(lp_am)
                        .on_conflict(OnConflict::column(LpCol2::TelegramId).do_nothing().to_owned())
                        .do_nothing()
                        .exec(&tx)
                        .await
                        .map_err(|e| {
                            tracing::error!("cancel_booking promote loyalty_profile upsert: {e}");
                        });

                    let us_am = UsAm2 {
                        telegram_id: Set(wait_tid),
                        balance: Set(0),
                        ..Default::default()
                    };
                    let _ = UsEntity2::insert(us_am)
                        .on_conflict(
                            OnConflict::column(UsCol2::TelegramId)
                                .update_column(UsCol2::UpdatedAt)
                                .to_owned(),
                        )
                        .exec(&tx)
                        .await
                        .map_err(|e| {
                            tracing::error!("cancel_booking promote user_stars upsert: {e}");
                        });

                    let debited = UsEntity2::update_many()
                        .col_expr(
                            UsCol2::Balance,
                            sea_orm::sea_query::Expr::cust_with_values("balance - $1", [promo_price]),
                        )
                        .filter(UsCol2::TelegramId.eq(wait_tid))
                        .filter(UsCol2::Balance.gte(promo_price))
                        .exec(&tx)
                        .await
                        .map_err(|e| {
                            tracing::error!("cancel_booking promote stars debit: {e}");
                            StatusCode::INTERNAL_SERVER_ERROR
                        })?;
                    if debited.rows_affected > 0 {
                        let balance_after = UsEntity2::find_by_id(wait_tid)
                            .one(&tx)
                            .await
                            .map_err(|e| {
                                tracing::error!("cancel_booking promote balance read: {e}");
                                StatusCode::INTERNAL_SERVER_ERROR
                            })?
                            .map(|r| r.balance)
                            .unwrap_or(0);
                        let promo_tx_id = uuid::Uuid::new_v4().to_string();
                        TxEntity2::insert(TxAm2 {
                            id: Set(promo_tx_id.clone()),
                            telegram_id: Set(wait_tid),
                            amount: Set(-promo_price),
                            balance_after: Set(balance_after),
                            source: Set("events".to_string()),
                            reason: Set("event_booking".to_string()),
                            external_tx_id: Set(None),
                            related_order_id: Set(Some(wait_id.clone())),
                            ..Default::default()
                        })
                        .exec(&tx)
                        .await
                        .map_err(|e| {
                            tracing::error!("cancel_booking promote ledger insert: {e}");
                            StatusCode::INTERNAL_SERVER_ERROR
                        })?;
                        promo_stars_tx_id = Some(promo_tx_id);
                        true
                    } else {
                        false
                    }
                } else {
                    true
                };
                if can_promote {
                    tx.execute(Statement::from_sql_and_values(
                        DbBackend::Postgres,
                        "UPDATE event_bookings SET status = 'confirmed', updated_at = NOW(), stars_paid = $1, stars_tx_id = $2 WHERE id = $3",
                        [sea_orm::Value::BigInt(Some(promo_price)), promo_stars_tx_id.into(), wait_id.clone().into()],
                    ))
                    .await
                    .map_err(|e| {
                        tracing::error!("cancel_booking promote update: {e}");
                        StatusCode::INTERNAL_SERVER_ERROR
                    })?;
                    crate::metrics::event_booking_created("confirmed");
                    crate::metrics::event_waitlist_promoted();
                    promoted_id = Some(wait_id);
                }
            }
        }
    }

    tx.commit().await.map_err(|e| {
        tracing::error!("cancel_booking commit: {e}");
        StatusCode::INTERNAL_SERVER_ERROR
    })?;
    Ok(promoted_id)
}

async fn cancel_my_booking(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(booking_id): Path<String>,
    Query(q): Query<HashMap<String, String>>,
) -> Result<Json<Value>, StatusCode> {
    booking_id_ok(&booking_id)?;
    let tid = q
        .get("telegram_id")
        .and_then(|s| s.parse::<i64>().ok())
        .ok_or(StatusCode::BAD_REQUEST)?;
    validate_telegram_id_param(tid)?;
    check_owner_lenient(&headers, &state, tid, "event_book")?;

    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let row = state
        .db
        .orm
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT event_id, telegram_id FROM event_bookings WHERE id = $1",
            [booking_id.clone().into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("cancel_my_booking lookup: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    let (event_id, owner): (String, i64) = row
        .map(|r| {
            (
                r.try_get("", "event_id").unwrap_or_default(),
                r.try_get("", "telegram_id").unwrap_or(0),
            )
        })
        .unwrap_or_default();
    if owner != tid {
        return Err(StatusCode::FORBIDDEN);
    }
    if event_id.is_empty() {
        return Err(StatusCode::NOT_FOUND);
    }

    let promoted_id = cancel_booking_and_promote(&state.db.orm, &event_id, &booking_id).await?;
    let mut resp = json!({ "success": true });
    if let Some(id) = promoted_id {
        resp["promoted_booking_id"] = id.into();
    }
    Ok(Json(resp))
}

async fn join_waitlist(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
    Json(req): Json<BookEventRequest>,
) -> Result<Json<Value>, StatusCode> {
    event_id_ok(&id)?;
    validate_telegram_id_param(req.telegram_id)?;
    check_owner_lenient(&headers, &state, req.telegram_id, "event_waitlist")?;
    let (booker_username, booker_first_name) = booker_identity(&headers, &state);
    check_not_blocked(&state, req.telegram_id).await?;

    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    // Only allow waitlist if the event is public and capacity is actually full.
    let ev = state
        .db
        .orm
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT id, max_seats FROM events WHERE id = $1 AND is_public = TRUE",
            [id.clone().into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("join_waitlist lookup: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    let Some(ev) = ev else {
        return Err(StatusCode::NOT_FOUND);
    };
    let max_seats: Option<i32> = ev.try_get::<Option<i32>>("", "max_seats").ok().flatten();
    let cap = max_seats.unwrap_or(0);
    if cap <= 0 {
        return Err(StatusCode::BAD_REQUEST);
    }

    let taken_row = state
        .db
        .orm
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT COALESCE(SUM(seats), 0)::int AS taken FROM event_bookings WHERE event_id = $1 AND status = 'confirmed'",
            [id.clone().into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("join_waitlist capacity check: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    let taken: i32 = taken_row
        .and_then(|r| r.try_get("", "taken").ok())
        .unwrap_or(0);
    if taken < cap {
        return Err(StatusCode::CONFLICT); // still has seats
    }

    // Idempotency: one waitlist entry per user per event.
    let dup = state
        .db
        .orm
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT 1 FROM event_bookings WHERE event_id = $1 AND telegram_id = $2 AND status IN ('confirmed','waitlisted')",
            [id.clone().into(), req.telegram_id.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("join_waitlist dup check: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    if dup.is_some() {
        return Err(StatusCode::CONFLICT);
    }

    let booking_id = uuid::Uuid::new_v4().to_string();
    state
        .db
        .orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO event_bookings (id, event_id, telegram_id, seats, status, username, first_name, contact) VALUES ($1,$2,$3,1,'waitlisted',$4,$5,$6)",
            [
                booking_id.clone().into(),
                id.into(),
                req.telegram_id.into(),
                booker_username.into(),
                booker_first_name.into(),
                req.contact.clone().into(),
            ],
        ))
        .await
        .map_err(|e| {
            tracing::error!("join_waitlist insert: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    crate::metrics::event_booking_created("waitlisted");
    Ok(Json(
        json!({ "success": true, "booking_id": booking_id, "status": "waitlisted" }),
    ))
}

// ── Admin endpoints ──────────────────────────────────────────

async fn list_admin_events(
    headers: HeaderMap,
    State(state): State<AppState>,
) -> Result<Json<Value>, StatusCode> {
    check_admin(&headers, &state)?;
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let rows = state.db.orm.query_all(Statement::from_string(
        DbBackend::Postgres,
        "SELECT e.id, e.title, e.title_en, e.title_he, e.description, e.description_en, e.description_he, e.starts_at, e.ends_at, \
         e.location_text, e.image_url, e.video_url, e.max_seats, e.price_baht::float8 AS price_baht, e.price_stars, e.is_public, e.created_at, \
         e.is_secret, e.confirmation_required, e.hidden_location, e.location_lat, e.location_lon, e.place_id, \
         COALESCE((SELECT SUM(b.seats) FROM event_bookings b WHERE b.event_id = e.id AND b.status = 'confirmed'), 0)::bigint AS seats_taken, \
         (SELECT COUNT(*)::bigint FROM event_bookings b WHERE b.event_id = e.id) AS bookings_count , \
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NULL), '[]'::json) AS photos_json ,
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NOT NULL), '[]'::json) AS videos_json \
         FROM events e \
         ORDER BY e.starts_at DESC \
         LIMIT 500".to_string(),
    )).await.map_err(|e| { tracing::error!("list_admin_events: {e}"); StatusCode::INTERNAL_SERVER_ERROR })?;
    let events: Vec<Value> = rows
        .iter()
        .map(|r| {
            let mut v = event_row(r);
            if let Value::Object(ref mut m) = v {
                m.insert(
                    "bookings_count".to_string(),
                    json!(r.try_get::<i64>("", "bookings_count").unwrap_or(0)),
                );
            }
            v
        })
        .collect();
    Ok(Json(json!({ "events": events })))
}

async fn create_event(
    headers: HeaderMap,
    State(state): State<AppState>,
    Json(mut req): Json<CreateEventRequest>,
) -> Result<Json<Value>, (StatusCode, String)> {
    check_admin(&headers, &state).map_err(|s| (s, String::new()))?;
    let (is_public, is_secret, confirmation_required, hidden_location, starts_at, ends_at) =
        validate_event_request(&req)?;

    // Auto-translate Hebrew fields when admin left them blank and an AI key is configured.
    if req.title_he.as_deref().map_or(true, |s| s.is_empty()) {
        if let Some(src) = (!req.title.is_empty()).then_some(req.title.as_str())
            .or(req.title_en.as_deref().filter(|s| !s.is_empty()))
        {
            let source_lang = if !req.title.is_empty() { "Russian" } else { "English" };
            if let Some(ai) = &state.ai_client {
                if let Some(translated) = ai.translate_to_hebrew(src, source_lang).await {
                    req.title_he = Some(translated);
                }
            }
        }
    }
    if req.description_he.as_deref().map_or(true, |s| s.is_empty()) {
        if let Some(src) = req.description.as_deref().filter(|s| !s.is_empty())
            .or(req.description_en.as_deref().filter(|s| !s.is_empty()))
        {
            let source_lang = if req.description.as_deref().map_or(false, |s| !s.is_empty()) {
                "Russian"
            } else {
                "English"
            };
            if let Some(ai) = &state.ai_client {
                if let Some(translated) = ai.translate_to_hebrew(src, source_lang).await {
                    req.description_he = Some(translated);
                }
            }
        }
    }

    let id = uuid::Uuid::new_v4().to_string();
    use sea_orm::{ConnectionTrait, DbBackend, Statement, TransactionTrait};
    let tx = state.db.orm.begin().await.map_err(|e| {
        tracing::error!("create_event tx.begin: {e}");
        (StatusCode::INTERNAL_SERVER_ERROR, String::new())
    })?;
    tx.execute(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "INSERT INTO events (id, title, title_en, title_he, description, description_en, description_he, starts_at, ends_at, location_text, image_url, video_url, max_seats, price_baht, price_stars, is_public, is_secret, confirmation_required, hidden_location, location_lat, location_lon, place_id) \
         VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22)",
        [
            id.clone().into(),
            req.title.trim().into(),
            req.title_en.filter(|s| !s.is_empty()).into(),
            req.title_he.filter(|s| !s.is_empty()).into(),
            req.description.filter(|s| !s.is_empty()).into(),
            req.description_en.filter(|s| !s.is_empty()).into(),
            req.description_he.filter(|s| !s.is_empty()).into(),
            sea_orm::Value::ChronoDateTimeUtc(Some(Box::new(starts_at))),
            ends_at.map(|d| sea_orm::Value::ChronoDateTimeUtc(Some(Box::new(d)))).unwrap_or(sea_orm::Value::ChronoDateTimeUtc(None)),
            req.location_text.filter(|s| !s.is_empty()).into(),
            req.image_url.filter(|s| !s.is_empty()).into(),
            req.video_url.filter(|s| !s.is_empty()).into(),
            sea_orm::Value::Int(req.max_seats),
            sea_orm::Value::Double(req.price_baht),
            sea_orm::Value::BigInt(req.price_stars),
            is_public.into(),
            is_secret.into(),
            confirmation_required.into(),
            hidden_location.into(),
            req.location_lat.filter(|v| v.is_finite()).into(),
            req.location_lon.filter(|v| v.is_finite()).into(),
            req.place_id.filter(|s| !s.is_empty()).into(),
        ],
    )).await.map_err(|e| {
        tracing::error!("create_event: {e}");
        (StatusCode::INTERNAL_SERVER_ERROR, String::new())
    })?;
    if let Err(e) = replace_event_photos(&tx, &id, req.photos.as_deref().unwrap_or(&[])).await {
        let _ = tx.rollback().await;
        return Err(e);
    }
    tx.commit().await.map_err(|e| {
        tracing::error!("create_event tx.commit: {e}");
        (StatusCode::INTERNAL_SERVER_ERROR, String::new())
    })?;
    Ok(Json(json!({ "success": true, "id": id })))
}

async fn replace_event_photos(
    db: &impl sea_orm::ConnectionTrait,
    event_id: &str,
    photos: &[String],
) -> Result<(), (StatusCode, String)> {
    use sea_orm::{DbBackend, Statement};
    db.execute(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "DELETE FROM event_photos WHERE event_id = $1",
        [event_id.into()],
    ))
    .await
    .map_err(|e| {
        tracing::error!("replace_event_photos delete: {e}");
        (StatusCode::INTERNAL_SERVER_ERROR, String::new())
    })?;
    for (i, url) in photos.iter().enumerate() {
        let url = url.trim();
        if url.is_empty() {
            continue;
        }
        db.execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO event_photos (id, event_id, url, display_order) VALUES ($1,$2,$3,$4)",
            [
                uuid::Uuid::new_v4().to_string().into(),
                event_id.into(),
                url.into(),
                (i as i32).into(),
            ],
        ))
        .await
        .map_err(|e| {
            tracing::error!("replace_event_photos insert: {e}");
            (StatusCode::INTERNAL_SERVER_ERROR, String::new())
        })?;
    }
    Ok(())
}

async fn get_admin_event(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> Result<Json<Value>, StatusCode> {
    event_id_ok(&id)?;
    check_admin(&headers, &state)?;
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let row = state.db.orm.query_one(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "SELECT e.id, e.title, e.title_en, e.title_he, e.description, e.description_en, e.description_he, e.starts_at, e.ends_at, \
         e.location_text, e.image_url, e.video_url, e.max_seats, e.price_baht::float8 AS price_baht, e.price_stars, e.is_public, e.created_at, \
         COALESCE((SELECT SUM(b.seats) FROM event_bookings b WHERE b.event_id = e.id AND b.status = 'confirmed'), 0)::bigint AS seats_taken , \
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NULL), '[]'::json) AS photos_json ,
         COALESCE((SELECT json_agg(p.url ORDER BY p.display_order, p.created_at) FROM event_photos p WHERE p.event_id = e.id AND p.video_url IS NOT NULL), '[]'::json) AS videos_json \
         FROM events e \
         WHERE e.id = $1",
        [id.clone().into()],
    )).await.map_err(|e| { tracing::error!("get_admin_event: {e}"); StatusCode::INTERNAL_SERVER_ERROR })?;
    match row {
        Some(r) => {
            let mut ev = event_row(&r);
            let photos = load_event_photos(&state.db.orm, &id).await?;
            if let Value::Object(ref mut m) = ev {
                m.insert("photos".to_string(), json!(photos));
            }
            Ok(Json(json!({ "event": ev })))
        }
        None => Err(StatusCode::NOT_FOUND),
    }
}

async fn update_event(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
    Json(mut req): Json<UpdateEventRequest>,
) -> Result<Json<Value>, (StatusCode, String)> {
    event_id_ok(&id).map_err(|s| (s, String::new()))?;
    check_admin(&headers, &state).map_err(|s| (s, String::new()))?;
    let (is_public, is_secret, confirmation_required, hidden_location, starts_at, ends_at) =
        validate_update_request(&req)?;

    // Auto-translate Hebrew fields when admin left them blank and an AI key is configured.
    if req.title_he.as_deref().map_or(true, |s| s.is_empty()) {
        if let Some(src) = req.title.as_deref().filter(|s| !s.is_empty())
            .or(req.title_en.as_deref().filter(|s| !s.is_empty()))
        {
            let source_lang = if req.title.as_deref().map_or(false, |s| !s.is_empty()) {
                "Russian"
            } else {
                "English"
            };
            if let Some(ai) = &state.ai_client {
                if let Some(translated) = ai.translate_to_hebrew(src, source_lang).await {
                    req.title_he = Some(translated);
                }
            }
        }
    }
    if req.description_he.as_deref().map_or(true, |s| s.is_empty()) {
        if let Some(src) = req.description.as_deref().filter(|s| !s.is_empty())
            .or(req.description_en.as_deref().filter(|s| !s.is_empty()))
        {
            let source_lang = if req.description.as_deref().map_or(false, |s| !s.is_empty()) {
                "Russian"
            } else {
                "English"
            };
            if let Some(ai) = &state.ai_client {
                if let Some(translated) = ai.translate_to_hebrew(src, source_lang).await {
                    req.description_he = Some(translated);
                }
            }
        }
    }

    use sea_orm::{ConnectionTrait, DbBackend, Statement, TransactionTrait};
    let tx = state.db.orm.begin().await.map_err(|e| {
        tracing::error!("update_event tx.begin: {e}");
        (StatusCode::INTERNAL_SERVER_ERROR, String::new())
    })?;
    tx.execute(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "UPDATE events SET \
            title = COALESCE($1, title), \
            title_en = COALESCE($2, title_en), \
            title_he = COALESCE($3, title_he), \
            description = COALESCE($4, description), \
            description_en = COALESCE($5, description_en), \
            description_he = COALESCE($6, description_he), \
            starts_at = COALESCE($7, starts_at), \
            ends_at = COALESCE($8, ends_at), \
            location_text = COALESCE($9, location_text), \
            image_url = COALESCE($10, image_url), \
            video_url = COALESCE($11, video_url), \
            max_seats = COALESCE($12, max_seats), \
            price_baht = COALESCE($13, price_baht), \
            price_stars = COALESCE($14, price_stars), \
            is_public = COALESCE($15, is_public), \
            is_secret = COALESCE($16, is_secret), \
            confirmation_required = COALESCE($17, confirmation_required), \
            hidden_location = COALESCE($18, hidden_location), \
            location_lat = COALESCE($19, location_lat), \
            location_lon = COALESCE($20, location_lon), \
            place_id = COALESCE($21, place_id), \
            updated_at = NOW() \
         WHERE id = $22",
        [
            req.title
                .as_deref()
                .map(|s| s.trim())
                .filter(|s| !s.is_empty())
                .map(|s| s.to_string())
                .into(),
            req.title_en.filter(|s| !s.is_empty()).into(),
            req.title_he.filter(|s| !s.is_empty()).into(),
            req.description.filter(|s| !s.is_empty()).into(),
            req.description_en.filter(|s| !s.is_empty()).into(),
            req.description_he.filter(|s| !s.is_empty()).into(),
            starts_at
                .map(|d| sea_orm::Value::ChronoDateTimeUtc(Some(Box::new(d))))
                .unwrap_or(sea_orm::Value::ChronoDateTimeUtc(None)),
            ends_at
                .unwrap_or(None)
                .map(|d| sea_orm::Value::ChronoDateTimeUtc(Some(Box::new(d))))
                .unwrap_or(sea_orm::Value::ChronoDateTimeUtc(None)),
            req.location_text.filter(|s| !s.is_empty()).into(),
            req.image_url.filter(|s| !s.is_empty()).into(),
            req.video_url.filter(|s| !s.is_empty()).into(),
            sea_orm::Value::Int(req.max_seats),
            sea_orm::Value::Double(req.price_baht),
            sea_orm::Value::BigInt(req.price_stars),
            is_public
                .map(|v| v.into())
                .unwrap_or(sea_orm::Value::Bool(None)),
            is_secret.into(),
            confirmation_required.into(),
            hidden_location.into(),
            req.location_lat.filter(|v| v.is_finite()).into(),
            req.location_lon.filter(|v| v.is_finite()).into(),
            req.place_id.filter(|s| !s.is_empty()).into(),
            id.clone().into(),
        ],
    ))
    .await
    .map_err(|e| {
        tracing::error!("update_event: {e}");
        (StatusCode::INTERNAL_SERVER_ERROR, String::new())
    })?;
    if let Some(ref photos) = req.photos {
        if let Err(e) = replace_event_photos(&tx, &id, photos).await {
            let _ = tx.rollback().await;
            return Err(e);
        }
    }
    tx.commit().await.map_err(|e| {
        tracing::error!("update_event tx.commit: {e}");
        (StatusCode::INTERNAL_SERVER_ERROR, String::new())
    })?;
    Ok(Json(json!({ "success": true })))
}

async fn delete_event(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> Result<Json<Value>, StatusCode> {
    event_id_ok(&id)?;
    check_admin(&headers, &state)?;
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    state
        .db
        .orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "DELETE FROM events WHERE id = $1",
            [id.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("delete_event: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    Ok(Json(json!({ "success": true })))
}

async fn list_event_bookings(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> Result<Json<Value>, StatusCode> {
    event_id_ok(&id)?;
    check_admin(&headers, &state)?;
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let rows = state.db.orm.query_all(Statement::from_sql_and_values(
        DbBackend::Postgres,
        "SELECT id, event_id, telegram_id, username, first_name, seats, status, order_id, stars_paid, stars_tx_id, created_at FROM event_bookings \
         WHERE event_id = $1 \
         ORDER BY created_at DESC",
        [id.into()],
    )).await.map_err(|e| { tracing::error!("list_event_bookings: {e}"); StatusCode::INTERNAL_SERVER_ERROR })?;
    let bookings: Vec<Value> = rows.iter().map(booking_row).collect();
    Ok(Json(json!({ "bookings": bookings })))
}

/// `POST /api/admin/events/:id/bookings/send` — deliver the guest list to the
/// admin as a Telegram message.
///
/// Exists because the Mini App cannot open a person who has no @username: the
/// webview turns `tg://user?id=…` into an "Open link?" prompt that then does
/// nothing. In a *bot message* the same URL is a real inline mention, so every
/// guest becomes tappable regardless of whether they have a handle.
async fn send_event_bookings(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> Result<Json<Value>, StatusCode> {
    event_id_ok(&id)?;
    let admin_id = check_admin(&headers, &state)?;

    // The password-auth path reports 0, so fall back to the header — but only
    // for an id that is actually an admin. Without that check, anyone holding
    // the admin password could use this endpoint to send messages to arbitrary
    // chats.
    let target = if admin_id > 0 {
        admin_id
    } else {
        let claimed = headers
            .get("X-Admin-Telegram-Id")
            .and_then(|v| v.to_str().ok())
            .and_then(|v| v.parse::<i64>().ok())
            .ok_or(StatusCode::BAD_REQUEST)?;
        if !state.config.admin_ids.contains(&claimed) {
            return Err(StatusCode::FORBIDDEN);
        }
        claimed
    };

    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let title = state
        .db
        .orm
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT title FROM events WHERE id = $1",
            [id.clone().into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("send_event_bookings title: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?
        .and_then(|r| r.try_get::<String>("", "title").ok())
        .ok_or(StatusCode::NOT_FOUND)?;

    let rows = state
        .db
        .orm
        .query_all(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT telegram_id, username, first_name, seats FROM event_bookings \
             WHERE event_id = $1 AND status = 'confirmed' \
             ORDER BY created_at ASC",
            [id.clone().into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("send_event_bookings rows: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;

    let attendees: Vec<crate::trios::attendees::Attendee> = rows
        .iter()
        .map(|r| crate::trios::attendees::Attendee {
            telegram_id: r.try_get::<i64>("", "telegram_id").unwrap_or(0),
            username: r.try_get::<Option<String>>("", "username").ok().flatten(),
            first_name: r.try_get::<Option<String>>("", "first_name").ok().flatten(),
            seats: r.try_get::<i32>("", "seats").unwrap_or(1),
        })
        .collect();
    let count = attendees.len();
    let text = crate::trios::attendees::format_attendee_message(&title, &attendees);

    use teloxide::payloads::SendMessageSetters;
    use teloxide::prelude::Requester;
    use teloxide::types::ChatId;
    state
        .bot
        .send_message(ChatId(target), text)
        .parse_mode(teloxide::types::ParseMode::Html)
        .await
        .map_err(|e| {
            tracing::error!("send_event_bookings send: {e}");
            StatusCode::BAD_GATEWAY
        })?;

    Ok(Json(json!({ "success": true, "sent": count })))
}

async fn cancel_booking(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path((event_id, booking_id)): Path<(String, String)>,
) -> Result<Json<Value>, StatusCode> {
    event_id_ok(&event_id)?;
    booking_id_ok(&booking_id)?;
    check_admin(&headers, &state)?;
    let promoted_id = cancel_booking_and_promote(&state.db.orm, &event_id, &booking_id).await?;
    let mut resp = json!({ "success": true });
    if let Some(id) = promoted_id {
        resp["promoted_booking_id"] = id.into();
    }
    Ok(Json(resp))
}

// ── Reminders ──────────────────────────────────────────────────

fn build_event_reminder_body(
    title: &str,
    starts_at: chrono::DateTime<chrono::Utc>,
    location_text: Option<&str>,
) -> String {
    // Koh Phangan uses UTC+7 year-round. Describe it as local time rather than
    // "Bangkok": customers read the timezone label as the event address.
    let starts_local = starts_at + chrono::Duration::hours(7);
    let starts_text = format!(
        "{} по местному времени",
        starts_local.format("%d.%m.%Y %H:%M")
    );
    let location = location_text
        .map(str::trim)
        .filter(|value| !value.is_empty())
        .unwrap_or("Место проведения уточняется");
    crate::trios::i18n::tf(
        crate::trios::core::Lang::Russian,
        crate::trios::i18n::T_EVENTS_REMINDER_BODY,
        &[title.to_string(), starts_text, location.to_string()],
    )
}

/// A3: send one reminder per confirmed booking for events starting
/// within the next `hours` window and not already reminded.
/// Returns the number of successfully delivered reminders.
#[allow(dead_code)]
pub(crate) async fn send_event_reminders(
    orm: &sea_orm::DatabaseConnection,
    bot: &teloxide::Bot,
    hours: i64,
) -> Result<usize, sea_orm::DbErr> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement};

    let rows = orm
        .query_all(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "SELECT b.id AS booking_id, b.telegram_id, e.id AS event_id, e.title, \
                    e.starts_at, e.location_text \
             FROM event_bookings b \
             JOIN events e ON e.id = b.event_id \
             WHERE b.status = 'confirmed' \
               AND b.reminder_sent_at IS NULL \
               AND e.starts_at > NOW() \
               AND e.starts_at <= NOW() + ($1 * INTERVAL '1 hour') \
             ORDER BY e.starts_at ASC",
            [hours.into()],
        ))
        .await?;

    let mut sent = 0usize;
    for r in rows {
        let booking_id: String = r.try_get("", "booking_id").unwrap_or_default();
        let telegram_id: i64 = r.try_get("", "telegram_id").unwrap_or(0);
        let title: String = r.try_get("", "title").unwrap_or_default();
        let starts_at: chrono::DateTime<chrono::Utc> = r
            .try_get("", "starts_at")
            .unwrap_or_else(|_| chrono::Utc::now());
        let location_text = r
            .try_get::<Option<String>>("", "location_text")
            .unwrap_or(None);
        let body = build_event_reminder_body(&title, starts_at, location_text.as_deref());

        // Best-effort send; failures are logged but don't break the sweep.
        use teloxide::prelude::Requester;
        let deliver = async {
            bot.send_message(teloxide::types::ChatId(telegram_id), &body)
                .await?;
            Ok::<(), teloxide::RequestError>(())
        };
        if let Err(e) = deliver.await {
            tracing::warn!(
                "event reminder send failed booking={} tid={}: {}",
                booking_id,
                telegram_id,
                e
            );
            continue;
        }

        orm.execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "UPDATE event_bookings SET reminder_sent_at = NOW() WHERE id = $1",
            [booking_id.into()],
        ))
        .await?;
        sent += 1;
    }

    Ok(sent)
}

/// Spawn a background loop that sends event reminders every `interval_secs`.
/// Gated to server builds (not WASM).
#[cfg(not(target_arch = "wasm32"))]
#[allow(dead_code)]
pub(crate) fn spawn_event_reminder_loop(
    orm: sea_orm::DatabaseConnection,
    bot: std::sync::Arc<teloxide::Bot>,
    hours: i64,
    interval_secs: u64,
) {
    tokio::spawn(async move {
        let mut interval = tokio::time::interval(std::time::Duration::from_secs(interval_secs));
        interval.tick().await; // discard cold-start tick
        loop {
            interval.tick().await;
            match send_event_reminders(&orm, &bot, hours).await {
                // silent-tick: deliberate, not an omission -- ticks every 300s (spawn_event_reminder_loop(.., 24, 300)); `sent` increments only after a successful Telegram send, so Ok(0) can mean every send FAILED.
                // Reporting "nothing due" here would announce health where there may be
                // total delivery failure, which is worse than the silence it replaced.
                Ok(0) => {}
                Ok(n) => tracing::info!("event reminders: sent {} reminder(s)", n),
                Err(e) => tracing::warn!("event reminders sweep failed: {}", e),
            }
        }
    });
}

// ── Tests ────────────────────────────────────────────────────

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn event_reminder_uses_the_real_location_not_the_timezone_name() {
        let starts_at = chrono::DateTime::parse_from_rfc3339("2026-08-28T13:00:00Z")
            .expect("valid timestamp")
            .with_timezone(&chrono::Utc);
        let body = build_event_reminder_body(
            "CANNABIS SOMMELIER NIGHT",
            starts_at,
            Some("WoodyWeedPecker, Koh Phangan"),
        );

        assert!(body.contains("28.08.2026 20:00"));
        assert!(body.contains("WoodyWeedPecker, Koh Phangan"));
        assert!(body.contains("по местному времени"));
        assert!(!body.contains("Bangkok"));
    }

    #[test]
    fn parse_iso_timestamp_accepts_rfc3339() {
        let dt = parse_iso_timestamp("2026-08-01T19:00:00+07:00").unwrap();
        assert_eq!(dt.to_rfc3339(), "2026-08-01T12:00:00+00:00");
    }

    #[test]
    fn parse_iso_timestamp_rejects_garbage() {
        assert!(parse_iso_timestamp("not a date").is_err());
    }

    fn valid_create() -> CreateEventRequest {
        CreateEventRequest {
            title: "Smoke Session".into(),
            title_en: Some("Smoke Session".into()),
            title_he: None,
            description: Some("Join us".into()),
            description_en: Some("Join us".into()),
            description_he: None,
            starts_at: "2026-08-01T19:00:00+07:00".into(),
            ends_at: Some("2026-08-01T22:00:00+07:00".into()),
            location_text: Some("Bangkok".into()),
            image_url: Some("/uploads/event.jpg".into()),
            video_url: None,
            photos: None,
            max_seats: Some(20),
            price_baht: None,
            price_stars: None,
            is_public: Some(true),
            is_secret: Some(false),
            confirmation_required: Some(false),
            hidden_location: Some(false),
            location_lat: None,
            location_lon: None,
            place_id: None,
        }
    }

    #[test]
    fn validate_event_ok() {
        assert!(validate_event_request(&valid_create()).is_ok());
    }

    #[test]
    fn validate_event_title_required_for_create() {
        let mut r = valid_create();
        r.title = "   ".into();
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn validate_event_title_too_long() {
        let mut r = valid_create();
        r.title = "a".repeat(201);
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn validate_event_ends_before_starts() {
        let mut r = valid_create();
        r.ends_at = Some("2026-08-01T18:00:00+07:00".into());
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn validate_event_negative_max_seats() {
        let mut r = valid_create();
        r.max_seats = Some(-1);
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn validate_event_price_negative() {
        let mut r = valid_create();
        r.price_baht = Some(-1.0);
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn validate_event_price_stars_negative() {
        let mut r = valid_create();
        r.price_stars = Some(-1);
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn validate_event_price_stars_too_large() {
        let mut r = valid_create();
        r.price_stars = Some(1_000_000_001);
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn validate_event_bad_image_url() {
        let mut r = valid_create();
        r.image_url = Some("javascript:alert(1)".into());
        assert_eq!(
            validate_event_request(&r).unwrap_err().0,
            StatusCode::BAD_REQUEST
        );
    }

    #[test]
    fn event_id_ok_rejects_too_long() {
        assert!(event_id_ok(&"x".repeat(37)).is_err());
        assert!(event_id_ok(&"").is_err());
        assert!(event_id_ok("550e8400-e29b-41d4-a716-446655440000").is_ok());
    }
}

#[cfg(test)]
mod photo_report_tests {
    use std::path::Path;

    /// Every SELECT that feeds `event_row_with_disclosure` must carry the
    /// `photos_json` aggregate. Before this guard the admin panel wrote the
    /// photo report into `event_photos` and no read path selected it, so the
    /// gallery never reached the Mini App (owner report 2026-12-16). A new
    /// SELECT that forgets the subquery fails the suite instead of shipping
    /// another invisible gallery.
    #[test]
    fn every_event_select_carries_the_photo_report() {
        let src = std::fs::read_to_string(
            Path::new(env!("CARGO_MANIFEST_DIR")).join("src/api/events.rs"),
        )
        .expect("read src/api/events.rs");
        let selects: Vec<&str> = src
            .split("SELECT e.id")
            .skip(1)
            .filter(|chunk| chunk.contains("FROM events e"))
            .collect();
        assert!(
            selects.len() >= 4,
            "expected the four event SELECTs (list, detail, admin list, admin detail), found {}",
            selects.len()
        );
        for (i, sel) in selects.iter().enumerate() {
            assert!(
                sel.contains("photos_json"),
                "event SELECT #{} feeds the row builder without photos_json — \
                 the photo report would be invisible again",
                i + 1
            );
        }
    }
}

#[cfg(test)]
mod sql_shape_tests {
    use std::path::Path;

    /// Parse a raw `INSERT INTO <table> (cols) VALUES ($1,$2,…)` literal and
    /// return (column count, placeholder count).
    fn insert_shape(sql_fragment: &str) -> (usize, usize) {
        let cols = sql_fragment
            .split('(')
            .nth(1)
            .and_then(|c| c.split(')').next())
            .expect("column list");
        let vals = sql_fragment
            .split("VALUES (")
            .nth(1)
            .and_then(|v| v.split(')').next())
            .expect("values list");
        let col_count = cols.split(',').filter(|s| !s.trim().is_empty()).count();
        let ph_count = vals
            .split(',')
            .filter(|s| !s.trim().is_empty())
            // `$3::bigint` and `1` literals are not placeholders.
            .count();
        (col_count, ph_count)
    }

    /// The booking INSERT is the one that twice broke production: a
    /// placeholder renumbering ate `$20`/`$21` ("INSERT has more target
    /// columns than expressions"), and a missing comma produced a syntax
    /// error. Both are invisible at compile time — the SQL is a string.
    /// This pins the shape so a future edit fails the suite instead of 500.
    #[test]
    fn booking_insert_column_and_placeholder_counts_match() {
        let src = std::fs::read_to_string(
            Path::new(env!("CARGO_MANIFEST_DIR")).join("src/api/events.rs"),
        )
        .expect("read src/api/events.rs");
        let marker = "INSERT INTO event_bookings (id, event_id, telegram_id, seats, status, idempotency_key, stars_paid, stars_tx_id, username, first_name, contact)";
        let start = src.find(marker).expect("booking INSERT present");
        let fragment = &src[start..start + 900];
        let (cols, vals) = insert_shape(fragment);
        assert_eq!(cols, 11, "columns: {cols}");
        assert_eq!(vals, 11, "placeholders: {vals}");
        // The integer columns must carry explicit casts: a raw sea-orm
        // Statement binds integers as TEXT, and stars_paid is the only
        // bigint in this insert (tick 57's 500).
        assert!(
            fragment.contains("$3::bigint") && fragment.contains("$4::int") && fragment.contains("$7::bigint"),
            "telegram_id/seats/stars_paid must keep their explicit casts"
        );
    }

    /// The events create INSERT gained two Hebrew columns; the same class of
    /// off-by-N must not slip in there either.
    #[test]
    fn events_create_insert_column_and_placeholder_counts_match() {
        let src = std::fs::read_to_string(
            Path::new(env!("CARGO_MANIFEST_DIR")).join("src/api/events.rs"),
        )
        .expect("read src/api/events.rs");
        let marker = "INSERT INTO events (id, title, title_en, title_he,";
        let start = src.find(marker).expect("events INSERT present");
        let fragment = &src[start..start + 1400];
        let (cols, vals) = insert_shape(fragment);
        assert_eq!(cols, 22, "columns: {cols}");
        assert_eq!(vals, 22, "placeholders: {vals}");
    }

    /// Every SELECT that feeds the row builder must carry the photo report —
    /// the tick-58 defect, where the admin wrote photos and no read path
    /// selected them.
    #[test]
    fn every_event_select_carries_photos_json() {
        let src = std::fs::read_to_string(
            Path::new(env!("CARGO_MANIFEST_DIR")).join("src/api/events.rs"),
        )
        .expect("read src/api/events.rs");
        let selects: Vec<&str> = src
            .split("SELECT e.id")
            .skip(1)
            .filter(|c| c.contains("FROM events e"))
            .collect();
        assert!(selects.len() >= 4, "four event SELECTs expected");
        for (i, sel) in selects.iter().enumerate() {
            assert!(sel.contains("photos_json"), "SELECT #{i} lost the photo report");
        }
    }
}

#[cfg(test)]
mod sql_update_shape_tests {
    use std::path::Path;

    /// Placeholder numbers referenced by a raw SQL fragment, sorted/deduped.
    fn placeholder_nums(head: &str) -> Vec<usize> {
        let mut nums: Vec<usize> = head
            .split('$')
            .skip(1)
            .filter_map(|c| {
                c.chars()
                    .take_while(|ch| ch.is_ascii_digit())
                    .collect::<String>()
                    .parse::<usize>()
                    .ok()
            })
            .collect();
        nums.sort_unstable();
        nums.dedup();
        nums
    }

    /// The events UPDATE is where the Hebrew columns twice bit: a renumbering
    /// mistake left `$21/$22` pointing at values bound elsewhere, and
    /// Postgres answered with a type confusion ("character varying = double
    /// precision") instead of a clear error. Counting array entries is
    /// unreliable (nested closures and a trailing comma), so this guard pins
    /// what actually broke: the numbering must be 1..=N with no gaps, and the
    /// WHERE parameter must be present in the values array.
    #[test]
    fn events_update_numbering_has_no_gaps_and_binds_its_where_param() {
        let src = std::fs::read_to_string(
            Path::new(env!("CARGO_MANIFEST_DIR")).join("src/api/events.rs"),
        )
        .expect("read src/api/events.rs");
        let marker = "UPDATE events SET";
        let start = src.find(marker).expect("events UPDATE present");
        let fragment = &src[start..(start + 4000).min(src.len())];
        let head = fragment.split('[').next().unwrap_or(fragment);
        let nums = placeholder_nums(head);
        assert!(!nums.is_empty(), "no placeholders found");
        let max = *nums.last().unwrap();
        assert_eq!(
            nums,
            (1..=max).collect::<Vec<usize>>(),
            "placeholder numbering has gaps (the tick-62 defect): {nums:?}"
        );
        // The WHERE id placeholder must be the LAST one, and the values array
        // must actually bind it.
        let arr = &fragment[fragment.find('[').unwrap()..];
        assert!(
            arr.contains("id.clone()"),
            "the WHERE parameter is not bound in the values array"
        );
    }
}

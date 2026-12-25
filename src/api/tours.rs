//! Good Time Agency — island tours catalogue.
//!
//! Public catalogue with bilingual titles/descriptions; admin CRUD.
//! Slugs derive from tour_package_title() in src/bot/commands.rs; keep
//! `src/ui/screens/tours_screen.rs` PACKAGES slugs in sync via the
//! `tour_slugs_match_the_miniapp` test.
use axum::{
    extract::{Path, Query, State},
    http::{HeaderMap, StatusCode},
    routing::{get, post, put},
    Json, Router,
};
use serde::Deserialize;
use serde_json::{json, Value};
use std::collections::HashMap;

use crate::api::auth::{check_admin, check_not_blocked, check_owner_lenient};
use crate::api::rate_limit::{check_and_record, new_store, SlidingWindowStore};
use crate::AppState;

/// Tour ID validation for API paths
fn tour_id_ok(id: &str) -> Result<(), StatusCode> {
    if id.is_empty() || id.len() > 64 || !id.chars().all(|c| c.is_ascii_alphanumeric() || c == '-')
    {
        return Err(StatusCode::BAD_REQUEST);
    }
    Ok(())
}

/// Convert DB row to JSON API response
fn row_to_json(row: &sea_orm::QueryResult) -> Value {
    let photos: Value = row
        .try_get::<Value>("", "photos")
        .unwrap_or_else(|_| Value::Array(vec![]));
    json!({
        "id": row.try_get::<String>("", "id").unwrap_or_default(),
        "slug": row.try_get::<String>("", "slug").unwrap_or_default(),
        "title": row.try_get::<String>("", "title").unwrap_or_default(),
        "title_en": row.try_get::<Option<String>>("", "title_en").ok().flatten(),
        "title_he": row.try_get::<Option<String>>("", "title_he").ok().flatten(),
        "description": row.try_get::<String>("", "description").unwrap_or_default(),
        "description_en": row.try_get::<Option<String>>("", "description_en").ok().flatten(),
        "description_he": row.try_get::<Option<String>>("", "description_he").ok().flatten(),
        "duration": row.try_get::<i32>("", "duration").unwrap_or(5),
        "price": row.try_get::<Option<f64>>("", "price").ok().flatten(),
        "image_url": row.try_get::<Option<String>>("", "image_url").ok().flatten(),
        "photos": photos,
        "is_active": row.try_get::<bool>("", "is_active").unwrap_or(true),
    })
}

/// Tour request payload for admin operations
#[derive(Deserialize)]
pub struct TourRequest {
    pub slug: String,
    pub title: String,
    pub title_en: Option<String>,
    pub title_he: Option<String>,
    pub description: String,
    pub description_en: Option<String>,
    pub description_he: Option<String>,
    pub duration: Option<i32>,
    pub price: Option<f64>,
    pub image_url: Option<String>,
    pub photos: Option<Vec<String>>,
    pub is_active: Option<bool>,
}

/// Convert photos list to JSONB value
fn photos_json(photos: &Option<Vec<String>>) -> Value {
    Value::Array(
        photos
            .clone()
            .unwrap_or_default()
            .into_iter()
            .map(Value::String)
            .collect(),
    )
}

pub fn routes() -> Router<AppState> {
    Router::new()
        // Public tours catalogue
        .route("/tours", get(list_tours))
        .route("/tours/:id", get(get_tour))
        // Admin
        .route("/admin/tours", get(list_admin_tours).post(create_tour))
        .route("/admin/tours/:id", put(update_tour).delete(delete_tour))
}

// ── Public Tour Endpoints ───────────────────────────────────────

async fn list_tours(
    Query(params): Query<HashMap<String, String>>,
    State(state): State<AppState>,
) -> Result<Json<Value>, StatusCode> {
    let limit = params.get("limit").and_then(|s| s.parse().ok()).unwrap_or(50);
    let offset = params.get("offset").and_then(|s| s.parse().ok()).unwrap_or(0);

    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let sql = format!(
        "SELECT t.id, t.slug, t.title, t.title_en, t.title_he, t.description, t.description_en, \
         t.description_he, t.duration, t.price, t.image_url, t.photos, t.is_active \
         FROM tours t WHERE t.is_active = TRUE ORDER BY t.title LIMIT $1 OFFSET $2"
    );
    let rows = state
        .db
        .orm
        .query_all(Statement::from_sql_and_values(
            DbBackend::Postgres,
            sql,
            [limit.clamp(1, 100).into(), offset.clamp(0, 1000).into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("list_tours: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;

    Ok(Json(json!({
        "tours": rows.iter().map(row_to_json).collect::<Vec<_>>(),
        "count": rows.len(),
    })))
}

async fn get_tour(
    Path(id): Path<String>,
    State(state): State<AppState>,
) -> Result<Json<Value>, StatusCode> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let sql = format!(
        "SELECT t.id, t.slug, t.title, t.title_en, t.title_he, t.description, t.description_en, \
         t.description_he, t.duration, t.price, t.image_url, t.photos, t.is_active \
         FROM tours t WHERE t.id = $1 AND t.is_active = TRUE"
    );
    let row = state
        .db
        .orm
        .query_one(Statement::from_sql_and_values(
            DbBackend::Postgres,
            sql,
            [id.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("get_tour: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;

    let tour = match row {
        Some(r) => row_to_json(&r),
        None => return Err(StatusCode::NOT_FOUND),
    };

    Ok(Json(json!({ "tour": tour })))
}

// ── Admin Tour Endpoints ────────────────────────────────────────

async fn list_admin_tours(
    headers: HeaderMap,
    State(state): State<AppState>,
) -> Result<Json<Value>, StatusCode> {
    check_admin(&headers, &state)?;
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    let sql = format!(
        "SELECT t.id, t.slug, t.title, t.title_en, t.title_he, t.description, t.description_en, \
         t.description_he, t.duration, t.price, t.image_url, t.photos, t.is_active \
         FROM tours t ORDER BY t.created_at DESC LIMIT 200"
    );
    let rows = state
        .db
        .orm
        .query_all(Statement::from_sql_and_values(DbBackend::Postgres, sql, []))
        .await
        .map_err(|e| {
            tracing::error!("list_admin_tours: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    Ok(Json(json!({
        "tours": rows.iter().map(row_to_json).collect::<Vec<_>>(),
    })))
}

async fn create_tour(
    headers: HeaderMap,
    State(state): State<AppState>,
    Json(mut req): Json<TourRequest>,
) -> Result<Json<Value>, StatusCode> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    check_admin(&headers, &state)?;
    if req.title.trim().is_empty() || req.description.trim().is_empty() {
        return Err(StatusCode::BAD_REQUEST);
    }
    if req.slug.is_empty() || req.slug.len() > 100 {
        return Err(StatusCode::BAD_REQUEST);
    }

    // Auto-translate Hebrew fields when admin left them blank and an AI key is configured.
    if req.title_he.as_deref().map_or(true, |s| s.trim().is_empty()) {
        if let Some(ai) = &state.ai_client {
            if let Some(translated) = ai.translate_to_hebrew(&req.title, "Russian").await {
                req.title_he = Some(translated);
            }
        }
    }
    if req.description_he.as_deref().map_or(true, |s| s.trim().is_empty()) {
        if let Some(ai) = &state.ai_client {
            if let Some(translated) = ai.translate_to_hebrew(&req.description, "Russian").await {
                req.description_he = Some(translated);
            }
        }
    }

    let id = uuid::Uuid::new_v4().to_string();
    state
        .db
        .orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO tours (id, slug, title, title_en, title_he, description, description_en, description_he, duration, price, image_url, photos, is_active) \
             VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)",
            [
                id.clone().into(),
                req.slug.trim().into(),
                req.title.trim().into(),
                req.title_en.clone().filter(|s| !s.trim().is_empty()).into(),
                req.title_he.clone().filter(|s| !s.trim().is_empty()).into(),
                req.description.trim().into(),
                req.description_en.clone().filter(|s| !s.trim().is_empty()).into(),
                req.description_he.clone().filter(|s| !s.trim().is_empty()).into(),
                req.duration.unwrap_or(5).clamp(1, 30).into(),
                req.price.filter(|v| *v >= 0.0).into(),
                req.image_url.clone().filter(|s| !s.trim().is_empty()).into(),
                photos_json(&req.photos).into(),
                req.is_active.unwrap_or(true).into(),
            ],
        ))
        .await
        .map_err(|e| {
            tracing::error!("create_tour: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    Ok(Json(json!({ "success": true, "id": id })))
}

async fn update_tour(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
    Json(mut req): Json<TourRequest>,
) -> Result<Json<Value>, StatusCode> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    check_admin(&headers, &state)?;
    tour_id_ok(&id)?;
    if req.title.trim().is_empty() || req.description.trim().is_empty() {
        return Err(StatusCode::BAD_REQUEST);
    }

    // Auto-translate Hebrew fields when admin left them blank and an AI key is configured.
    if req.title_he.as_deref().map_or(true, |s| s.trim().is_empty()) {
        if let Some(ai) = &state.ai_client {
            if let Some(translated) = ai.translate_to_hebrew(&req.title, "Russian").await {
                req.title_he = Some(translated);
            }
        }
    }
    if req.description_he.as_deref().map_or(true, |s| s.trim().is_empty()) {
        if let Some(ai) = &state.ai_client {
            if let Some(translated) = ai.translate_to_hebrew(&req.description, "Russian").await {
                req.description_he = Some(translated);
            }
        }
    }

    state
        .db
        .orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "UPDATE tours SET slug = $2, title = $3, title_en = $4, title_he = $5, description = $6, \
             description_en = $7, description_he = $8, duration = $9, price = $10, image_url = $11, \
             photos = $12, is_active = $13, updated_at = NOW() WHERE id = $1",
            [
                id.clone().into(),
                req.slug.trim().into(),
                req.title.trim().into(),
                req.title_en.clone().filter(|s| !s.trim().is_empty()).into(),
                req.title_he.clone().filter(|s| !s.trim().is_empty()).into(),
                req.description.trim().into(),
                req.description_en.clone().filter(|s| !s.trim().is_empty()).into(),
                req.description_he.clone().filter(|s| !s.trim().is_empty()).into(),
                req.duration.unwrap_or(5).clamp(1, 30).into(),
                req.price.filter(|v| *v >= 0.0).into(),
                req.image_url.clone().filter(|s| !s.trim().is_empty()).into(),
                photos_json(&req.photos).into(),
                req.is_active.unwrap_or(true).into(),
            ],
        ))
        .await
        .map_err(|e| {
            tracing::error!("update_tour: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    Ok(Json(json!({ "success": true })))
}

async fn delete_tour(
    headers: HeaderMap,
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> Result<Json<Value>, StatusCode> {
    use sea_orm::{ConnectionTrait, DbBackend, Statement};
    check_admin(&headers, &state)?;
    tour_id_ok(&id)?;
    state
        .db
        .orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "DELETE FROM tours WHERE id = $1",
            [id.into()],
        ))
        .await
        .map_err(|e| {
            tracing::error!("delete_tour: {e}");
            StatusCode::INTERNAL_SERVER_ERROR
        })?;
    Ok(Json(json!({ "success": true })))
}
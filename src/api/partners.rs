//! Public partners/services config — one JSON file shared by the Mini App
//! frontend (`include_str!` in the services screen), this backend endpoint,
//! and the GIVEL PHUKET static site (its own copy of `config/partners.json`).
//!
//! GET /api/partners → the raw JSON. Public on purpose: the static site and
//! third-party surfaces may fetch it without auth. Data edits happen in
//! `config/partners.json`, never in code.

use axum::{http::header, routing::get, Router};

use crate::AppState;

/// Compiled into the binary: one source of truth, shipped with the release.
pub const PARTNERS_JSON: &str = include_str!("../../config/partners.json");

pub fn routes() -> Router<AppState> {
    Router::new().route(
        "/partners",
        get(|| async {
            (
                [(header::CONTENT_TYPE, "application/json; charset=utf-8")],
                PARTNERS_JSON,
            )
        }),
    )
}

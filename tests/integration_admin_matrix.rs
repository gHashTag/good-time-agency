//! Admin access matrix and tenant-isolation coverage.
//!
//! This service is single-tenant (one bot per deployment, see
//! `docs/ADMIN_MATRIX.md`): there is no `project_id`/`bot_id` selector to
//! substitute, so "cross-tenant read" is not expressible against the HTTP API.
//! The isolation properties that *are* real are exercised here:
//!
//! 1. A Telegram identity outside `ADMIN_IDS` is rejected even with a validly
//!    signed `initData` (-> 401).
//! 2. A valid admin identity authenticates and the response reports the
//!    verified id, never the client-supplied `?telegram_id=`.
//! 3. An admin token that does not belong to this deployment is rejected.
//! 4. Unknown selectors (`project_id`, `bot_id`) on an admin request are inert:
//!    they cannot widen access and do not change the authenticated identity.
//!
//! `matrix_*` router tests need a connectable DB and are `#[ignore]`d. Run them
//! against a THROWAWAY database (they migrate and write rows):
//!
//! ```sh
//! DATABASE_URL=postgres://postgres@localhost/woody_test \
//!   cargo test --features backend --test integration_admin_matrix \
//!   -- --ignored --test-threads=1
//! ```
//!
//! The `admin_token_is_scoped_to_bot_token` test is hermetic and runs in the
//! normal `cargo test` CI job.

#![cfg(feature = "backend")]

mod common;

use axum::body::Body;
use axum::http::{Request, StatusCode};
use http_body_util::BodyExt;
use tower::ServiceExt;

/// Hermetic (no DB): the shared admin token is an HMAC of the admin secret
/// keyed by the deployment's bot token. A token minted for `bot_a` must differ
/// from one minted for `bot_b`, so it cannot be replayed across deployments.
#[test]
fn admin_token_is_scoped_to_bot_token() {
    use good_time_agency::api::auth::generate_admin_token;

    // Deliberately non-secret, low-entropy test value (not a real credential).
    let for_a = generate_admin_token("unit-test-value", "bot_a");
    let for_b = generate_admin_token("unit-test-value", "bot_b");

    assert_eq!(for_a.len(), 64, "hex-encoded SHA-256");
    assert_ne!(
        for_a, for_b,
        "same secret under different bot tokens must not yield the same admin token"
    );
    // Deterministic for a fixed (secret, bot_token) pair.
    assert_eq!(for_a, generate_admin_token("unit-test-value", "bot_a"));
}

async fn get_admin_check(
    app: axum::Router,
    uri: &str,
    headers: &[(&str, &str)],
) -> (StatusCode, serde_json::Value) {
    let mut builder = Request::builder().uri(uri);
    for (k, v) in headers {
        builder = builder.header(*k, *v);
    }
    let response = app
        .oneshot(builder.body(Body::empty()).unwrap())
        .await
        .expect("router.oneshot");
    let status = response.status();
    let bytes = response.into_body().collect().await.unwrap().to_bytes();
    let body = serde_json::from_slice(&bytes).unwrap_or(serde_json::Value::Null);
    (status, body)
}

/// Row 1: a validly signed initData for a user that is NOT in `ADMIN_IDS`
/// (test config uses `admin_ids = [42]`) must be denied.
#[tokio::test]
#[ignore = "needs DATABASE_URL env var; run with --ignored on a throwaway DB"]
async fn matrix_non_admin_identity_is_unauthorized() {
    let Some(app) = common::make_app().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    let init_data = common::make_init_data(777, &common::test_bot_token());

    let (status, body) = get_admin_check(
        app,
        "/api/admin/check?telegram_id=777",
        &[("X-Telegram-Init-Data", &init_data)],
    )
    .await;

    assert_eq!(status, StatusCode::UNAUTHORIZED);
    assert_eq!(body["is_admin"], false);
}

/// Row 2: the configured admin (42) authenticates, and the response reports the
/// verified id, not the client-supplied query value.
#[tokio::test]
#[ignore = "needs DATABASE_URL env var; run with --ignored on a throwaway DB"]
async fn matrix_admin_identity_is_ok_and_reports_own_id() {
    let Some(app) = common::make_app().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    let init_data = common::make_init_data(42, &common::test_bot_token());

    let (status, body) = get_admin_check(
        app,
        "/api/admin/check?telegram_id=999",
        &[("X-Telegram-Init-Data", &init_data)],
    )
    .await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["is_admin"], true);
    assert_eq!(
        body["telegram_id"], 42,
        "verified admin id, never the client-supplied 999"
    );
}

/// Row 3: a token that does not belong to this deployment is rejected. The
/// per-bot scoping is proven hermetically above; here we only need the router
/// to refuse an unknown credential.
#[tokio::test]
#[ignore = "needs DATABASE_URL env var; run with --ignored on a throwaway DB"]
async fn matrix_unknown_admin_token_is_unauthorized() {
    let Some(app) = common::make_app().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    // 64 hex chars, the expected token shape, but not minted for this config.
    let unknown = "a".repeat(64);

    let (status, _) = get_admin_check(
        app,
        "/api/admin/check?telegram_id=42",
        &[("X-Admin-Token", &unknown)],
    )
    .await;

    assert_eq!(status, StatusCode::UNAUTHORIZED);
}

/// Row 4: `project_id`/`bot_id` are not read by the admin surface. Adding them
/// must not change the result: the admin identity still authenticates as the
/// verified id, and no other tenant's rows are returned.
#[tokio::test]
#[ignore = "needs DATABASE_URL env var; run with --ignored on a throwaway DB"]
async fn matrix_foreign_project_selector_is_inert() {
    let Some(app) = common::make_app().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    let init_data = common::make_init_data(42, &common::test_bot_token());

    let (status, body) = get_admin_check(
        app,
        "/api/admin/check?telegram_id=42&project_id=other&bot_id=other",
        &[("X-Telegram-Init-Data", &init_data)],
    )
    .await;

    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["is_admin"], true);
    assert_eq!(
        body["telegram_id"], 42,
        "selector noise does not change the verified identity"
    );
}

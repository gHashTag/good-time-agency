//! Integration test for PHI LOOP #20 referral confirmation semantics.
//!
//! A (pending exists): first completed order credits the referrer —
//! `referral_bonus_credited = Some(amount)`, event confirmed, ledger row.
//! B (no pending): first completed order credits NOTHING —
//! `referral_bonus_credited = None` (pre-fix this was a false-positive
//! Some(bonus) on the no-op Ok from confirm_referral).
//!
//! Marked `#[ignore]` — runs with:
//! ```sh
//! DATABASE_URL=postgres://.../woody_bot_test cargo test --features backend \
//!   --test integration_referral_confirm -- --ignored --nocapture
//! ```
//! The common harness refuses non-test DSNs (see tests/common/mod.rs).

#![cfg(feature = "backend")]

mod common;

use good_time_agency::db::orders::complete_order_and_update_loyalty;
use sea_orm::{ConnectionTrait, DbBackend, Statement};
use serde_json::json;

fn suffix() -> i64 {
    (std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map(|d| (d.as_nanos() % 1_000_000) as i64)
        .unwrap_or(0))
    .abs()
}

async fn seed_strain(db: &good_time_agency::db::Database, tag: &str) -> (String, String) {
    let strain_id = uuid::Uuid::new_v4().to_string();
    let strain_name = format!("integration-referral-{}-{}", tag, suffix());
    db.orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO strains (id, name, price_per_gram, is_available) VALUES ($1,$2,$3,TRUE)",
            [
                strain_id.clone().into(),
                strain_name.clone().into(),
                100.0_f64.into(),
            ],
        ))
        .await
        .expect("seed strain");
    (strain_id, strain_name)
}

async fn seed_order(
    db: &good_time_agency::db::Database,
    telegram_id: i64,
    strain_id: &str,
    strain_name: &str,
) -> String {
    let order_id = uuid::Uuid::new_v4().to_string();
    let items = json!([{
        "strain_id": strain_id,
        "strain_name": strain_name,
        "quantity": 1.0,
    }]);
    db.orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO orders (id, telegram_id, customer_name, items, subtotal, bonus_used, total, status, created_at) \
             VALUES ($1,$2,$3,$4::jsonb,$5,0,$5,'pending',NOW())",
            [
                order_id.clone().into(),
                telegram_id.into(),
                format!("test-customer-{}", telegram_id).into(),
                items.to_string().into(),
                100.0_f64.into(),
            ],
        ))
        .await
        .expect("seed order");
    order_id
}

async fn scalar_i64(db: &good_time_agency::db::Database, sql: String) -> i64 {
    let row = db
        .orm
        .query_one(Statement::from_string(DbBackend::Postgres, sql))
        .await
        .expect("scalar query");
    row.and_then(|r| r.try_get::<i64>("", "v").ok())
        .unwrap_or(0)
}

#[tokio::test]
#[ignore = "needs scratch DATABASE_URL (db name containing test); run with --ignored"]
async fn first_order_credits_pending_referral() {
    let Some((_app, db)) = common::make_app_with_db().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    let base = 999_500_000 + suffix();
    let referrer = base;
    let referred = base + 1;

    db.orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO referral_events (id, referrer_id, referred_id, code, bonus_paid, status, source) \
             VALUES ($1::uuid,$2,$3,'E2ECODE1',0,'pending','telegram_start')",
            [
                uuid::Uuid::new_v4().to_string().into(),
                referrer.into(),
                referred.into(),
            ],
        ))
        .await
        .expect("seed pending referral");

    let (strain_id, strain_name) = seed_strain(&db, "a").await;
    let order_id = seed_order(&db, referred, &strain_id, &strain_name).await;
    let completion = complete_order_and_update_loyalty(&db.orm, &order_id, 0.0)
        .await
        .expect("complete order")
        .expect("completion present");
    let credited = completion
        .referral_bonus_credited
        .expect("pending referral must be credited on first completed order");
    assert!(credited > 0.0, "credited bonus must be positive, got {credited}");
    assert_eq!(
        scalar_i64(
            &db,
            format!("SELECT count(*) AS v FROM referral_events WHERE referred_id={referred} AND status='confirmed'")
        )
        .await,
        1,
        "event must be confirmed"
    );
    assert_eq!(
        scalar_i64(
            &db,
            format!("SELECT count(*) AS v FROM bonus_transactions WHERE telegram_id={referrer} AND tx_type='referral_bonus'")
        )
        .await,
        1,
        "referrer ledger row must exist"
    );
}

#[tokio::test]
#[ignore = "needs scratch DATABASE_URL (db name containing test); run with --ignored"]
async fn first_order_without_pending_credits_nothing() {
    let Some((_app, db)) = common::make_app_with_db().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    let lone = 999_600_000 + suffix();
    let (strain_id, strain_name) = seed_strain(&db, "b").await;
    let order_id = seed_order(&db, lone, &strain_id, &strain_name).await;
    let completion = complete_order_and_update_loyalty(&db.orm, &order_id, 0.0)
        .await
        .expect("complete order")
        .expect("completion present");
    assert_eq!(
        completion.referral_bonus_credited, None,
        "no pending referral → no credit reported (false-positive regression)"
    );
    assert_eq!(
        scalar_i64(
            &db,
            format!("SELECT count(*) AS v FROM referral_events WHERE referred_id={lone}")
        )
        .await,
        0,
        "no referral event may appear for an unattributed user"
    );
}

/// PHI LOOP #20 semantic variant: with REFERRAL_CONFIRM_MODE=post_event, a
/// pre-existing buyer (completed order BEFORE the referral event) still
/// confirms on their first completed order created AFTER the event.
#[tokio::test]
#[ignore = "needs scratch DATABASE_URL (db name containing test); run with --ignored"]
async fn post_event_mode_credits_existing_buyer() {
    let Some((_app, db)) = common::make_app_with_db().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    let base = 999_700_000 + suffix();
    let referrer = base;
    let referred = base + 1;

    // Prior completed order (before any referral exists).
    let (s1id, s1name) = seed_strain(&db, "c1").await;
    let prior_order = seed_order(&db, referred, &s1id, &s1name).await;
    complete_order_and_update_loyalty(&db.orm, &prior_order, 0.0)
        .await
        .expect("complete prior order")
        .expect("completion present");

    // Pending referral attributed AFTER that completed order.
    db.orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO referral_events (id, referrer_id, referred_id, code, bonus_paid, status, source) \
             VALUES ($1::uuid,$2,$3,'E2EPOST1',0,'pending','telegram_start')",
            [
                uuid::Uuid::new_v4().to_string().into(),
                referrer.into(),
                referred.into(),
            ],
        ))
        .await
        .expect("seed pending referral");

    // New order created after the event, completed in post_event mode.
    let (s2id, s2name) = seed_strain(&db, "c2").await;
    let order_id = seed_order(&db, referred, &s2id, &s2name).await;
    std::env::set_var("REFERRAL_CONFIRM_MODE", "post_event");
    let completed = complete_order_and_update_loyalty(&db.orm, &order_id, 0.0).await;
    std::env::remove_var("REFERRAL_CONFIRM_MODE");
    let completion = completed.expect("complete post-event order").expect("completion present");
    let credited = completion
        .referral_bonus_credited
        .expect("post_event mode must credit existing buyer on post-event order");
    assert!(credited > 0.0, "credited bonus must be positive, got {credited}");
    assert_eq!(
        scalar_i64(
            &db,
            format!("SELECT count(*) AS v FROM referral_events WHERE referred_id={referred} AND status='confirmed'")
        )
        .await,
        1,
        "event must be confirmed in post_event mode"
    );
}

/// PHI LOOP #20 semantic variant guard: in post_event mode, completing an
/// order CREATED BEFORE the referral event must NOT confirm.
#[tokio::test]
#[ignore = "needs scratch DATABASE_URL (db name containing test); run with --ignored"]
async fn post_event_mode_ignores_pre_event_order() {
    let Some((_app, db)) = common::make_app_with_db().await else {
        eprintln!("DATABASE_URL not set — skipping");
        return;
    };
    let base = 999_800_000 + suffix();
    let referrer = base;
    let referred = base + 1;

    // Order created FIRST (its created_at predates the referral event).
    let (strain_id, strain_name) = seed_strain(&db, "d").await;
    let order_id = seed_order(&db, referred, &strain_id, &strain_name).await;
    db.orm
        .execute(Statement::from_sql_and_values(
            DbBackend::Postgres,
            "INSERT INTO referral_events (id, referrer_id, referred_id, code, bonus_paid, status, source) \
             VALUES ($1::uuid,$2,$3,'E2EPOST2',0,'pending','telegram_start')",
            [
                uuid::Uuid::new_v4().to_string().into(),
                referrer.into(),
                referred.into(),
            ],
        ))
        .await
        .expect("seed pending referral after order");

    std::env::set_var("REFERRAL_CONFIRM_MODE", "post_event");
    let completed = complete_order_and_update_loyalty(&db.orm, &order_id, 0.0).await;
    std::env::remove_var("REFERRAL_CONFIRM_MODE");
    let completion = completed.expect("complete pre-event order").expect("completion present");
    assert_eq!(
        completion.referral_bonus_credited, None,
        "pre-event order must not confirm in post_event mode"
    );
    assert_eq!(
        scalar_i64(
            &db,
            format!("SELECT count(*) AS v FROM referral_events WHERE referred_id={referred} AND status='pending'")
        )
        .await,
        1,
        "event must stay pending for pre-event order"
    );
}

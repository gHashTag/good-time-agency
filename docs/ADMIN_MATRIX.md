# Admin access matrix and tenant isolation

Status: 2026-12-14. Companion to `tests/integration_admin_matrix.rs` and
`scripts/admin_matrix.sh`.

## Scope: how many "bots" this service runs

This repository (`good-time-agency`) is **single-tenant**: one Telegram bot per
deployment, selected by the `BOT_TOKEN` environment variable. Grep-verified:

- There is no `project_id`, `bot_id`, `tenant`, `projectId` or `botId` column,
  query parameter or header anywhere in `src/` or `whitelabel_templates/`.
- `src/unified/` (a TURBOTBOT-style multi-service scaffold) is **not wired into
  the router**: nothing in `src/main.rs` or `src/api/mod.rs` references
  `unified_router` or `UnifiedState`.
- The five `whitelabel_templates/*_concierge/` entries are brand **templates**
  for the separate Node TURBOTBOT system (`turbobot_host.mjs`,
  `DEPLOYMENT_SCRIPT.mjs`, `TURBOBOT_DEPLOYMENT.md`). They are not deployed by
  this Rust binary and expose no admin UI here.

Consequence: the requested cross-tenant test — "as bot A's admin, request bot
B's data by substituting `project_id`/`bot_id`" — has **no injection point** in
this service. There is no parameter to substitute, and no endpoint that reads
another tenant's rows. The real tenant boundary is the process boundary: each
bot is a separate deployment with its own `BOT_TOKEN`, `ADMIN_IDS`,
`ADMIN_PASSWORD`, database and origin.

The isolation properties that *do* exist and are testable:

1. A Telegram identity not in `ADMIN_IDS` cannot use the admin API, even with a
   validly signed `initData` (-> `401`).
2. An `X-Admin-Token` minted for one `BOT_TOKEN` is rejected by a deployment
   with a different `BOT_TOKEN` (the token is an HMAC over the bot token).
3. The client-supplied `?telegram_id=` is never echoed back as the authenticated
   identity: the password path returns the sentinel `0`, the initData path
   returns the verified id (OWASP A01).

## Matrix (deployable units on this Mac / repo)

| Unit | Project | Admin entry | Identity source | Records source |
|---|---|---|---|---|
| `good-time-agency` (Rust, this repo) | shop | `/admin` (WASM, secret logo entry) + `/api/admin/*` | `ADMIN_IDS` via Telegram `initData`; `ADMIN_PASSWORD` via `X-Admin-Token` | app Postgres (users, orders, catalog, quests) |
| TURBOTBOT concierge (Node) | `whitelabel_templates/*` | none in this repo | `turbobot_config.json` `token` | Node host config/CRM |

Only the first row is built and testable from this repository. The second row is
a separate system; its admin surface is out of scope for this audit and must not
be claimed as verified.

## Login / isolation results

Live router tests need a connectable Postgres. This Mac has no `postgres`,
`docker` or `psql` (checked 2026-12-14), so the DB-backed rows in
`tests/integration_admin_matrix.rs` are `#[ignore]` and were **not** executed
here. They will run against a throwaway DB:

```sh
DATABASE_URL=postgres://postgres@localhost/woody_test \
  cargo test --features backend --test integration_admin_matrix -- --ignored --test-threads=1
```

Hermetic coverage that runs in CI (no DB) is in the same file plus the unit
tests in `src/api/auth.rs`:

- `admin_token_is_scoped_to_bot_token` (CI, no DB)
- `test_validate_init_data_wrong_token` (CI, unit)
- `test_verify_admin_token_wrong_bot_token` (CI, unit)

`scripts/admin_matrix.sh` produces the verdict table for a *running* instance
with a throwaway DB:

| bot | project | login code | foreign-data code | verdict |
|---|---|---|---|---|
| (filled by the script) | | | | |

The script never touches production: it refuses hosts that are not localhost /
`*.test` unless `ALLOW_NONLOCAL=1` is set explicitly.

## State and cache

Admin browser state is stored under the localStorage / Telegram CloudStorage
keys `wwb_admin_token` and `wwb_admin_telegram_id`. The keys are **not**
namespaced by project or bot. That is safe only because each brand is a
separate origin (separate Railway service / domain): localStorage is partitioned
by origin, so one brand's token is not visible to another.

Requirement before any multi-brand deployment behind a **shared origin or
sub-path** (e.g. `example.com/brand-a`, `example.com/brand-b`): namespace the
keys (for example `wwb_admin_token:<brand>`), otherwise brand A's admin token
survives a switch to brand B in the same tab. This is the same class of bug as
versioned editor keys. Do not deploy multi-brand on one origin until the keys
are namespaced and the localStorage-switch test below passes.

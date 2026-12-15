# AGENT MEMORY — ui-loop (v4, recreated 2026-07-08)

> Note: the iter-20 version of this file (commit "daac6e5" per session log) is
> NOT in the ui-loop history of this worktree — the SHA does not resolve here.
> Recreated from session checkpoint; treat v4 as the single source of truth.

## Proven rules
- UI is Dioxus 0.6 (Rust); `ui` module is wasm32-only → unit tests for UI logic go into `trios` (native). Invariant: `cargo test --lib` = 338 passed.
- Check with `cargo check --features web`; clippy clean; coverage via `--lcov` + python.
- CSS feature usage = fallback pair `rgba(); color-mix()` for Telegram WebView compatibility.
- hex literals are legal ONLY in `theme/mod.rs` (defines the palette).
- Token dictionary: rgb 57,255,20→--green; 0,229,255→--cyan; 255,71,87→--red; 255,230,0→--yellow; 179,136,255→--purple.
- Box-shadows and linear-gradient stops = plain rgba by design (theme-invariant glow), decided iter 16 — do not tokenize.
- Ambivalent design intent (e.g. input cards #f8fafc/#0f172a, ~46 sites) — measure, ask the owner, do not refactor unilaterally.
- Verify assumptions before implementing (5+ saves: deep-links, admin-entry, locales, neon, light-inputs).

## Failed approaches (do NOT repeat)
### Regex converters over Rust style strings (iter 16 / iter 22, SHA b16c6bc)
- The iter-16 fallback pass (c6db656) used lookahead/lookbehind regex; its re-run ate half of the rgba/color-mix pairs (56 → 17 color-mix at HEAD). The iter-16 "0 unpaired / 56 paired" claim was WRONG (line-based grep audit) — withdrawn in b16c6bc.
- Backreference regex (`\1: \2`) executed against this repo returned MATCH / NO-MATCH nondeterministically across identical invocations (literal-in-string True while regex False on the same content, then True again). Root cause unproven; suspected stale file reads in the tooling sandbox.
- A corrupted working tree with duplicated code blocks and injected comment text ("colour: …") was found mid-repair; recovered by `git checkout -- .` and redoing from HEAD.
- Invariants after ANY automated style rewrite: (1) counting check unpaired=0, dupes=0 with pair-on-adjacent-lines awareness; (2) `cargo check --features web` = 0 errors (compiler catches unterminated strings / duplicated blocks); (3) literal substring replacement preferred over regex when patching <20 known sites; (4) never re-run a converter without a dry-run diff first.

## Blockers (need owner action)
1. RESOLVED (2026-07-08): owner pushed fix/ci-green; ui-loop rebased --onto it (dropped non-mine ci.yml commit 5bdc8ea), pushed successfully, PR #17 opened (base main).
2. OPEN: GitHub Actions billing broken — ALL jobs on ALL branches (incl. main) fail in ~2-3s; PR #17 cannot merge until green (merge requires own checks green).
3. Verdict needed: ~46 ambiguous light-theme input-card literals (#f8fafc/#0f172a) — intentional or leakage (#14).
4. ollama vision ranking verdict (vl:4b vs 2.5vl).

## Proven patterns
- Cross-screen preselect (catalog -> application, issue #6 pt 2, SHA 4a65b21): sentinel-based AtomicU32 carrier in trios/store works on native AND wasm32 (Dioxus signals are component-local; no global signal needed). take-once semantics make remounts safe. Unit-test the carrier natively in trios.

## Proven patterns
- Hidden-entry a11y (iter 28, SHA 829911b): give gesture-hidden controls role="button"+tabindex=0 but keep the accessible label neutral — never name the hidden destination in the a11y tree (leak).

## Proven patterns
- 'Dead module' claims from audits must be grep-verified before contracting deletion (iter 31): locales.rs turned out live via cart_abandonment.rs server-side texts. Contract corrections are posted in-thread per honesty rule.

## Proven patterns
- l3 migration (iter 33, SHA 2637033): 28 l3 sites -> 24 ha.* keys, helper deleted. Invariants caught 3 intermediate script bugs (trailing-comma arg, split-anchor count, names() upper-vs-[a-z]) BEFORE any write reached disk — atomic build-then-write both files + assert-first is the safe recipe for batch rsx rewrites.
- Remaining i18n surface: 4th style `if lang == Lang::Russian {..} else {..}` inline literals in screens (e.g. application_screen.rs:330) — grep 'lang == Lang::' to inventory; plus ui/lang.rs has own translation path (61+ callsites).

## Unverified (accumulated)
- Live device: zoom/swipes/retry, BackButton, haptic, 12px floor, light contrast;
- light-theme + color-mix render in Telegram WebView (main open risk for #13/#14);
- he/th/zh i18n semantics; 3 store.rs lines; wasm coverage (needs GO).

## Proven patterns
- **wasm-only compile invariant (iter 35, SHAs 1cbfd94 + 9ad389e): `src/ui` + `src/pages` are `#[cfg(target_arch = "wasm32")]` in src/lib.rs, so NATIVE check/test NEVER compiled the ui tree.** 34 commits of l3/color-mix/i18n slices were only verified by the first-ever wasm run. The real UI gate is `cargo check --target wasm32-unknown-unknown --features web` — run it after every ui-tree slice; "0 errors" from native check proves nothing about ui/.
- Splice damage pattern from bad del-slices: `}; colour:` / `; style: "` fragments surviving INSIDE style strings; duplicated struct-tails + helpers glued inside a fn (menu_screen 89:162); bare `let retry_label =` trios pasted into preambles where their source binding never existed (events 732-734).
- use-lines may live MID-FILE (home_agency had them directly after a deleted helper fn): a block-del script can swallow imports silently. After any del-block, re-grep the file's use/struct inventory against origin/main.
- rsx gotchas: bare `t(lang, ...)` as rsx child/attr from l3 rewrite does not parse (needs `{ t(...) }` or `"{t(...)}"`); a bare `let` directly inside an rsx if-branch body does not parse either (dioxus 0.6) — hoist the binding or inline the expression; `onclick: move |_| nav.push(...)` needs a block + `;` (push returns Option → SpawnIfAsync error); closures capturing a Signal they `.set()` need the Signal declared `mut`.
- Cheapest i18n path (slice 4): before minting new keys, diff candidate ru/en strings against the existing table verbatim — turbobot urgency/tier turned out 1:1 with app.* keys (9 sites, 0 new keys). New keys minted: 8 orb.* (consts + he/ru/en + get_translations list + lock test = 342).

## Proven patterns
- CI gate parity (iter 36, SHA 2329356): local pre-merge gate = clippy -D warnings on wasm32 target. Routable-derive lints fire on the DERIVE span — item-level #[allow] cannot silence them; wrap the enum in a module + pub use. Empty Err(_) match arm → if let Ok is a safe question_mark rewrite; FixedOffset::east_opt(7*3600) fallback is mathematically unreachable (25200 < 86400).
- GitHub Actions billing/spend-limit failure ("job was not started...") hits ALL workflows/branches at startup — verify with `gh run view` annotations before blaming workflow files (issue #40, owner action required; no repo fix exists).

## Proven patterns
- Empty-literal trap (iter 37, SHA bbba1e3): a tuple loop with a `('', '#')` pair ran `s.replace('', var)` which inserts the var BETWEEN EVERY CHARACTER of 89 files (python quirk: count('')==len+1). Caught by post-write invariant check (head + grep of an untouched-in-spirit file), healed by `git checkout -- src/ui` (nothing committed) + rewritten one-liner. Rule: batch replaces must be a flat list of (old,new) pairs, each non-empty, with `assert old` and a post-write `git diff --stat` sanity bound BEFORE gates.
- Neon census (iter 37): `#39ff14` == dark `--green` token value; hardcoded copies were the real debt (133), and #b388ff x23 silently ignored light `--purple: #8b5cf6`. Copy-literals of token VALUES defeat theme switching — census with `grep -rioE` + exclude the theme file itself.

## Issue ledger
- #20 items 2-3 (334ba29, iter 38): ConfirmOutcome Credited/NoPending kills the false-positive referrer ping; post-commit confirm retries x3 (idempotent via FOR UPDATE + pending filter). Item 1 (attribution semantics) = owner verdict, untouched. DB test in chain_tests is #[ignore] + localhost-guard; runs only with a throwaway DATABASE_URL (no local postgres in this env).
- Backend-wide clippy debt exists OUTSIDE the wasm gate: bot/commands.rs derive-span, bot/mod.rs dead fn, api/events.rs + bot/notify.rs if_same_then_else, api/quests.rs redundant_closure + useless_conversion. Candidates for a "backend clippy-zero" slice mirroring the wasm pass; derive-span lints may need the route_impl wrapper pattern.
- Clippy caching trap: `git stash` + re-clippy can report 0 errors from cache — `touch` the changed files to force recompile before believing a delta.
- Backend clippy-zero DONE (iter 38, second commit): 6 lints fixed; -D warnings exit 0 now holds for BOTH trees. Derive-span unreachable_code (teloxide BotCommands) fixed via mod-wrapper + module-level allow + re-export; wrapper needs its own `use teloxide::utils::command::BotCommands` (outer imports don't cross) and the outer import must drop. Bot gate update: CI-parity is now wasm clippy + wasm check + cargo test --lib + backend clippy -D warnings + backend lib tests.
- Iter 39 sweep: #5/#6/#7 all verified resolved on ui-loop (audit line numbers stale). #7 false-positive: locales.rs is backend-live (cart_abandonment), not dead. Contrast measured: --text-secondary #9ca3b8 = 6.32:1 dark, 4.55:1 light (AA). Code backlog exhausted — #11/#20 item1, #14, #18 all owner-GO gated (#18 needs prod test-lead approval). Only live-device verdicts and CI billing remain before any merge.
- Iter 40: main upmerge (+34 owner commits incl. their OWN ConfirmOutcome impl, fire-once without retry). Merge resolution rules that worked: keep supersets (my retry+outcome over their fire-once); adopt owner's newer fixes (var(--bg)/#2d9e0f button black-on-black fix, --green-text token, uikit classes — layer my inline retry styles UNDER their class hooks). PYTHON GROUP BUG: re.sub with keeps list — group(0) is the WHOLE match, group(1)=HEAD side, group(2)=main; passing 0/1 indices silently keeps the wrong side (accessories/menu initially resolved to HEAD by mistake; caught because the assert `<<<<<<< not in s2` fired on group(0) cases before write). Post-merge gates: backend 916 tests, both clippy 0. New owner infra: ops/ scripts, qa/visual-regression, tests/integration_referral_confirm.rs (owner wrote an integration test for my confirm work!), specs/loop/phi_loop.t27.
- Iter 41: owner infra adopted as gate: ops/check-uikit.sh (13 static UI-Kit rules). Local dist absent (trunk not installed in this env) -> run checker in served mode against live URL = read-only GET evidence; live passed 13/13 (owner deploy confirmed took). EventDetailScreen 404 now i18n-mapped (T_EVENTS_EVENT_NOT_FOUND) instead of raw 'HTTP 404'. ops/presence-heartbeat.sh writes remote mesh via ssh — NOT ours to run (external action). Owner spec specs/loop/phi_loop.t27 invariants match our loop (15min, evidence-required, merge-only-green). Backlog still owner-GO gated.
- Iter 41b: DB integration suite FIRST TIME EXECUTED (pgserver python pkg = embedded postgres binaries, no brew/docker needed; TCP instance: initdb -U postgres + pg_ctl -o "-p 15432 -c listen_addresses=127.0.0.1"). Full sweep 44/44 files, 162 passed. Found+fixed prod bug: book_event INSERT binding skipped `status` column -> idem_key/stars_cost/stars_tx_id shifted left, text into bigint stars_paid = 500 on EVERY paid booking (issue #45, fix 522a6a2). Also: is_safe_test_dsn query-strip bug, harness tracing init (init_test_tracing in tests/common), smoke service rename, --test-threads=1 on fresh DB (migration race). Matrix files /tmp/ignored_matrix{,2}.txt.
- Iter 42: ops/run-db-tests.sh landed (own NEXT_STEP variant 3): throwaway PG via pgserver, port override DBTEST_PORT, trap-stops server. Gotcha: pg_ctl start fails with 'could not create any TCP/IP sockets' if a stale instance holds the port (pkill -f phi-pg-tcp first). Verified 44/44 PASS, exit 0. Main drift 4 owner commits (assets-audit ops/docs only) upmerged as b7c1222, gates green (916/0/4 lib).
- Iter 43: owner self-closed #48 (prod referral e2e proven, fake users 99970000x, balance 300, full cleanup) — referrer chain now proven on PROD binary, not just scratch-DB. #20 semantic variant remains owner decision. Upmerged aabc966 (qa tick32). PR #17 head: full gate matrix incl 44/44 DB suite posted as PR comment — owner can verify without CI while #40 blocks.
- Iter 44: owner resolved #20 implementation-side: env-gated REFERRAL_CONFIRM_MODE=post_event (default off) in orders.rs + scenarios C/D in integration_referral_confirm (NOT deployed — owner semantic decision pending). Upmerged 9be3838: auto-merge in orders.rs clean with my ConfirmOutcome retry code; full gate incl DB suite 44/44 PASS on merged head, lib now 918 (+2 owner unit tests). Both variants now coexist behind env flag.
- Iter 45: issue #49 compression audit: prod wire-size matrix measured (read-only curl). br served on ALL assets incl wasm 4085298->676221 bytes (-83%), index/js/css too — owner fix c769a13 confirmed live, acceptance met, evidence comment posted. Gotcha: extract wasm path from index with single-quote/newline-safe parsing (js init snippet, not src attr).
- Iter 46: check-uikit.sh gotcha: bare invocation = LOCAL mode vs stale dist/ -> 13 phantom FAILs; served mode needs explicit URL arg. Live confirmed ALL PASS incl wasm br (13/13). Self-correction protocol worked: verified tokens exist in tree, then live main css (grep 18/3 hits), reproduced allcss pipeline manually (strings present), only then found invocation-mode bug. dist/ on disk is stale — local mode unreliable until next deploy build.
- Mode banner landed in check-uikit.sh (own NEXT_STEP variant 3): first output line now declares LOCAL/SERVED mode + stale-build warning.

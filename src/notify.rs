use crate::config::Config;
use teloxide::prelude::*;
use teloxide::types::ParseMode;
use teloxide::Bot;

/// True when running inside Railway (RAILWAY_ENVIRONMENT is set) or when
/// NODE_ENV=production. Used as a less-fragile deploy gate than a single
/// git-specific env var, which Railway only injects for GitHub-sourced deploys.
fn is_railway_production() -> bool {
    std::env::var("RAILWAY_ENVIRONMENT").is_ok()
        || std::env::var("NODE_ENV").unwrap_or_default() == "production"
}

/// Deploy-marker written after a successful deploy notification so a plain
/// service restart (same BUILD_VERSION + subject) does not re-ping admins.
const DEPLOY_MARKER_FILE: &str = ".deploy-notified";

/// Stable content hash (FNV-1a 64) of one deploy notification.
/// Keyed on CONTENT, not BUILD_VERSION: if a deployer forgets to remove
/// DEPLOY_* after a successful send, a later rebuild/restart replays the
/// same content and is skipped — stale text can never be re-sent as if it
/// described a new deploy. New content => new key => sends again.
fn deploy_marker_key(subject: &str, changed: &[String], tests: &[String]) -> String {
    let mut hash: u64 = 0xcbf2_9ce4_8422_2325;
    let mut mix = |bytes: &[u8]| {
        for &b in bytes {
            hash ^= b as u64;
            hash = hash.wrapping_mul(0x0000_0100_0000_01b3);
        }
    };
    mix(subject.as_bytes());
    mix(&[0]);
    for l in changed {
        mix(l.as_bytes());
        mix(&[0]);
    }
    mix(&[0xff]);
    for l in tests {
        mix(l.as_bytes());
        mix(&[0]);
    }
    format!("fnv1a:{hash:016x}")
}

fn split_deploy_list(raw: &str) -> Vec<String> {
    raw.split(|c| c == ';' || c == '\n')
        .map(|s| s.trim().trim_start_matches(['-', '•', '*']).trim().to_string())
        .filter(|s| !s.is_empty())
        .collect()
}

fn is_changed_marker(line: &str) -> bool {
    let l = line.trim().to_lowercase();
    l.starts_with("что изменено:") || l.starts_with("изменено:") || l.starts_with("changed:")
}

fn is_test_marker(line: &str) -> bool {
    let l = line.trim().to_lowercase();
    l.starts_with("что тестировать:")
        || l.starts_with("тестировать:")
        || l.starts_with("тест:")
        || l.starts_with("проверить:")
        || l.starts_with("test:")
        || l.starts_with("tests:")
        || l.starts_with("check:")
}

/// Split a deploy text into (subject, changed, tests).
/// Line 1 = subject. Lines before any marker count as changed (commit bodies).
/// Marker lines switch section; text after the marker colon is an item.
fn parse_structured_deploy_text(text: &str) -> (String, Vec<String>, Vec<String>) {
    let mut subject = String::new();
    let mut changed: Vec<String> = Vec::new();
    let mut tests: Vec<String> = Vec::new();
    #[derive(Clone, Copy, PartialEq)]
    enum Sec {
        Changed,
        Tests,
    }
    let mut sec = Sec::Changed;
    for raw in text.lines() {
        let line = raw.trim();
        if line.is_empty() {
            continue;
        }
        if subject.is_empty() {
            subject = line.to_string();
            continue;
        }
        let marker_rest = |l: &str| -> String {
            l.split_once(':')
                .map(|x| x.1.trim().trim_start_matches(['-', '•', '*']).trim().to_string())
                .unwrap_or_default()
        };
        if is_changed_marker(line) {
            sec = Sec::Changed;
            let rest = marker_rest(line);
            if !rest.is_empty() {
                changed.push(rest);
            }
            continue;
        }
        if is_test_marker(line) {
            sec = Sec::Tests;
            let rest = marker_rest(line);
            if !rest.is_empty() {
                tests.push(rest);
            }
            continue;
        }
        let item = line.trim_start_matches(['-', '•', '*']).trim().to_string();
        match sec {
            Sec::Changed => changed.push(item),
            Sec::Tests => tests.push(item),
        }
    }
    (subject, changed, tests)
}

/// Render a deploy notification. HARD RULE (owner, 2026-12-14): the message
/// must say concretely WHAT CHANGED and WHAT TO TEST. A generic ping
/// ("новый деплой", no changed items, or no test checklist) is REFUSED —
/// the caller logs the error and sends nothing.
fn render_deploy_text(
    subject: &str,
    changed: &[String],
    tests: &[String],
    stamp: &str,
    author: &str,
) -> Result<String, String> {
    let subject = subject.trim();
    if subject.is_empty()
        || subject.eq_ignore_ascii_case("новый деплой")
        || subject.eq_ignore_ascii_case("new deploy")
    {
        return Err(
            "deploy subject is empty or generic — state concretely what changed".to_string(),
        );
    }
    if changed.is_empty() {
        return Err(
            "no changed items — add a 'Что изменено:' section with concrete items".to_string(),
        );
    }
    if tests.is_empty() {
        return Err(
            "no test checklist — add a 'Что тестировать:' section with concrete checks"
                .to_string(),
        );
    }
    let esc = crate::util::html_escape;
    let build = env!("BUILD_VERSION");
    let mut text = format!(
        "🚀 <b>Новый деплой на проде</b>\n━━━━━━━━━━━━━━━━\n📦 {}\n",
        esc(subject)
    );
    if stamp == build {
        text.push_str(&format!("🔖 v{build}\n"));
    } else {
        text.push_str(&format!("🔖 {} · v{build}\n", esc(stamp)));
    }
    if !author.trim().is_empty() {
        text.push_str(&format!("👤 {}\n", esc(author.trim())));
    }
    text.push_str("\n<b>Что изменено:</b>");
    for l in changed {
        text.push_str(&format!("\n• {}", esc(l)));
    }
    text.push_str("\n\n<b>🧪 Что тестировать:</b>");
    for l in tests {
        text.push_str(&format!("\n• {}", esc(l)));
    }
    Ok(text)
}

/// Send a Telegram message to every admin in `config.admin_ids`.
///
/// Cycle #149: previously this re-escaped `text` via `html_escape` and
/// sent with no `parse_mode`, so callers that formatted with `<b>` /
/// `<i>` saw literal `&lt;b&gt;` markup in the admin chat — and any
/// `html_escape`-already-applied user field came through double-escaped
/// (`&lt;Bob&gt;` → `&amp;lt;Bob&amp;gt;`). The fix:
///   1. Send with `parse_mode=Html` so the markup renders.
///   2. Don't re-escape — callers are responsible for `html_escape`ing
///      their user-controlled substrings (audited cycle #149).
pub async fn notify_admins(bot: &Bot, config: &Config, text: &str) -> usize {
    if config.admin_ids.is_empty() {
        tracing::warn!(
            "notify_admins: no ADMIN_IDS configured, skipping {} byte(s) of text",
            text.len()
        );
        return 0;
    }
    tracing::info!(
        "notify_admins: sending to {} admin(s)",
        config.admin_ids.len()
    );
    let mut sent = 0usize;
    let mut failed = 0usize;
    for admin_id in &config.admin_ids {
        match bot
            .send_message(teloxide::types::ChatId(*admin_id), text)
            .parse_mode(ParseMode::Html)
            .await
        {
            Ok(_) => {
                sent += 1;
                tracing::debug!("notify_admins: delivered to admin_id={}", admin_id);
            }
            Err(e) => {
                failed += 1;
                tracing::warn!("notify_admins failed for admin_id={}: {}", admin_id, e);
            }
        }
    }
    tracing::info!("notify_admins: done (sent={}, failed={})", sent, failed);
    sent
}

/// On startup after a successful Railway deploy, tell every admin WHAT shipped
/// (the commit subject) + the version, so they know which area to test/check.
///
/// Fired on boot — the only reliable "deploy succeeded" signal (the new backend
/// booted). A rare extra ping on a crash-restart is acceptable (also useful).
///
/// Railway only injects `RAILWAY_GIT_COMMIT_*` env vars for deployments that
/// originate from a GitHub repo integration. CLI `railway up` deploys do NOT
/// receive those variables, so the old gate (`RAILWAY_GIT_COMMIT_SHA` present)
/// silently skipped deploy notifications. The new gate keys off the environment
/// itself (`RAILWAY_ENVIRONMENT` / `NODE_ENV=production`) and uses git env as
/// best-effort metadata.
pub async fn notify_deploy(bot: &Bot, config: &Config) {
    tracing::info!("notify_deploy: starting deploy notification check");
    if !is_railway_production() {
        tracing::info!(
            "notify_deploy: not a Railway/production environment — skipping (local dev)"
        );
        return;
    }

    let sha = std::env::var("RAILWAY_GIT_COMMIT_SHA").unwrap_or_default();
    let sha7: String = if sha.is_empty() {
        env!("BUILD_VERSION").to_string()
    } else {
        sha.chars().take(7).collect()
    };
    let full_msg = std::env::var("RAILWAY_GIT_COMMIT_MESSAGE").unwrap_or_default();
    let author = std::env::var("RAILWAY_GIT_AUTHOR").unwrap_or_default();
    tracing::info!(
        "notify_deploy: production boot (sha_len={}, msg_len={}, author_len={}, admin_ids={})",
        sha.len(),
        full_msg.len(),
        author.len(),
        config.admin_ids.len()
    );

    if config.admin_ids.is_empty() {
        tracing::error!(
            "notify_deploy: ADMIN_IDS is empty — deploy notification has nowhere to go"
        );
        return;
    }

    // HARD RULE (owner, 2026-12-14): concrete subject + changed list + test
    // checklist are mandatory. Sources, in priority order per field:
    // DEPLOY_SUBJECT / DEPLOY_CHANGED / DEPLOY_TESTS env (set by the deployer
    // for this restart, from `git log <prev>..HEAD`), else the structured
    // Railway commit message (line 1 = subject, "Что изменено:" / "Что
    // тестировать:" sections). Incomplete input is REFUSED — no generic ping.
    let (p_subject, p_changed, p_tests) = parse_structured_deploy_text(&full_msg);
    let env_subject = std::env::var("DEPLOY_SUBJECT").unwrap_or_default();
    let subject = if env_subject.trim().is_empty() {
        p_subject
    } else {
        env_subject.trim().to_string()
    };
    let env_changed = std::env::var("DEPLOY_CHANGED").unwrap_or_default();
    let changed = if env_changed.trim().is_empty() {
        p_changed
    } else {
        split_deploy_list(&env_changed)
    };
    let env_tests = std::env::var("DEPLOY_TESTS").unwrap_or_default();
    let tests = if env_tests.trim().is_empty() {
        p_tests
    } else {
        split_deploy_list(&env_tests)
    };

    let text = match render_deploy_text(&subject, &changed, &tests, &sha7, &author) {
        Ok(t) => t,
        Err(e) => {
            tracing::error!(
                "notify_deploy: {e} — generic deploy ping refused \
                 (set DEPLOY_SUBJECT/DEPLOY_CHANGED/DEPLOY_TESTS for this restart)"
            );
            return;
        }
    };

    // Anti-duplicate: this exact CONTENT was already delivered — a plain
    // restart (or a rebuild with stale DEPLOY_* still in env) must not
    // re-ping the admins with the same text.
    let marker_key = deploy_marker_key(&subject, &changed, &tests);
    if let Ok(prev) = std::fs::read_to_string(DEPLOY_MARKER_FILE) {
        if prev.trim() == marker_key {
            tracing::info!("notify_deploy: already notified for this stamp+subject — skipping duplicate");
            return;
        }
    }

    tracing::info!(
        "notify_deploy: built structured message ({} chars), calling notify_admins",
        text.len()
    );
    let sent = notify_admins(bot, config, &text).await;
    if sent > 0 {
        if let Err(e) = std::fs::write(DEPLOY_MARKER_FILE, format!("{marker_key}\n")) {
            tracing::warn!("notify_deploy: marker write failed: {e}");
        }
    } else {
        tracing::error!(
            "notify_deploy: no admin received the message (sent=0) — marker NOT written; \
             fix delivery (bot token?) and restart with DEPLOY_* still set to retry"
        );
    }
    tracing::info!("notify_deploy: finished");
}

/// Manual deploy notification — used by the `/api/admin/notify-deploy` endpoint.
///
/// HARD RULE (owner, 2026-12-14): the note MUST be structured — line 1 is the
/// concrete subject, followed by "Что изменено:" items and a "Что тестировать:"
/// checklist. An unstructured note is REFUSED (nothing is sent) and the
/// returned string starts with "REFUSED" so the endpoint answers 400.
///
/// Returns the rendered message text, or a "REFUSED: …" string, so the HTTP
/// response can echo it for debugging.
pub async fn notify_deploy_manual(bot: &Bot, config: &Config, note: &str) -> String {
    tracing::info!(
        "notify_deploy_manual: manual trigger (note_len={})",
        note.len()
    );
    if config.admin_ids.is_empty() {
        tracing::error!(
            "notify_deploy_manual: ADMIN_IDS is empty — manual notification has nowhere to go"
        );
        return "REFUSED: ADMIN_IDS is empty — no recipients".to_string();
    }

    let sha = std::env::var("RAILWAY_GIT_COMMIT_SHA")
        .map(|s| s.chars().take(7).collect::<String>())
        .unwrap_or_else(|_| env!("BUILD_VERSION").to_string());
    let (subject, changed, tests) = parse_structured_deploy_text(note);
    let text = match render_deploy_text(&subject, &changed, &tests, &sha, "") {
        Ok(t) => t,
        Err(e) => {
            tracing::error!("notify_deploy_manual: {e} — unstructured note refused");
            return format!("REFUSED: {e}");
        }
    };

    notify_admins(bot, config, &text).await;
    tracing::info!("notify_deploy_manual: done");
    text
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn render_requires_concrete_sections() {
        let ch = vec!["src/api/share.rs: invite code from DB".to_string()];
        let te = vec!["POST /api/share/prepare -> 200 prepared_message_id".to_string()];
        assert!(render_deploy_text("новый деплой", &ch, &te, "abc1234", "").is_err());
        assert!(render_deploy_text("", &ch, &te, "abc1234", "").is_err());
        assert!(render_deploy_text("fix: x", &[], &te, "abc1234", "").is_err());
        assert!(render_deploy_text("fix: x", &ch, &[], "abc1234", "").is_err());
    }

    #[test]
    fn render_ok_has_both_sections() {
        let t = render_deploy_text(
            "fix: invite cards",
            &["src/api/share.rs: code from DB".to_string()],
            &["POST /api/share/prepare -> 200".to_string()],
            "abc1234",
            "me",
        )
        .unwrap();
        assert!(t.contains("Что изменено:"));
        assert!(t.contains("Что тестировать:"));
        assert!(t.contains("src/api/share.rs"));
        assert!(t.contains("abc1234"));
    }

    #[test]
    fn parse_markers_split_sections() {
        let (s, c, t) =
            parse_structured_deploy_text("Subj\nЧто изменено:\n- a\nЧто тестировать:\n- b\n");
        assert_eq!(s, "Subj");
        assert_eq!(c, vec!["a".to_string()]);
        assert_eq!(t, vec!["b".to_string()]);
    }

    #[test]
    fn marker_key_depends_on_content_not_stamp() {
        let a = deploy_marker_key("s", &["x".into()], &["y".into()]);
        let b = deploy_marker_key("s", &["x".into()], &["y".into()]);
        let c = deploy_marker_key("s2", &["x".into()], &["y".into()]);
        assert_eq!(a, b);
        assert_ne!(a, c);
    }

    #[test]
    fn split_list_semicolon_and_newline() {
        assert_eq!(
            split_deploy_list("a; b\n- c"),
            vec!["a".to_string(), "b".to_string(), "c".to_string()]
        );
    }
}

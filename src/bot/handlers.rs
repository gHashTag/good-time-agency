// Bin-vs-lib asymmetry: see src/ai.rs's note.

use std::sync::Arc;
use teloxide::{prelude::*, types::InlineKeyboardMarkup};

use crate::bot::commands::build_app_url;
// Cycle #76: button helpers consolidated to bot/mod.rs.
// Cycle #129: AI_RATE_LIMIT static replaced with `ai_rate_limit_allow`
// helper backed by the shared SyncSlidingWindowStore primitive.
use crate::bot::{ai_rate_limit_allow, url_btn, web_app_btn};
use crate::util::html_escape;
use crate::{config::Config, db::Database, locales::*};

fn should_ignore_message(text: &str) -> bool {
    text.starts_with('/') || text.starts_with(['🎁', '🍷', '😜', '🧠', '🌐', '⚙', '🛒'])
}

/// In a group, does this message address the bot?
///
/// Two ways a group message can name the bot: an `@username` mention, or a
/// reply to one of its messages. Without this, turning privacy mode off in
/// BotFather (which the owner needs for group chat) would bill one paid AI
/// call per group message — every "привет" from a hundred members. With it,
/// the bot answers when spoken to and stays quiet otherwise. Commands never
/// reach this function; they are handled by the command branch.
pub(crate) fn group_message_addresses_bot(
    text: &str,
    replied_to_username: Option<&str>,
    bot_username: &str,
) -> bool {
    let mention = format!("@{}", bot_username.to_lowercase());
    let lowered = text.to_lowercase();
    if lowered.contains(&mention) {
        return true;
    }
    replied_to_username
        .map(|u| u.eq_ignore_ascii_case(bot_username))
        .unwrap_or(false)
}

fn is_web_app_data_too_large(len: usize, max: usize) -> bool {
    len > max
}

pub(crate) async fn handle_text(
    bot: Bot,
    msg: Message,
    db: Arc<Database>,
    config: Arc<Config>,
    ai_client: Arc<crate::ai::AiClient>,
) -> Result<(), teloxide::RequestError> {
    if let Some(u) = msg.from.as_ref() {
        crate::bot::remember_who(&db, u).await;
    }

    let text = match msg.text() {
        Some(t) => t.to_string(),
        None => return Ok(()),
    };

    // Cap length to prevent AI context-window abuse and API cost spikes
    let text = crate::util::truncate_string(&text, 1500);

    // Skip commands and emoji keyboard presses
    if should_ignore_message(&text) {
        return Ok(());
    }

    let is_group = matches!(msg.chat.kind, teloxide::types::ChatKind::Public(_));
    let user_id = msg.from.as_ref().map(|u| u.id.0 as i64).unwrap_or(0);

    // Blocked-user guard
    if db.is_user_blocked(user_id).await.unwrap_or(false) {
        return Ok(());
    }

    // Group chat: answer only when addressed. Otherwise a busy group turns
    // every message into a paid AI call (OWASP LLM10 denial-of-wallet).
    if is_group {
        let replied_to = msg
            .reply_to_message()
            .as_ref()
            .and_then(|m| m.from.as_ref())
            .and_then(|u| u.username.clone());
        if !group_message_addresses_bot(
            &text,
            replied_to.as_deref(),
            &config.bot_username,
        ) {
            return Ok(());
        }
    }

    let lang = detect_language(&text);
    let locale = get_locale(lang);

    // AI rate-limit: 1 request per 5 seconds per user (cycle #129).
    if !ai_rate_limit_allow(user_id) {
        tracing::warn!("AI rate limit hit for user_id={}", user_id);
        return Ok(());
    }

    let user = msg.from.as_ref();
    let name = user
        .and_then(|u| {
            if !u.first_name.is_empty() {
                Some(&u.first_name)
            } else {
                u.username.as_ref()
            }
        })
        .map(|s| s.as_str())
        .unwrap_or("friend");
    let ai_response = ai_client
        .ask_grok(&text, name, &locale.lang_instruction)
        .await;

    if let Some(response) = ai_response {
        let safe = html_escape(&response);
        if is_group {
            bot.send_message(msg.chat.id, safe)
                .parse_mode(teloxide::types::ParseMode::Html)
                .reply_markup(InlineKeyboardMarkup::new(vec![vec![url_btn(
                    &format!("🛒 {}", locale.open_menu),
                    &format!("https://t.me/{}?start=channel", config.bot_username),
                )]]))
                .await?;
        } else {
            bot.send_message(msg.chat.id, safe)
                .parse_mode(teloxide::types::ParseMode::Html)
                .await?;
        }
    } else {
        let user_lang = db
            .get_user_lang(user_id)
            .await
            .unwrap_or_else(|| lang.to_string());
        let user_locale = get_locale(&user_lang);
        let base = &config.web_app_url;
        if is_group {
            bot.send_message(msg.chat.id, &user_locale.menu)
                .reply_markup(InlineKeyboardMarkup::new(vec![vec![url_btn(
                    &user_locale.open_menu,
                    &format!("https://t.me/{}?start=channel", config.bot_username),
                )]]))
                .await?;
        } else {
            bot.send_message(msg.chat.id, &user_locale.menu)
                .reply_markup(InlineKeyboardMarkup::new(vec![vec![web_app_btn(
                    &user_locale.open_menu,
                    &build_app_url(base, &user_lang, None),
                )]]))
                .await?;
        }
    }

    Ok(())
}

pub(crate) async fn handle_web_app_data(
    _bot: Bot,
    msg: Message,
    db: Arc<Database>,
    _config: Arc<Config>,
) -> Result<(), teloxide::RequestError> {
    let user_id = msg.from.as_ref().map(|u| u.id.0 as i64).unwrap_or(0);

    // Blocked-user guard
    if db.is_user_blocked(user_id).await.unwrap_or(false) {
        return Ok(());
    }

    if let Some(data) = msg.web_app_data() {
        if is_web_app_data_too_large(data.data.len(), 100_000) {
            tracing::warn!("web_app_data too large from user_id={}", user_id);
            return Ok(());
        }
        if let Ok(json) = serde_json::from_str::<serde_json::Value>(&data.data) {
            if json["type"] == "order" {
                // Cycle #77: legacy path. The Dioxus SPA submits orders
                // via `POST /api/orders` (which itself calls notify_admins
                // in src/api/orders.rs). `Telegram.WebApp.sendData()` is
                // not used by the current frontend (`grep -r sendData
                // src/ui/` is empty), so this branch is defensive coverage
                // for old WebApp clients. Calling notify_admins here would
                // produce duplicate admin pings for any client running
                // both paths simultaneously — keep the log line for
                // visibility and let the HTTP path own the notification.
                tracing::info!("📱 web_app_data order: {:?}", json["order"]["id"]);
            }
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::{group_message_addresses_bot, is_web_app_data_too_large, should_ignore_message};

    #[test]
    fn test_should_ignore_message_command() {
        assert!(should_ignore_message("/start"));
    }

    #[test]
    fn test_should_ignore_message_emoji() {
        assert!(should_ignore_message("🛒 Каталог"));
    }

    #[test]
    fn test_should_ignore_message_normal() {
        assert!(!should_ignore_message("Hello there"));
    }

    #[test]
    fn test_is_web_app_data_too_large_true() {
        assert!(is_web_app_data_too_large(100_001, 100_000));
    }

    #[test]
    fn test_is_web_app_data_too_large_false() {
        assert!(!is_web_app_data_too_large(100_000, 100_000));
    }

    #[test]
    fn group_message_with_mention_answers() {
        assert!(group_message_addresses_bot(
            "@GoodTimeAgency_bot какой завтра ивент?",
            None,
            "GoodTimeAgency_bot"
        ));
    }

    #[test]
    fn group_message_with_reply_to_bot_answers() {
        assert!(group_message_addresses_bot(
            "а на выходных?",
            Some("GoodTimeAgency_bot"),
            "GoodTimeAgency_bot"
        ));
    }

    #[test]
    fn group_message_without_addressing_stays_silent() {
        // The expensive case: 100 members, 100 "привет" — none of them may
        // cost an AI call.
        assert!(!group_message_addresses_bot(
            "привет всем",
            None,
            "GoodTimeAgency_bot"
        ));
        assert!(!group_message_addresses_bot(
            "привет",
            Some("some_other_user"),
            "GoodTimeAgency_bot"
        ));
    }

    #[test]
    fn group_mention_is_case_insensitive() {
        assert!(group_message_addresses_bot(
            "ЭЙ @goodtimeagency_bot",
            None,
            "GoodTimeAgency_bot"
        ));
    }
}

//! Pure rules shared by the profile-quest API and its acceptance tests.

/// A quest has exactly two participant-facing homes.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum QuestLifecycle {
    Active,
    Completed,
}

/// Normalise what a person types without making the secret surprising.
///
/// Case and accidental surrounding/repeated whitespace do not matter. We do
/// not transliterate or replace `ё`: those transformations can turn genuinely
/// different words into the same password.
pub fn normalize_code_word(value: &str) -> String {
    value
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
        .to_lowercase()
}

/// Decide whether a quest belongs in the active list, the memory archive, or
/// nowhere. Completion wins over publication: switching a quest off must not
/// erase it from somebody's history.
pub fn classify_quest(
    is_published: bool,
    total_stages: usize,
    completed_stages: usize,
) -> Option<QuestLifecycle> {
    if total_stages == 0 {
        return None;
    }
    if completed_stages >= total_stages {
        Some(QuestLifecycle::Completed)
    } else if is_published {
        Some(QuestLifecycle::Active)
    } else {
        None
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn normalize_code_word_cases_and_whitespace() {
        assert_eq!(normalize_code_word("  Садовые   гномы "), "садовые гномы");
        assert_eq!(normalize_code_word("GARDEN\tGNOME"), "garden gnome");
        // `ё` is not transliterated: distinct words stay distinct.
        assert_ne!(
            normalize_code_word("ёмкость"),
            normalize_code_word("емкость")
        );
        assert_eq!(normalize_code_word(""), "");
    }

    #[test]
    fn classify_quest_lifecycle() {
        // Zero stages = not a quest at all.
        assert_eq!(classify_quest(true, 0, 0), None);
        // Completion wins over publication.
        assert_eq!(classify_quest(false, 3, 3), Some(QuestLifecycle::Completed));
        assert_eq!(classify_quest(true, 3, 2), Some(QuestLifecycle::Active));
        // Unpublished and unfinished = nowhere.
        assert_eq!(classify_quest(false, 3, 2), None);
    }
}

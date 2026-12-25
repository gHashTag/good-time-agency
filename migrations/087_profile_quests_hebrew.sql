-- Hebrew translations for profile quests (owner order 2026-12-17).
-- Mirrors the existing *_en columns exactly: nullable text, English fallback
-- stays the default for every other non-Russian language.
-- Hebrew wins when UI is Hebrew, else EN fallback, else RU.

ALTER TABLE profile_quests ADD COLUMN IF NOT EXISTS title_he       TEXT NOT NULL DEFAULT '';
ALTER TABLE profile_quests ADD COLUMN IF NOT EXISTS description_he TEXT NOT NULL DEFAULT '';

ALTER TABLE profile_quest_stages ADD COLUMN IF NOT EXISTS title_he TEXT NOT NULL DEFAULT '';
ALTER TABLE profile_quest_stages ADD COLUMN IF NOT EXISTS body_he  TEXT NOT NULL DEFAULT '';

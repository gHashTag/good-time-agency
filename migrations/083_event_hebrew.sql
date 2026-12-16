-- Hebrew titles/descriptions for events (owner order 2026-12-16, Tim):
-- the admin form could only set ru/en, so Hebrew-speaking users saw English.
-- Mirrors the existing *_en columns exactly: nullable text, English fallback
-- stays the default for every other non-Russian language.
ALTER TABLE events ADD COLUMN IF NOT EXISTS title_he       VARCHAR(200);
ALTER TABLE events ADD COLUMN IF NOT EXISTS description_he TEXT;

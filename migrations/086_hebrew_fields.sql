-- Hebrew translations for all catalog tables.
-- Mirrors the existing *_en columns exactly: nullable text, English fallback
-- stays the default for every other non-Russian language.
-- Hebrew wins when UI is Hebrew, else EN fallback, else RU.

-- ── strains ─────────────────────────────────────────────────────────
ALTER TABLE strains ADD COLUMN IF NOT EXISTS name_he           TEXT;
ALTER TABLE strains ADD COLUMN IF NOT EXISTS description_he    TEXT;
ALTER TABLE strains ADD COLUMN IF NOT EXISTS effect_he         TEXT;
ALTER TABLE strains ADD COLUMN IF NOT EXISTS flavor_profile_he TEXT;

-- ── accessories ─────────────────────────────────────────────────────
ALTER TABLE accessories ADD COLUMN IF NOT EXISTS name_he       TEXT;
ALTER TABLE accessories ADD COLUMN IF NOT EXISTS description_he TEXT;
ALTER TABLE accessories ADD COLUMN IF NOT EXISTS category_he   TEXT;

-- ── accessory_sets ──────────────────────────────────────────────────
ALTER TABLE accessory_sets ADD COLUMN IF NOT EXISTS name_he       TEXT;
ALTER TABLE accessory_sets ADD COLUMN IF NOT EXISTS description_he TEXT;

-- ── tea_products ────────────────────────────────────────────────────
ALTER TABLE tea_products ADD COLUMN IF NOT EXISTS name_he        TEXT;
ALTER TABLE tea_products ADD COLUMN IF NOT EXISTS description_he TEXT;
ALTER TABLE tea_products ADD COLUMN IF NOT EXISTS subcategory_he TEXT;

-- ── tea_sets ────────────────────────────────────────────────────────
ALTER TABLE tea_sets ADD COLUMN IF NOT EXISTS name_he        TEXT;
ALTER TABLE tea_sets ADD COLUMN IF NOT EXISTS description_he TEXT;

-- ── sets (general set table) ────────────────────────────────────────
ALTER TABLE sets ADD COLUMN IF NOT EXISTS name_he        TEXT;
ALTER TABLE sets ADD COLUMN IF NOT EXISTS description_he TEXT;

-- 085_tours.sql: Good Time Agency — island tours catalogue.
-- Public catalogue with bilingual titles/descriptions, admin CRUD.
-- Slugs derive from tour_package_title() in src/bot/commands.rs; keep
-- `src/ui/screens/tours_screen.rs` PACKAGES slugs in sync via the
-- `tour_slugs_match_the_miniapp` test.

CREATE TABLE IF NOT EXISTS tours (
    id          VARCHAR(36) PRIMARY KEY DEFAULT gen_random_uuid(),
    slug        VARCHAR(100) NOT NULL UNIQUE,
    title       VARCHAR(200) NOT NULL,
    title_en    VARCHAR(200),
    title_he    VARCHAR(200),
    description TEXT NOT NULL,
    description_en TEXT,
    description_he TEXT,
    duration    INTEGER NOT NULL DEFAULT 5,
    price       NUMERIC(10,2),
    image_url   TEXT,
    photos      JSONB NOT NULL DEFAULT '[]',
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

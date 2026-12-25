-- Quest gallery: add optional video URL alongside image/photos so quest cards and detail screens can show video content.
ALTER TABLE quests ADD COLUMN IF NOT EXISTS video_url TEXT;

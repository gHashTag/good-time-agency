-- Event gallery media: add optional video URL alongside photo URL so the event gallery can show both photos and video.
ALTER TABLE event_photos ADD COLUMN IF NOT EXISTS video_url VARCHAR(2048);

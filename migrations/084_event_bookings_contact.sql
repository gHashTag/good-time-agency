-- Store a free-text contact for bookings made by users without a @username.
-- The manager needs a way to reach customers who have no Telegram handle.
-- Captured in the booking UI (contact input shown only when username is None)
-- and snapshotted onto the booking row so the manager can message them later.
ALTER TABLE event_bookings
    ADD COLUMN IF NOT EXISTS contact TEXT;

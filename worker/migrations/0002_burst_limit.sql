-- The short burst limit (spec §8, requirement 3).
--
-- Separate from daily_usage because it is a different question with a different
-- lifetime: "how many in the last minute", not "how many today". Keeping them
-- apart means the per-minute rows can be deleted aggressively without touching
-- the daily count.
--
-- Same rule as the other table: a salted hash, a time bucket and a count. No
-- message text, and no column may ever be added for any.

CREATE TABLE IF NOT EXISTS burst_usage (
  user_hash   TEXT    NOT NULL,
  minute      TEXT    NOT NULL,          -- yyyy-mm-ddThh:mm, UTC
  used        INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (user_hash, minute)
);

CREATE INDEX IF NOT EXISTS idx_burst_usage_minute ON burst_usage (minute);

-- Daily message counts, and nothing else.
--
-- Spec §8: the per-user limit is counted in D1 against a salted hash of the
-- user ID and the UTC date. There is no column for message text, and none may
-- ever be added here — the Worker stores no message text at all.
--
-- The hash means a leak of this table cannot be linked back to an account
-- without the salt, which lives in a Worker secret.

CREATE TABLE IF NOT EXISTS daily_usage (
  user_hash   TEXT    NOT NULL,
  utc_date    TEXT    NOT NULL,          -- yyyy-mm-dd, UTC
  used        INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (user_hash, utc_date)
);

-- The scheduled clean-up deletes by date, so that is the index it needs.
CREATE INDEX IF NOT EXISTS idx_daily_usage_date ON daily_usage (utc_date);

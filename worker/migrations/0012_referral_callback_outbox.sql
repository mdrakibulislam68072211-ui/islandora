-- Durable retry queue for referral callbacks after a referred user opens a box.
-- The outbox is written by the main API and delivered to the Referral API.
CREATE TABLE IF NOT EXISTS referral_callback_outbox (
  id TEXT PRIMARY KEY,
  referred_uid TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','delivered')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  next_attempt_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_error TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(referred_uid) REFERENCES users(firebase_uid)
);
CREATE INDEX IF NOT EXISTS idx_referral_callback_outbox_pending
ON referral_callback_outbox(status,next_attempt_at,created_at);

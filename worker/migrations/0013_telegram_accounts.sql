-- Telegram account linking table. Create ahead of Worker deployment so
-- account-link requests do not perform runtime DDL.
CREATE TABLE IF NOT EXISTS telegram_accounts (
  telegram_user_id TEXT PRIMARY KEY,
  firebase_uid TEXT NOT NULL UNIQUE,
  username TEXT,
  linked_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_seen_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(firebase_uid) REFERENCES users(firebase_uid)
);

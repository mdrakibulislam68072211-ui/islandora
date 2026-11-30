-- Production compatibility migration.
-- Rebuild legacy constrained tables while preserving all existing rows.

-- ad_settings in the original production schema did not permit spin_rewarded
-- or in_app_interstitial placements. Preserve settings and activity counters.
CREATE TABLE ad_settings_new (
  id TEXT PRIMARY KEY,
  provider TEXT NOT NULL CHECK (provider IN ('Adsterra','Monetag')),
  ad_type TEXT NOT NULL CHECK (ad_type IN ('direct_link','spin_rewarded','rewarded','in_app_interstitial')),
  name TEXT NOT NULL,
  enabled INTEGER NOT NULL DEFAULT 0 CHECK (enabled IN (0,1)),
  direct_link_url TEXT,
  placement_id TEXT,
  cooldown_hours INTEGER NOT NULL DEFAULT 24 CHECK (cooldown_hours >= 0),
  daily_limit INTEGER NOT NULL DEFAULT 1 CHECK (daily_limit >= 0),
  reward_coins INTEGER NOT NULL DEFAULT 0 CHECK (reward_coins >= 0),
  settings_json TEXT,
  updated_by TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(provider,ad_type),
  FOREIGN KEY(updated_by) REFERENCES admin_users(firebase_uid)
);
INSERT INTO ad_settings_new
SELECT id,provider,ad_type,name,enabled,direct_link_url,placement_id,cooldown_hours,daily_limit,reward_coins,settings_json,updated_by,created_at,updated_at
FROM ad_settings;

CREATE TABLE user_ad_activity_backup AS SELECT * FROM user_ad_activity;
DROP TABLE user_ad_activity;
DROP TABLE ad_settings;
ALTER TABLE ad_settings_new RENAME TO ad_settings;
CREATE INDEX IF NOT EXISTS idx_ad_settings_enabled ON ad_settings(enabled);

CREATE TABLE user_ad_activity (
  firebase_uid TEXT NOT NULL,
  ad_setting_id TEXT NOT NULL,
  day_key TEXT NOT NULL,
  opens_today INTEGER NOT NULL DEFAULT 0 CHECK (opens_today >= 0),
  last_opened_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY(firebase_uid,ad_setting_id),
  FOREIGN KEY(firebase_uid) REFERENCES users(firebase_uid),
  FOREIGN KEY(ad_setting_id) REFERENCES ad_settings(id)
);
INSERT INTO user_ad_activity
SELECT firebase_uid,ad_setting_id,day_key,opens_today,last_opened_at
FROM user_ad_activity_backup;
DROP TABLE user_ad_activity_backup;
CREATE INDEX IF NOT EXISTS idx_user_ad_activity_day
ON user_ad_activity(firebase_uid,day_key);

-- The Worker uses claimable/claiming/claimed for wallet reward claims.
-- The first production migration omitted those permitted states.
CREATE TABLE monetag_reward_events_new (
  ymid TEXT PRIMARY KEY,
  firebase_uid TEXT NOT NULL,
  reward_coins INTEGER NOT NULL CHECK (reward_coins >= 0),
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','claimable','claiming','claimed','credited','ignored')),
  event_type TEXT,
  reward_event_type TEXT,
  estimated_price TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  credited_at TEXT,
  purpose TEXT NOT NULL DEFAULT 'wallet',
  spin_attempt_id TEXT,
  FOREIGN KEY(firebase_uid) REFERENCES users(firebase_uid)
);
INSERT INTO monetag_reward_events_new
SELECT ymid,firebase_uid,reward_coins,status,event_type,reward_event_type,estimated_price,created_at,credited_at,purpose,spin_attempt_id
FROM monetag_reward_events;
DROP TABLE monetag_reward_events;
ALTER TABLE monetag_reward_events_new RENAME TO monetag_reward_events;
CREATE INDEX IF NOT EXISTS idx_monetag_reward_status_created
ON monetag_reward_events(status,created_at);
CREATE INDEX IF NOT EXISTS idx_monetag_reward_events_purpose
ON monetag_reward_events(purpose,status);

-- Add TRX as a withdrawal method without removing historical method values.
CREATE TABLE withdrawal_requests_new (
  id TEXT PRIMARY KEY,
  firebase_uid TEXT NOT NULL,
  amount INTEGER NOT NULL CHECK (amount >= 10000),
  payment_method TEXT NOT NULL
    CHECK (payment_method IN ('USDT','bKash','Nagad','Rocket','Payeer','TRX')),
  payment_details TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','approved','rejected')),
  admin_note TEXT,
  processed_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(firebase_uid) REFERENCES users(firebase_uid)
);
INSERT INTO withdrawal_requests_new
SELECT id,firebase_uid,amount,payment_method,payment_details,status,admin_note,processed_at,created_at
FROM withdrawal_requests;
DROP TABLE withdrawal_requests;
ALTER TABLE withdrawal_requests_new RENAME TO withdrawal_requests;
CREATE INDEX IF NOT EXISTS idx_withdrawals_user ON withdrawal_requests(firebase_uid,status);

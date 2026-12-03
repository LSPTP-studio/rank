-- 0007: staff-reviewed payout for randomized community lobby bounties
CREATE TABLE IF NOT EXISTS community_lobby_reward_claims (
 id TEXT PRIMARY KEY,
 lobby_id TEXT NOT NULL UNIQUE REFERENCES community_lobbies(id) ON DELETE CASCADE,
 winner_id TEXT NOT NULL REFERENCES users(id),
 submitted_by TEXT NOT NULL REFERENCES users(id),
 reward_points INTEGER NOT NULL CHECK(reward_points BETWEEN 1 AND 10000),
 status TEXT NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','APPROVED','REJECTED')),
 reviewed_by TEXT REFERENCES users(id),
 staff_note TEXT NOT NULL DEFAULT '',
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 reviewed_at TEXT
);
CREATE INDEX IF NOT EXISTS idx_community_lobby_reward_queue ON community_lobby_reward_claims(status,created_at);

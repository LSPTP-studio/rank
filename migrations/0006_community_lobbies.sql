-- 0006: cross-platform GASMP community lobbies
CREATE TABLE IF NOT EXISTS community_lobbies (
 id TEXT PRIMARY KEY,
 code TEXT NOT NULL UNIQUE,
 host_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 title TEXT NOT NULL,
 mode TEXT NOT NULL DEFAULT 'Classic',
 description TEXT NOT NULL DEFAULT '',
 max_players INTEGER NOT NULL DEFAULT 8 CHECK(max_players BETWEEN 2 AND 32),
 access TEXT NOT NULL DEFAULT 'PUBLIC' CHECK(access IN ('PUBLIC','PRIVATE')),
 reward_points INTEGER NOT NULL DEFAULT 50 CHECK(reward_points BETWEEN 1 AND 10000),
 status TEXT NOT NULL DEFAULT 'OPEN' CHECK(status IN ('OPEN','CLOSED')),
 revision INTEGER NOT NULL DEFAULT 1,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 closed_at TEXT
);
CREATE INDEX IF NOT EXISTS idx_community_lobbies_open ON community_lobbies(status,access,created_at);
CREATE TABLE IF NOT EXISTS community_lobby_members (
 lobby_id TEXT NOT NULL REFERENCES community_lobbies(id) ON DELETE CASCADE,
 user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 joined_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY(lobby_id,user_id)
);
CREATE INDEX IF NOT EXISTS idx_community_lobby_members_user ON community_lobby_members(user_id);
CREATE TABLE IF NOT EXISTS community_lobby_invites (
 lobby_id TEXT NOT NULL REFERENCES community_lobbies(id) ON DELETE CASCADE,
 user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 invited_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY(lobby_id,user_id)
);

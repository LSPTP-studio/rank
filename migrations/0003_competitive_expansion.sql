-- GASMP Arena competitive expansion (D1 migration 0003)
-- Applied to production on 2026-12-02.

ALTER TABLE profiles ADD COLUMN region TEXT NOT NULL DEFAULT 'Asia';
ALTER TABLE profiles ADD COLUMN main_class TEXT NOT NULL DEFAULT 'Unspecified';
ALTER TABLE profiles ADD COLUMN player_tag TEXT;
ALTER TABLE profiles ADD COLUMN server_name TEXT NOT NULL DEFAULT 'GASMP';
ALTER TABLE users ADD COLUMN mmr INTEGER NOT NULL DEFAULT 1000;
ALTER TABLE season_history ADD COLUMN final_mmr INTEGER NOT NULL DEFAULT 1000;
ALTER TABLE user_settings ADD COLUMN contrast_mode TEXT NOT NULL DEFAULT 'normal';

ALTER TABLE match_results ADD COLUMN winner_class TEXT;
ALTER TABLE match_results ADD COLUMN loser_class TEXT;
ALTER TABLE match_results ADD COLUMN weapon TEXT;
ALTER TABLE match_results ADD COLUMN winner_accuracy REAL;
ALTER TABLE match_results ADD COLUMN loser_accuracy REAL;
ALTER TABLE match_results ADD COLUMN winner_objective REAL;
ALTER TABLE match_results ADD COLUMN loser_objective REAL;

CREATE TABLE IF NOT EXISTS rank_events (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 season_id TEXT, tier_id INTEGER, stars_delta INTEGER NOT NULL, stars_after INTEGER NOT NULL,
 points_delta INTEGER NOT NULL DEFAULT 0, reason TEXT NOT NULL,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
ALTER TABLE rank_events ADD COLUMN mmr_after INTEGER NOT NULL DEFAULT 1000;
CREATE INDEX IF NOT EXISTS idx_rank_events_user ON rank_events(user_id,created_at);

CREATE TABLE IF NOT EXISTS lfg_posts (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 region TEXT NOT NULL, mode TEXT NOT NULL, required_rank TEXT NOT NULL, role TEXT NOT NULL,
 description TEXT NOT NULL DEFAULT '', status TEXT NOT NULL DEFAULT 'OPEN',
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_lfg_open ON lfg_posts(status,created_at);

CREATE TABLE IF NOT EXISTS clans (
 id TEXT PRIMARY KEY, name TEXT NOT NULL UNIQUE COLLATE NOCASE,
 tag TEXT NOT NULL UNIQUE COLLATE NOCASE, owner_id TEXT NOT NULL REFERENCES users(id),
 description TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS clan_members (
 clan_id TEXT NOT NULL REFERENCES clans(id) ON DELETE CASCADE,
 user_id TEXT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
 role TEXT NOT NULL DEFAULT 'member', joined_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY(clan_id,user_id)
);
CREATE INDEX IF NOT EXISTS idx_clan_members_clan ON clan_members(clan_id);

CREATE TABLE IF NOT EXISTS patch_notes (
 id TEXT PRIMARY KEY, title TEXT NOT NULL, version TEXT NOT NULL, body TEXT NOT NULL,
 author_id TEXT REFERENCES users(id), published INTEGER NOT NULL DEFAULT 1,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS creator_profiles (
 user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 platform TEXT NOT NULL, channel_url TEXT NOT NULL, verified INTEGER NOT NULL DEFAULT 0,
 description TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS rank_products (
 id TEXT PRIMARY KEY, code TEXT NOT NULL UNIQUE, name TEXT NOT NULL,
 price_cents INTEGER NOT NULL CHECK(price_cents>=0), currency TEXT NOT NULL DEFAULT 'USD',
 perks_json TEXT NOT NULL DEFAULT '[]', active INTEGER NOT NULL DEFAULT 1,
 limited_until TEXT, preview_url TEXT
);
CREATE TABLE IF NOT EXISTS rank_orders (
 id TEXT PRIMARY KEY, buyer_id TEXT NOT NULL REFERENCES users(id),
 product_id TEXT NOT NULL REFERENCES rank_products(id), target_ign TEXT NOT NULL,
 gift_username TEXT, status TEXT NOT NULL DEFAULT 'pending', provider TEXT,
 provider_reference TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS rank_promo_events (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id),
 from_tier TEXT NOT NULL, to_tier TEXT NOT NULL,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS stream_tokens (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL UNIQUE REFERENCES users(id),
 token_hash TEXT NOT NULL UNIQUE, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS profile_comments (
 id TEXT PRIMARY KEY, profile_user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 author_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 body TEXT NOT NULL CHECK(length(body) BETWEEN 1 AND 500),
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

UPDATE rank_tiers SET divisions=1, stars_per_division=5;
UPDATE player_ranks SET division=1, stars=MIN(stars,4);

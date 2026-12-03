-- Developer identity is stored separately because the legacy users.role CHECK list predates the developer role.
-- The users row remains admin for legacy schema compatibility; authenticated /api/me responses expose developer.
CREATE TABLE IF NOT EXISTS developer_accounts (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  granted_by TEXT REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_developer_accounts_granted_by ON developer_accounts(granted_by);
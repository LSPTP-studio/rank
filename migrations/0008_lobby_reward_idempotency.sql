-- 0008: prevent duplicate community-lobby reward payouts
CREATE UNIQUE INDEX IF NOT EXISTS idx_points_ledger_lobby_once
ON points_ledger(reference_id)
WHERE reference_type='community_lobby';

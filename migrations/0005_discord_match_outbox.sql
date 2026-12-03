-- 0005: reliable website-to-Discord match notifications
CREATE TABLE IF NOT EXISTS discord_outbox (
 id TEXT PRIMARY KEY,
 event_type TEXT NOT NULL,
 reference_id TEXT NOT NULL,
 payload_json TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','PROCESSING','SENT','FAILED')),
 attempts INTEGER NOT NULL DEFAULT 0,
 claimed_at TEXT,
 delivered_at TEXT,
 discord_channel_id TEXT,
 discord_message_id TEXT,
 last_error TEXT,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE(event_type, reference_id)
);
CREATE INDEX IF NOT EXISTS idx_discord_outbox_pending ON discord_outbox(status, created_at);

-- Backfill recent active rooms created before the bridge was installed.
INSERT OR IGNORE INTO discord_outbox(id,event_type,reference_id,payload_json)
SELECT lower(hex(randomblob(16))), 'MATCH_CREATED', m.id,
 json_object(
  'match_id',m.id,'code',m.code,'mode',m.mode,'format',m.format,'status',m.status,
  'creator',creator.username,'opponent',opponent.username,'created_at',m.created_at,
  'url','https://rank-gasmp.pages.dev/'
 )
FROM match_rooms m
JOIN users creator ON creator.id=m.created_by
JOIN users opponent ON opponent.id=m.opponent_id
WHERE m.status IN ('STAFF_PINGED','ACCEPTED','IN_PROGRESS','UNDER_REVIEW')
 AND m.created_at >= datetime('now','-30 days')
 AND NOT EXISTS (
  SELECT 1 FROM discord_outbox o
  WHERE o.event_type='MATCH_CREATED' AND o.reference_id=m.id
 );

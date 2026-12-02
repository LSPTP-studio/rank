-- GASMP Arena feature expansion
-- Apply once to the rank-gasmp D1 database.

CREATE TABLE IF NOT EXISTS direct_messages (
  id TEXT PRIMARY KEY,
  sender_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  recipient_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  body TEXT NOT NULL CHECK(length(body) BETWEEN 1 AND 2000),
  read_at TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CHECK(sender_id <> recipient_id)
);

CREATE INDEX IF NOT EXISTS idx_dm_pair_created
  ON direct_messages(sender_id, recipient_id, created_at);

CREATE INDEX IF NOT EXISTS idx_dm_recipient_unread
  ON direct_messages(recipient_id, read_at, created_at);

CREATE UNIQUE INDEX IF NOT EXISTS idx_single_active_season
  ON seasons(status) WHERE status='ACTIVE';

UPDATE rank_tiers SET divisions=5 WHERE code='ROOKIE';

CREATE TRIGGER IF NOT EXISTS shop_order_validate
BEFORE INSERT ON shop_orders
BEGIN
  SELECT CASE WHEN NOT EXISTS (
    SELECT 1
    FROM shop_items i
    JOIN users u ON u.id=NEW.user_id
    JOIN wallets w ON w.user_id=u.id
    WHERE i.id=NEW.item_id
      AND i.active=1
      AND (i.stock IS NULL OR i.stock>=NEW.quantity)
      AND u.points>=NEW.total_points
      AND w.balance>=NEW.total_points
      AND NEW.quantity>0
      AND NEW.total_points=i.price_points*NEW.quantity
  ) THEN RAISE(ABORT,'SHOP_ORDER_INVALID_OR_INSUFFICIENT_POINTS') END;
END;

CREATE TRIGGER IF NOT EXISTS shop_order_debit
AFTER INSERT ON shop_orders
BEGIN
  UPDATE users
    SET points=points-NEW.total_points, updated_at=CURRENT_TIMESTAMP
    WHERE id=NEW.user_id;
  UPDATE wallets
    SET balance=balance-NEW.total_points, updated_at=CURRENT_TIMESTAMP
    WHERE user_id=NEW.user_id;
  UPDATE shop_items
    SET stock=CASE WHEN stock IS NULL THEN NULL ELSE stock-NEW.quantity END
    WHERE id=NEW.item_id;
  INSERT INTO points_ledger(id,user_id,amount,balance_after,reason,reference_type,reference_id)
    SELECT lower(hex(randomblob(16))),NEW.user_id,-NEW.total_points,balance,
      'SHOP_PURCHASE','SHOP_ORDER',NEW.id
    FROM wallets WHERE user_id=NEW.user_id;
  INSERT INTO staff_notifications(id,type,reference_id,title,body)
    VALUES(lower(hex(randomblob(16))),'SHOP_ORDER',NEW.id,'New shop order',
      'A player placed an order that needs staff handling.');
END;

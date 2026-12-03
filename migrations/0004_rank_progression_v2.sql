-- GASMP Arena rank progression v2.
-- Existing users, profiles, matches, points, MMR and sessions are retained.
ALTER TABLE users ADD COLUMN career_stars INTEGER NOT NULL DEFAULT 0;
-- Reserve sort order 0 for the new Unranked starting tier.
UPDATE rank_tiers SET sort_order=-sort_order;
UPDATE rank_tiers SET sort_order=-sort_order;

INSERT INTO rank_tiers(code,label,sort_order,divisions,stars_per_division,badge_color)
VALUES('UNRANKED','Unranked',0,1,10,'#64748b');

-- These are the additional stars needed within each tier.
-- Cumulative career milestones: 10, 50, 120, 220, 350, 520,
-- 750, 1050, 1450, 2000.
UPDATE rank_tiers SET stars_per_division=CASE code
  WHEN 'UNRANKED' THEN 10
  WHEN 'ROOKIE' THEN 40
  WHEN 'BRONZE' THEN 70
  WHEN 'SILVER' THEN 100
  WHEN 'GOLD' THEN 130
  WHEN 'PLATINUM' THEN 170
  WHEN 'DIAMOND' THEN 230
  WHEN 'MASTER' THEN 300
  WHEN 'GRANDMASTER' THEN 400
  WHEN 'CHAMPION' THEN 550
  WHEN 'LEGEND' THEN 999999
  ELSE stars_per_division END,
  divisions=1;

-- Existing zero-star Rookie accounts enter the new 0-star Unranked tier.
-- Accounts with earned Rookie stars keep their tier and progress.
UPDATE player_ranks
SET tier_id=(SELECT id FROM rank_tiers WHERE code='UNRANKED'),
    division=1,stars=0,updated_at=CURRENT_TIMESTAMP
WHERE tier_id=(SELECT id FROM rank_tiers WHERE code='ROOKIE') AND stars=0;

-- Backfill lifetime stars from each player's current tier and progress.
UPDATE users
SET career_stars=
  COALESCE((
    SELECT SUM(t2.stars_per_division)
    FROM player_ranks pr
    JOIN rank_tiers t ON t.id=pr.tier_id
    JOIN rank_tiers t2 ON t2.sort_order<t.sort_order
    WHERE pr.user_id=users.id
  ),0)
  + COALESCE((SELECT pr.stars FROM player_ranks pr WHERE pr.user_id=users.id),0);

# GASMP Arena

Dedicated Cloudflare Pages application for the GASMP competitive PvP community.

## Production deployment

- Project: `rank-gasmp`
- Production URL: https://a153350f.rank-gasmp.pages.dev
- Latest verified deployment: https://a153350f.rank-gasmp.pages.dev
- Source: https://github.com/LSPTP-studio/rank
- D1 binding: `DB` → `rank-gasmp-db`

## Latest competitive expansion

- Star-based rank progression: all ten tiers use five stars per promotion; divisions are removed from the player-facing UI and API.
- Global, regional and server-filtered leaderboards; MMR; rank distribution; promotion ticker; archived season standings.
- Player search by username, display name, player tag, Minecraft name or ID; public player cards; match history, win rate, K/D, progression graph, class picks and performance radar.
- Live lobby lookup, player comparison and friend synergy stats.
- LFG board, clan creation/joining and win-based clan rankings.
- Mode, class and weapon meta; staff-published patch notes; verified creator directory.
- Premium rank catalogue, comparison matrix, perk previews, limited-offer countdowns, gift orders and staff fulfilment queue. Payment provider and automatic in-game delivery are not configured yet.
- Browser-source stream overlay URLs and a Discord.js slash-command bot source under `integrations/discord-bot/`.
- Shareable PNG stat cards generated in the browser.

## Database migration

- New D1 migration: `migrations/0002_arena_social_shop_settings.sql`. It creates direct-message storage, shop purchase safety triggers, the single-active-season index and the five-division Rookie tier. The migration has already been applied to the production D1 database.

## Implemented

- Responsive premium dark Arena UI with custom background, navigation, buttons, account header, profile avatars and light/dark/system appearance settings.
- Per-user accent settings: violet, blue, cyan, red, green, orange and rainbow; optional synthesized interface click sounds.
- Email/username sign-in and account creation using PBKDF2-SHA-256 password hashing, per-user salts, hashed session tokens and secure HttpOnly cookies.
- Player setup with Minecraft IGN, private age range and optional gender.
- Editable player profiles, avatar upload (PNG/JPG/WebP, 120 KB cap), bio and staff-reviewed Discord changes.
- Competitive rank ladder with five stars per tier; divisions are internal legacy fields and are not exposed to players.
- Seasonal progression with season history. When the active season reaches its end date, the next rank request starts a new 90-day season and drops each player's placement by 3–6 tiers while clearing stars.
- PvP rooms, participant-only result submissions, staff verification, rank stars and points awards.
- Leaderboard, community posts, likes, reports, notifications and friend requests.
- Friend-only direct messaging with block checks and read tracking.
- Points shop with stock and balance validation enforced by database triggers, order history, staff approval/rejection/refunds and fulfilment tracking.
- Staff queues for match results, account changes, reports and shop orders; staff can create shop catalogue items.
- Owner/admin season rollover control.

## External setup still required

- **R2 is not enabled on the Cloudflare account yet.** Cloudflare returned error 10042 when checking R2 because the service has not been enabled on the account. Enable R2 in the Cloudflare Dashboard, then bind a bucket as `MEDIA`. Instagram-style image/video post uploads and scalable avatar storage depend on that bucket. Existing profile avatars continue to use the limited D1 data-URL path.
- Email verification and password recovery require an email delivery provider and its secret. Email/password sign-in works without that integration.
- Promote the first trusted account to `owner` through a secured D1 admin workflow before staff catalogue and moderation tools can be used. Public registration must never grant staff roles.
- Cloudflare Pages Git auto-deploy was previously unavailable due to a Cloudflare Git integration error; deployments can be uploaded directly.
- Test account creation, login, friend requests, messaging, shop purchases and staff fulfilment using non-sensitive test accounts before opening registration widely.

## Security and operations

- Never commit credentials, API tokens or user passwords.
- Shop purchases are guarded by database triggers that reject insufficient balance, unavailable stock and invalid totals; successful orders debit both the points balance and wallet, write a ledger entry and notify staff.
- Match results are not awarded until staff approval.
- Season rollover stores each player's final placement before resetting their tier and stars.
- Continue reviewing rate limits, anti-abuse controls, moderation, evidence retention and audit logging before public launch.

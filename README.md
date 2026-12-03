# GASMP Arena

Dedicated Cloudflare Pages application for the GASMP competitive PvP community.

## Production deployment

- Project: `rank-gasmp`
- Production URL: https://cf8e68b4.rank-gasmp.pages.dev
- Latest verified deployment: https://a153350f.rank-gasmp.pages.dev
- Source: https://github.com/LSPTP-studio/rank
- D1 binding: `DB` → `rank-gasmp-db`

## Latest competitive expansion

- Escalating rank progression: Unranked → Rookie → Bronze → Silver → Gold → Platinum → Diamond → Master → Grandmaster → Champion → Legend. Cumulative promotion milestones: 10, 50, 120, 220, 350, 520, 750, 1,050, 1,450 and 2,000 stars.
- Global, regional and server-filtered leaderboards; MMR; rank distribution; promotion ticker; archived season standings.
- Player search by username, display name, player tag, Minecraft name or ID; public player cards; match history, win rate, K/D, progression graph, class picks and performance radar.
- Live lobby lookup, player comparison and friend synergy stats.
- LFG board, clan creation/joining and win-based clan rankings.
- Mode, class and weapon meta; staff-published patch notes; verified creator directory.
- Premium rank catalogue, comparison matrix, perk previews, limited-offer countdowns, gift orders and staff fulfilment queue. Payment provider and automatic in-game delivery are not configured yet.
- Browser-source stream overlay URLs and a Discord.js slash-command bot source under `integrations/discord-bot/`.
- Shareable PNG stat cards generated in the browser.

## Community match lobbies

- The Matches page now includes multi-player public and invite-only community lobbies, separate from ranked 1v1 rooms.
- Hosts choose a 2–32 player capacity, mode, description, visibility and registered GASMP usernames for private invites.
- Each lobby rolls a random points bounty from 25, 50, 75, 100 or 150 GASMP points at creation. The bounty is displayed as pending staff verification; creating or joining a lobby never grants points or ranked stars automatically.
- Members can join, leave, and view the current roster. Hosts and staff can close a lobby. Private lobbies are visible only to the host and invited accounts.
- Website lobbies are queued to Discord through the authenticated D1 outbox. Discord cards expose Join, Leave and Close buttons; Discord actions verify the website account's saved Discord identity and are revalidated against the same D1 invite/capacity rules.
- Migration: `migrations/0006_community_lobbies.sql`.

## Community match lobbies and rewards

- The Matches page supports public and invite-only community lobbies, separate from ranked 1v1 rooms.
- Hosts choose a 2–32 player capacity, mode, description, visibility, and invited registered GASMP usernames for private lobbies.
- Each lobby rolls a random bounty from 25, 50, 75, 100, or 150 GASMP points. Joining never pays automatically.
- The host submits a winner only after at least two members have joined. The lobby closes and the bounty enters the staff review queue.
- Staff approval credits the winner's GASMP points and wallet ledger. Rejection awards nothing. A unique ledger index prevents duplicate payouts.
- Discord lobby embeds mirror rosters and status, with Join, Leave, Submit winner, and Close controls. Discord actions validate website username and saved Discord identity against the same D1 access/capacity rules.
- Applied migrations: `0006_community_lobbies.sql`, `0007_lobby_reward_review.sql`, and `0008_lobby_reward_idempotency.sql`.

## Discord match delivery

- Website-created ranked rooms are queued in D1 and delivered to the configured Discord matches channel by the always-on Python bot using an authenticated, retryable outbox.
- Recent active match rooms are backfilled when the outbox migration is applied; duplicate deliveries are guarded by the event ID.
- Configure the Pages secret `DISCORD_SYNC_SECRET` and matching bot-side sync secret. The bot must be online and able to send embeds in the configured match channel.

## Database migration

- `migrations/0004_rank_progression_v2.sql` adds lifetime career stars and the Unranked tier, then updates promotion requirements without deleting users, profiles, sessions or match history. Applied to production D1.

## Implemented

- Responsive premium dark Arena UI with custom background, navigation, buttons, account header, profile avatars, podium-style top-three leaderboard and compact player rows, plus light/dark/system appearance settings.
- Per-user accent settings: violet, blue, cyan, red, green, orange and rainbow; optional synthesized interface click sounds.
- Email/username sign-in and account creation using PBKDF2-SHA-256 password hashing, per-user salts, hashed session tokens and secure HttpOnly cookies.
- Player setup with Minecraft IGN, private age range and optional gender.
- Editable player profiles, browser-side image resizing/compression for PNG/JPG/WebP avatars (up to 8 MB input, compressed to a safe data-URL size), bio and staff-reviewed Discord changes.
- Competitive rank ladder with cumulative star milestones and per-tier progress; divisions remain internal legacy fields and are not exposed to players.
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

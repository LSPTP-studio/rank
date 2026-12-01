# GASMP Arena

Dedicated Cloudflare Pages application for the GASMP competitive PvP community.

## Production deployment

- Project: `rank-gasmp`
- Pages URL: https://rank-gasmp.pages.dev
- Latest verified deployment: https://55134f21.rank-gasmp.pages.dev
- Source: https://github.com/LSPTP-studio/rank
- D1 database binding: `DB` → `rank-gasmp-db`

## Current implementation

- Responsive competitive arena UI with a dedicated sign-in / create-account first screen, account setup wizard, player dashboard, competitive ladder, leaderboard, match rooms, community feed, profile editor and staff review view.
- Email/username + password registration and login using PBKDF2-SHA-256 password derivation, hashed opaque session tokens and HttpOnly/Secure/SameSite cookies. Registration and first login route users through player setup for Minecraft IGN, age range, optional gender and Discord contact.
- D1-backed player profiles, rank ladder, seasons, wallets, points ledger, match rooms, match participants, match results, social posts, reactions, comments, friendships, reports, notifications and staff queues.
- Match rooms require a named opponent and notify staff automatically.
- Only match participants can submit results. Staff must approve before rank stars and points are awarded.
- Points awards update the wallet and ledger balance.
- Staff APIs include match review, Discord change-request review, report resolution and owner-only role changes.

## Setup still required

- Profile pictures currently use small data-URL uploads stored in D1 (120 KB limit). Move them to Cloudflare R2 before scaling or enabling image/video media uploads.
- Configure an email delivery provider before enabling email verification and password reset.
- Promote the first trusted account to `owner` through the secured D1 admin workflow before staff can use the staff dashboard. Do not make public registration auto-promote to owner.
- The current Pages deployment is uploaded directly. Git-based auto-deploy connection could not be completed because Cloudflare reported an internal Pages Git installation error. Deployments can still be made directly from this repository.
- Configure a custom domain if desired.

## Security / operational notes

- Never commit credentials or API tokens.
- The current UI and API are an initial live implementation, not a completed production moderation, messaging, shop-fulfilment or media pipeline.
- Test with non-sensitive accounts before public launch. Review and extend rate limiting, anti-abuse controls, evidence handling, audit logging and data retention before opening registration widely.

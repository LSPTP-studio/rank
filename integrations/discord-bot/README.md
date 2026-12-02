# GASMP Arena Discord bot

This folder contains a ready-to-run Discord.js v14 slash-command bot.

## Commands

- `/rank username` — shows tier, stars, record, points and region.
- `/leaderboard region` — shows the top ten globally or for a region.
- `/compare first second` — displays two player stat cards.

## Run it

1. Create a Discord application and bot in the Discord Developer Portal.
2. Invite the bot with the `bot` and `applications.commands` scopes.
3. Install Node.js 20 or later.
4. Run `npm install`.
5. Set environment variables:
   - `DISCORD_TOKEN` — bot token (keep secret).
   - `DISCORD_CLIENT_ID` — Discord application ID.
   - `GASMP_API_URL` — optional; defaults to `https://rank-gasmp.pages.dev`.
6. Run `npm start`.

The bot registers global slash commands at startup. Discord may take a short time to propagate global command updates.

## Hosting

Run the bot on an always-on Node.js host. Do not put the bot token in the website, a browser bundle, or a public repository. The bot uses the public read-only Arena endpoints:

- `GET /api/public/player?name=USERNAME`
- `GET /api/public/leaderboard?region=Asia`

No user passwords, session cookies, or private profile data are exposed to the bot.

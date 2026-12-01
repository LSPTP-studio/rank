# GASMP Rank Platform

A dedicated Cloudflare Pages + D1 application for GASMP competitive PvP ranks, player profiles, match rooms, community features, points and staff administration.

## Infrastructure
- Cloudflare Pages project: `rank-gasmp`
- D1 binding: `DB`
- D1 database: `rank-gasmp-db`
- R2 uploads: pending bucket provisioning (enable R2 in Cloudflare first)

## Deployment status
Source initialization is underway. This repository is not yet connected to Pages or deployed.

## Security
Never commit secrets, API tokens, email provider keys, or bootstrap credentials. Configure these as Cloudflare Pages environment variables/secrets.

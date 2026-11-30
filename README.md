# gfh-bot

A Discord bot for community governance: polls, removal votes, prediction markets, starboard, reaction roles and a full audit log. Swift 6, Vapor, Fluent, Redis, DiscordBM.

## Run on Railway

The project has three services: **Postgres**, **Redis** and **bot** (this repo, built from the `Dockerfile`).

Set these on the bot service:

| Variable | Value |
| --- | --- |
| `DISCORD_TOKEN` | Bot token from the Discord developer portal |
| `DATABASE_URL` | `${{Postgres.DATABASE_URL}}` |
| `REDIS_URL` | `${{Redis.REDIS_URL}}` |
| `DEV_GUILD_ID` | Optional. Registers commands to one server instantly instead of globally |

In the developer portal, enable the **Presence**, **Server Members** and **Message Content** intents. Invite the bot with the `bot` and `applications.commands` scopes and the Administrator permission, or at least Manage Roles, Manage Threads, Create Posts, Send Messages, Embed Links, Attach Files and Read Message History.

Migrations run on boot.

## Develop

```bash
docker run --rm -v "$PWD":/src -v gfh-bot-swiftpm:/root/.cache -w /src swift:6.2-noble swift build --build-tests
docker run --rm -v "$PWD":/src -v gfh-bot-swiftpm:/root/.cache -w /src swift:6.2-noble swift test
```

See `AGENTS.md` for code conventions.

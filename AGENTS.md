# gfh-bot

Discord bot in Swift 6 on Vapor, Fluent (Postgres), Redis and DiscordBM. Deployed on Railway.

## Rules

- Fluent only. No raw SQL, no `SQLDatabase`, no `.sql(raw:)`.
- Small files. One model, migration, command group or view per file; split anything past ~250 lines.
- UI copy is as short as possible: one or two words for labels and buttons, terse confirmations.
- No comments that restate the code.
- All bot messages use Components V2 through `UI` (Sources/App/Core/UI) and `InteractionContext`.
- Each feature lives in `Sources/App/Features/<Name>/`, exposes one `Feature` value, and is listed in `Sources/App/Features.swift`.
- Custom IDs are `CustomID(prefix, action, args)`; the prefix is the feature's `prefix`.
- Time-based work runs in `Feature.tick`, which the scheduler calls every 20s on one instance; keep state in Postgres so a restart loses nothing.
- Short-lived wizard state goes in Redis through `bot.drafts`.
- Everything shares one module, so file and type names must be unique across features: prefix generic names (`StarConfigView`, `AuditSetupCommand`).
- Snowflakes are stored as `String`.
- Throw `UserError("...")` for anything the user should see; the router replies ephemerally.

## Build and test

```bash
docker run --rm -v "$PWD":/src -v gfh-bot-swiftpm:/root/.cache -w /src swift:6.2-noble swift build --build-tests
docker run --rm -v "$PWD":/src -v gfh-bot-swiftpm:/root/.cache -w /src swift:6.2-noble swift test
```

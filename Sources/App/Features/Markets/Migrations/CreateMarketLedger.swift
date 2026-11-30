import Fluent

struct CreateMarketLedger: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(MarketLedgerEntry.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("user_id", .string, .required)
            .field("market_id", .uuid, .references(Market.schema, "id", onDelete: .setNull))
            .field("outcome_id", .uuid, .references(MarketOutcome.schema, "id", onDelete: .setNull))
            .field("kind", .string, .required)
            .field("side", .string)
            .field("shares", .double, .required)
            .field("amount", .double, .required)
            .field("probability", .double)
            .field("balance_after", .double, .required)
            .field("actor_id", .string)
            .field("created_at", .datetime)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(MarketLedgerEntry.schema).delete()
    }
}

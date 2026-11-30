import Fluent

struct CreateMarketPositions: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(MarketPosition.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("market_id", .uuid, .required, .references(Market.schema, "id", onDelete: .cascade))
            .field("outcome_id", .uuid, .required, .references(MarketOutcome.schema, "id", onDelete: .cascade))
            .field("user_id", .string, .required)
            .field("side", .string, .required)
            .field("shares", .double, .required)
            .field("cost", .double, .required)
            .field("settled", .bool, .required)
            .field("payout", .double, .required)
            .unique(on: "outcome_id", "user_id", "side")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(MarketPosition.schema).delete()
    }
}

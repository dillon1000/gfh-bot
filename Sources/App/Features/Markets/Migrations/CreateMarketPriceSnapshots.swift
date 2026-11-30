import Fluent

struct CreateMarketPriceSnapshots: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(MarketPriceSnapshot.schema)
            .id()
            .field("market_id", .uuid, .required, .references(Market.schema, "id", onDelete: .cascade))
            .field("probabilities", .array(of: .double), .required)
            .field("volume", .double, .required)
            .field("recorded_at", .datetime, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(MarketPriceSnapshot.schema).delete()
    }
}

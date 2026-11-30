import Fluent

struct CreateMarketOutcomes: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(MarketOutcome.schema)
            .id()
            .field("market_id", .uuid, .required, .references(Market.schema, "id", onDelete: .cascade))
            .field("sort_index", .int, .required)
            .field("label", .string, .required)
            .field("q_yes", .double, .required)
            .field("q_no", .double, .required)
            .field("result", .string)
            .unique(on: "market_id", "sort_index")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(MarketOutcome.schema).delete()
    }
}

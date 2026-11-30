import Fluent

struct CreateMarketConfigs: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(MarketConfig.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("forum_channel_id", .string)
            .field("starting_balance", .double, .required)
            .field("default_liquidity", .double, .required)
            .field("enabled", .bool, .required)
            .unique(on: "guild_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(MarketConfig.schema).delete()
    }
}

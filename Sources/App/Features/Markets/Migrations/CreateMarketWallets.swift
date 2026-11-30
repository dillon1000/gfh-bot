import Fluent

struct CreateMarketWallets: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(MarketWallet.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("user_id", .string, .required)
            .field("balance", .double, .required)
            .field("deposited", .double, .required)
            .unique(on: "guild_id", "user_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(MarketWallet.schema).delete()
    }
}

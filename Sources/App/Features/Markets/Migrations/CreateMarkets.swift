import Fluent

struct CreateMarkets: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Market.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("number", .int, .required)
            .field("question", .string, .required)
            .field("details", .string)
            .field("mode", .string, .required)
            .field("liquidity", .double, .required)
            .field("status", .string, .required)
            .field("closes_at", .datetime, .required)
            .field("creator_id", .string, .required)
            .field("button_style", .string, .required)
            .field("tags", .array(of: .string), .required)
            .field("volume", .double, .required)
            .field("thread_id", .string)
            .field("message_id", .string)
            .field("dirty", .bool, .required)
            .field("rendered_at", .datetime)
            .field("resolved_at", .datetime)
            .field("created_at", .datetime)
            .unique(on: "guild_id", "number")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Market.schema).delete()
    }
}

import Fluent

struct CreateStarConfig: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(StarConfig.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("enabled", .bool, .required)
            .field("channel_id", .string, .required)
            .field("threshold", .int, .required)
            .field("emojis", .array(of: .string), .required)
            .field("ignored", .array(of: .string), .required)
            .unique(on: "guild_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(StarConfig.schema).delete()
    }
}

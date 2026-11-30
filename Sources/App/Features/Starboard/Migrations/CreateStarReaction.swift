import Fluent

struct CreateStarReaction: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(StarReaction.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("channel_id", .string, .required)
            .field("message_id", .string, .required)
            .field("author_id", .string, .required)
            .field("emoji", .string, .required)
            .field("display", .string, .required)
            .field("user_id", .string, .required)
            .field("created_at", .datetime)
            .unique(on: "message_id", "emoji", "user_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(StarReaction.schema).delete()
    }
}

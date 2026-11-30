import Fluent

struct CreateStarPost: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(StarPost.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("channel_id", .string, .required)
            .field("message_id", .string, .required)
            .field("author_id", .string, .required)
            .field("avatar_url", .string)
            .field("content", .string, .required)
            .field("image_url", .string)
            .field("emoji", .string, .required)
            .field("count", .int, .required)
            .field("board_channel_id", .string, .required)
            .field("board_message_id", .string)
            .field("deleted", .bool, .required)
            .field("dirty", .bool, .required)
            .field("attempts", .int, .required)
            .field("created_at", .datetime)
            .unique(on: "message_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(StarPost.schema).delete()
    }
}

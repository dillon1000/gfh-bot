import Fluent

struct CreateRemovalRequests: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(RemovalRequest.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("target_id", .string, .required)
            .field("target_name", .string, .required)
            .field("requester_id", .string, .required)
            .field("vote_channel_id", .string, .required)
            .field("announce_channel_id", .string, .required)
            .field("announce_message_id", .string)
            .field("status", .string, .required)
            .field("support_deadline", .datetime, .required)
            .field("vote_at", .datetime)
            .field("next_attempt_at", .datetime)
            .field("give_up_at", .datetime)
            .field("attempts", .int, .required)
            .field("poll_id", .uuid, .references(Poll.schema, .id, onDelete: .setNull))
            .field("outcome", .string)
            .field("created_at", .datetime)
            .field("updated_at", .datetime)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(RemovalRequest.schema).delete()
    }
}

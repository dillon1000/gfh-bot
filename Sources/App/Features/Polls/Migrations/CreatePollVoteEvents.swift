import Fluent

struct CreatePollVoteEvents: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(PollVoteEvent.schema)
            .id()
            .field("poll_id", .uuid, .required, .references(Poll.schema, .id, onDelete: .cascade))
            .field("user_id", .string, .required)
            .field("choices", .array(of: .int), .required)
            .field("other", .string)
            .field("text", .string)
            .field("created_at", .datetime)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(PollVoteEvent.schema).delete()
    }
}

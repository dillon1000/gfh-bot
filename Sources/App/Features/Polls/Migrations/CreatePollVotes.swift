import Fluent

struct CreatePollVotes: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(PollVote.schema)
            .id()
            .field("poll_id", .uuid, .required, .references(Poll.schema, .id, onDelete: .cascade))
            .field("user_id", .string, .required)
            .field("choices", .array(of: .int), .required)
            .field("other", .string)
            .field("text", .string)
            .field("updated_at", .datetime)
            .field("created_at", .datetime)
            .unique(on: "poll_id", "user_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(PollVote.schema).delete()
    }
}

import Fluent

struct CreatePollReminders: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(PollReminder.schema)
            .id()
            .field("poll_id", .uuid, .required, .references(Poll.schema, .id, onDelete: .cascade))
            .field("fire_at", .datetime, .required)
            .field("sent", .bool, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(PollReminder.schema).delete()
    }
}

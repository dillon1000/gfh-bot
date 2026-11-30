import Fluent

struct CreatePolls: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Poll.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("channel_id", .string, .required)
            .field("message_id", .string)
            .field("thread_id", .string)
            .field("creator_id", .string, .required)
            .field("mode", .string, .required)
            .field("question", .string, .required)
            .field("details", .string)
            .field("choices", .array(of: .json), .required)
            .field("allow_other", .bool, .required)
            .field("anonymous", .bool, .required)
            .field("hide_results", .bool, .required)
            .field("allowed_roles", .array(of: .string), .required)
            .field("blocked_roles", .array(of: .string), .required)
            .field("quorum", .int)
            .field("threshold", .double)
            .field("threshold_choice", .int)
            .field("reminder_offsets", .array(of: .int), .required)
            .field("reminder_role", .string)
            .field("thread", .bool, .required)
            .field("status", .string, .required)
            .field("outcome", .string)
            .field("closes_at", .datetime, .required)
            .field("closed_at", .datetime)
            .field("created_at", .datetime)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Poll.schema).delete()
    }
}

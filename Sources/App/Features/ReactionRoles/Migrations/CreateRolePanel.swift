import Fluent

struct CreateRolePanel: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(RolePanel.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("channel_id", .string, .required)
            .field("message_id", .string)
            .field("title", .string, .required)
            .field("body", .string)
            .field("exclusive", .bool, .required)
            .field("created_by", .string, .required)
            .field("created_at", .datetime)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(RolePanel.schema).delete()
    }
}

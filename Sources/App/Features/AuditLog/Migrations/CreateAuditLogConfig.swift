import Fluent

struct CreateAuditLogConfig: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(AuditLogConfig.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("main_channel_id", .string, .required)
            .field("noisy_channel_id", .string, .required)
            .field("updated_at", .datetime)
            .unique(on: "guild_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(AuditLogConfig.schema).delete()
    }
}

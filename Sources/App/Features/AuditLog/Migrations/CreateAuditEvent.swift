import Fluent

struct CreateAuditEvent: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(AuditEvent.schema)
            .id()
            .field("name", .string, .required)
            .field("guild_id", .string)
            .field("channel_id", .string)
            .field("user_id", .string)
            .field("payload", .dictionary, .required)
            .field("received_at", .datetime, .required)
            .unique(on: "received_at", "id", name: "audit_events_received_idx")
            .unique(on: "guild_id", "received_at", "id", name: "audit_events_guild_idx")
            .unique(on: "user_id", "received_at", "id", name: "audit_events_user_idx")
            .unique(on: "name", "received_at", "id", name: "audit_events_name_idx")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(AuditEvent.schema).delete()
    }
}

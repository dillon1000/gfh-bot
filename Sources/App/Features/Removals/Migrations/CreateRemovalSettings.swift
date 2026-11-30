import Fluent

struct CreateRemovalSettings: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(RemovalSettings.schema)
            .id()
            .field("guild_id", .string, .required)
            .field("member_role_id", .string, .required)
            .field("announce_channel_id", .string, .required)
            .unique(on: "guild_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(RemovalSettings.schema).delete()
    }
}

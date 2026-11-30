import Fluent

struct CreateRemovalSupports: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(RemovalSupport.schema)
            .id()
            .field("request_id", .uuid, .required, .references(RemovalRequest.schema, .id, onDelete: .cascade))
            .field("user_id", .string, .required)
            .field("created_at", .datetime)
            .unique(on: "request_id", "user_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(RemovalSupport.schema).delete()
    }
}

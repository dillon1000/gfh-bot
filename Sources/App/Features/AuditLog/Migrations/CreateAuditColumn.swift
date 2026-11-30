import Fluent

struct CreateAuditColumn: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(AuditColumn.schema)
            .id()
            .field("path", .string, .required)
            .field("column", .string, .required)
            .field("created_at", .datetime)
            .unique(on: "path")
            .unique(on: "column")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(AuditColumn.schema).delete()
    }
}

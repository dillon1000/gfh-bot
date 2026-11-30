import Fluent

struct CreateRolePanelOption: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(RolePanelOption.schema)
            .id()
            .field("panel_id", .uuid, .required, .references(RolePanel.schema, "id", onDelete: .cascade))
            .field("role_id", .string, .required)
            .field("label", .string, .required)
            .field("emoji", .string)
            .field("position", .int, .required)
            .unique(on: "panel_id", "role_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(RolePanelOption.schema).delete()
    }
}

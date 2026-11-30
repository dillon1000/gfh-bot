import Fluent
import Foundation

enum PanelStore {
    static func find(_ id: String?, guild: String, on db: any Database) async throws -> RolePanel {
        guard let id, let uuid = UUID(uuidString: id),
              let panel = try await RolePanel.query(on: db)
                  .filter(\.$id == uuid)
                  .filter(\.$guildId == guild)
                  .with(\.$options)
                  .first()
        else { throw UserError("Panel not found.") }
        return panel
    }

    static func all(guild: String, on db: any Database) async throws -> [RolePanel] {
        try await RolePanel.query(on: db)
            .filter(\.$guildId == guild)
            .with(\.$options)
            .sort(\.$createdAt, .descending)
            .all()
    }

    static func delete(_ panel: RolePanel, on db: any Database) async throws {
        let id = try panel.requireID()
        try await db.transaction { db in
            try await RolePanelOption.query(on: db).filter(\.$panel.$id == id).delete()
            try await RolePanel.query(on: db).filter(\.$id == id).delete()
        }
    }

    static func deleteByMessages(_ ids: [String], on db: any Database) async throws {
        guard !ids.isEmpty else { return }
        try await RolePanel.query(on: db).filter(\.$messageId ~~ ids).delete()
    }
}

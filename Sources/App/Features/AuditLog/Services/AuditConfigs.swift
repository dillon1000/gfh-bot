import Fluent

enum AuditConfigs {
    static func targets(guildId: String?, on db: any Database) async throws -> [AuditLogConfig] {
        let query = AuditLogConfig.query(on: db)
        if let guildId { query.filter(\.$guildId == guildId) }
        return try await query.all()
    }
}

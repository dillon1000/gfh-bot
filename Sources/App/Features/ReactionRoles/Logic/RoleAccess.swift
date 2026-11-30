struct RoleFacts: Sendable, Equatable {
    let id: String
    let position: Int
    let managed: Bool
}

enum RoleAccess {
    static func blocked(_ ids: [String], roles: [RoleFacts], botRoles: [String], guildId: String) -> [String] {
        let byId = Dictionary(roles.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let top = botRoles.compactMap { byId[$0]?.position }.max() ?? 0
        return ids.filter { id in
            guard id != guildId, let role = byId[id] else { return true }
            return role.managed || role.position >= top
        }
    }
}

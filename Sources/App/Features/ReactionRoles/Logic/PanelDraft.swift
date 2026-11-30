import Foundation

struct PanelDraft: Codable, Sendable, Equatable {
    struct Role: Codable, Sendable, Equatable {
        var id: String
        var name: String
        var label: String?
        var emoji: String?
    }

    static let maxRoles = 25

    var panelId: UUID?
    var title = ""
    var body: String?
    var exclusive = false
    var channelId: String?
    var roles: [Role] = []

    mutating func setRoles(_ ids: [String], names: [String: String]) {
        let existing = Dictionary(roles.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var seen = Set<String>()
        roles = ids.filter { seen.insert($0).inserted }.prefix(Self.maxRoles).map { id in
            var role = existing[id] ?? Role(id: id, name: names[id] ?? id)
            if let name = names[id] { role.name = name }
            return role
        }
    }

    mutating func style(_ id: String, label: String?, emoji: String?) {
        guard let index = roles.firstIndex(where: { $0.id == id }) else { return }
        roles[index].label = label
        roles[index].emoji = emoji
    }

    var missing: String? {
        if title.trimmingCharacters(in: .whitespaces).isEmpty { return "Set a title." }
        if roles.isEmpty { return "Pick roles." }
        if channelId == nil { return "Pick a channel." }
        return nil
    }
}

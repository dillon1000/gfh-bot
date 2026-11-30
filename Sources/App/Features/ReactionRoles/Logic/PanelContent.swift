struct PanelContent: Sendable, Equatable {
    struct Item: Sendable, Equatable {
        let roleId: String
        let label: String
        let emoji: String?
    }

    var title: String
    var body: String?
    var exclusive: Bool
    var items: [Item]

    var labels: [String: String] { Dictionary(items.map { ($0.roleId, $0.label) }, uniquingKeysWith: { first, _ in first }) }
}

extension PanelContent {
    init(panel: RolePanel) {
        self.init(
            title: panel.title,
            body: panel.body,
            exclusive: panel.exclusive,
            items: panel.sortedOptions.map { Item(roleId: $0.roleId, label: $0.label, emoji: $0.emoji) }
        )
    }

    init(draft: PanelDraft) {
        self.init(
            title: draft.title.isEmpty ? "Untitled" : draft.title,
            body: draft.body,
            exclusive: draft.exclusive,
            items: draft.roles.map { Item(roleId: $0.id, label: String(($0.label ?? $0.name).prefix(100)), emoji: $0.emoji) }
        )
    }
}

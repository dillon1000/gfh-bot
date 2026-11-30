import DiscordBM

enum BuilderView {
    static func message(_ draft: PanelDraft, notice: String? = nil) -> UIMessage {
        let b = { (action: String) in CustomID("rr", "b", [action]) }
        var children: [UIComponent] = [
            UI.text("## \(draft.title.isEmpty ? "Untitled" : draft.title)"),
            UI.text(draft.body ?? "-# No description"),
            UI.separator(),
            UI.text(draft.roles.isEmpty ? "-# No roles" : draft.roles.map(line).joined(separator: "\n")),
            UI.text("-# \(draft.exclusive ? "One role" : "Any roles") · \(draft.channelId.map { "<#\($0)>" } ?? "No channel")"),
        ]
        if let notice { children.append(UI.text("**\(notice)**")) }
        children.append(UI.separator())
        children.append(UI.row([UI.roleSelect(b("roles"), placeholder: "Roles", min: 1, max: PanelDraft.maxRoles, selected: draft.roles.map { RoleSnowflake($0.id) })]))
        children.append(UI.row([UI.channelSelect(b("chan"), types: [.guildText, .guildAnnouncement], placeholder: "Channel", min: 1, selected: draft.channelId.map { [ChannelSnowflake($0)] } ?? [])]))
        if !draft.roles.isEmpty {
            children.append(UI.row([UI.select(b("role"), draft.roles.map { UI.option(String($0.name.prefix(100)), $0.id) }, placeholder: "Label / emoji")]))
        }
        children.append(UI.row([
            UI.button("Text", b("text")),
            UI.button("Exclusive", b("excl"), style: draft.exclusive ? .success : .secondary),
            UI.button("Preview", b("prev")),
            UI.button(draft.panelId == nil ? "Publish" : "Save", b("pub"), style: .primary, disabled: draft.missing != nil),
            UI.button("Discard", b("drop"), style: .danger),
        ]))
        return [UI.container(children, accent: UI.accent)]
    }

    private static func line(_ role: PanelDraft.Role) -> String {
        var parts = [role.emoji, "<@&\(role.id)>"].compactMap { $0 }
        if let label = role.label { parts.append("· \(label)") }
        return parts.joined(separator: " ")
    }
}

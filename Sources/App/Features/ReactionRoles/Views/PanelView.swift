import DiscordBM

enum PanelView {
    static func message(_ content: PanelContent, panelId: String, disabled: Bool = false) -> UIMessage {
        var children: [UIComponent] = [UI.text("## \(content.title)")]
        if let body = content.body { children.append(UI.text(body)) }
        children.append(UI.separator())
        children.append(UI.text(content.items.map(line).joined(separator: "\n")))
        children.append(UI.row([select(content, panelId: panelId, current: [], disabled: disabled)]))
        children.append(UI.row([
            UI.button("Pick", CustomID("rr", "pick", [panelId]), style: .primary, disabled: disabled),
            UI.button("Clear", CustomID("rr", "clear", [panelId]), disabled: disabled),
        ]))
        return [UI.container(children, accent: UI.accent)]
    }

    static func picker(_ content: PanelContent, panelId: String, current: Set<String>, notice: String? = nil) -> UIMessage {
        var children: [UIComponent] = [UI.text(notice.map { "**\($0)**" } ?? "**\(content.title)**")]
        children.append(UI.row([select(content, panelId: panelId, current: current, disabled: false)]))
        children.append(UI.row([UI.button("Clear", CustomID("rr", "clear", [panelId]))]))
        return [UI.container(children)]
    }

    private static func select(_ content: PanelContent, panelId: String, current: Set<String>, disabled: Bool) -> UIComponent {
        UI.select(
            CustomID("rr", "set", [panelId]),
            content.items.map { UI.option($0.label, $0.roleId, emoji: Emoji.parse($0.emoji), selected: current.contains($0.roleId)) },
            placeholder: content.exclusive ? "Pick one" : "Pick roles",
            min: 0,
            max: content.exclusive ? 1 : max(content.items.count, 1),
            disabled: disabled
        )
    }

    private static func line(_ item: PanelContent.Item) -> String {
        [item.emoji, "<@&\(item.roleId)>"].compactMap { $0 }.joined(separator: " ")
    }
}

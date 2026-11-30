enum PanelListView {
    static func message(_ panels: [RolePanel], jump: (RolePanel) -> String?) -> UIMessage {
        guard !panels.isEmpty else { return NoticeView.text("No panels.") }
        let lines = panels.prefix(50).map { panel in
            let title = jump(panel).map { "[\(panel.title)](\($0))" } ?? panel.title
            return "\(title) · \(panel.sortedOptions.count) roles · <#\(panel.channelId)>\(panel.exclusive ? " · one" : "")"
        }
        return [UI.container([UI.text("## Panels"), UI.text(lines.joined(separator: "\n"))])]
    }
}

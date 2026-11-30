enum AuditView {
    static func message(_ poll: Poll, lines: [String]) -> UIMessage {
        let shown = lines.suffix(40)
        var body = shown.joined(separator: "\n")
        if body.isEmpty { body = "No votes." }
        var children: [UIComponent] = [UI.text("### Audit: \(PollFormat.truncate(poll.question, 200))"), UI.text(PollFormat.truncate(body, 3500))]
        if lines.count > shown.count { children.append(UI.text("-# Last \(shown.count) of \(lines.count).")) }
        return [UI.container(children)]
    }
}

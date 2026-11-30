enum PollVotersView {
    static func message(_ poll: Poll, sections: [String], voters: Int) -> UIMessage {
        var children: [UIComponent] = [UI.text("### \(PollFormat.truncate(poll.question, 200))")]
        for section in sections.prefix(30) { children.append(UI.text(section)) }
        children.append(UI.text("-# \(voters) \(voters == 1 ? "voter" : "voters")\(poll.anonymous ? " · Anonymous" : "")"))
        return [UI.container(children, accent: PollView.accent(poll))]
    }
}

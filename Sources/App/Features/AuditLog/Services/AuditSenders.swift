actor AuditSenders {
    static let shared = AuditSenders()

    private var senders: [String: AuditChannelSender] = [:]

    func sender(for channel: String, bot: Bot) -> AuditChannelSender {
        if let sender = senders[channel] { return sender }
        let sender = AuditChannelSender(channel: channel, bot: bot)
        senders[channel] = sender
        return sender
    }
}

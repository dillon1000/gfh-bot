enum AuditSelfFilter {
    static let authorPaths: [[String]] = [["user_id"], ["user", "id"], ["author", "id"], ["member", "user", "id"]]
    static let botFlagPaths: [[String]] = [["author", "bot"], ["user", "bot"], ["member", "user", "bot"]]

    static func skip(payload: [String: JSONValue], channelId: String?, botId: String?, logChannels: Set<String>) -> Bool {
        let root = JSONValue.object(payload)
        if let botId, authorPaths.contains(where: { root.value(at: $0)?.string == botId }) { return true }
        guard let channelId, logChannels.contains(channelId) else { return false }
        return botFlagPaths.contains { root.value(at: $0) == .bool(true) }
    }
}

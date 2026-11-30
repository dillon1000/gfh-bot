struct EventMeta: Sendable, Equatable {
    var guildId: String?
    var channelId: String?
    var userId: String?

    init(guildId: String? = nil, channelId: String? = nil, userId: String? = nil) {
        self.guildId = guildId
        self.channelId = channelId
        self.userId = userId
    }

    init(name: String, payload: [String: JSONValue]) {
        let root = JSONValue.object(payload)
        let isChannel = name.hasPrefix("CHANNEL_") || name.hasPrefix("THREAD_") || name.hasPrefix("VOICE_CHANNEL_")
        guildId = root["guild_id"]?.string ?? (Self.guildEvents.contains(name) ? root["id"]?.string : nil)
        channelId = root["channel_id"]?.string ?? (isChannel ? root["id"]?.string : nil)
        let userPaths: [[String]] = [["user_id"], ["user", "id"], ["author", "id"], ["member", "user", "id"], ["inviter", "id"], ["creator_id"]]
        userId = userPaths.lazy.compactMap { root.value(at: $0)?.string }.first
    }

    private static let guildEvents: Set<String> = ["GUILD_CREATE", "GUILD_UPDATE", "GUILD_DELETE"]
}

enum SelfFilter {
    static func shouldSkip(channelId: String?, userId: String?, logChannels: Set<String>, botId: String?) -> Bool {
        guard let channelId, logChannels.contains(channelId) else { return false }
        guard let userId else { return true }
        return userId == botId
    }
}

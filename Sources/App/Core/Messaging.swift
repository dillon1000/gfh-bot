import DiscordBM

extension Bot {
    @discardableResult
    func send(_ channel: ChannelSnowflake, _ message: UIMessage, mentions: Payloads.AllowedMentions = .none) async throws -> DiscordChannel.Message {
        try await client.createMessage(
            channelId: channel,
            payload: .init(allowed_mentions: mentions, components: message, flags: [.isComponentsV2])
        ).decode()
    }

    func edit(_ channel: ChannelSnowflake, _ message: MessageSnowflake, _ content: UIMessage) async throws {
        try await client.updateMessage(
            channelId: channel,
            messageId: message,
            payload: .init(flags: [.isComponentsV2], allowed_mentions: .none, components: content)
        ).guardSuccess()
    }

    func dm(_ user: UserSnowflake, _ message: UIMessage) async throws {
        let channel = try await client.createDm(payload: .init(recipient_id: user)).decode()
        try await send(channel.id, message)
    }

    func jumpURL(guild: String, channel: String, message: String) -> String {
        "https://discord.com/channels/\(guild)/\(channel)/\(message)"
    }
}

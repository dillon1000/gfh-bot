import DiscordBM

extension Bot {
    @discardableResult
    func send(_ channel: ChannelSnowflake, _ message: UIMessage, files: [RawFile], mentions: Payloads.AllowedMentions = .none) async throws -> DiscordChannel.Message {
        try await client.createMessage(
            channelId: channel,
            payload: .init(allowed_mentions: mentions, components: message, files: files, attachments: Self.attachments(files), flags: [.isComponentsV2])
        ).decode()
    }

    func edit(_ channel: ChannelSnowflake, _ message: MessageSnowflake, _ content: UIMessage, files: [RawFile]) async throws {
        try await client.updateMessage(
            channelId: channel,
            messageId: message,
            payload: .init(flags: [.isComponentsV2], allowed_mentions: .none, components: content, files: files, attachments: Self.attachments(files))
        ).guardSuccess()
    }

    static func attachments(_ files: [RawFile]) -> [Payloads.Attachment] {
        files.enumerated().map { .init(index: $0, filename: $1.filename) }
    }
}

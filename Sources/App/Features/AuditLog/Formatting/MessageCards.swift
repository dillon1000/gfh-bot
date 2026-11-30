import DiscordBM

extension AuditFormatter {
    func messageCard(_ event: Gateway.Event) async -> AuditCard? {
        switch event.data {
        case let .messageUpdate(message):
            return await edited(message)
        case let .messageDelete(payload):
            let cached = await cache.message(payload.id.rawValue)
            return AuditCard("Message deleted", [
                "\(AuditText.user(cached?.authorId)) in \(AuditText.channel(payload.channel_id.rawValue))",
                cached.map { AuditText.quote($0.content) },
            ], tone: .removed)
        case let .messageDeleteBulk(payload):
            return AuditCard("\(payload.ids.count) messages deleted", [AuditText.channel(payload.channel_id.rawValue)], tone: .removed)
        default:
            return nil
        }
    }

    private func edited(_ message: DiscordChannel.PartialMessage) async -> AuditCard? {
        guard let after = message.content, message.edited_timestamp != nil, message.author?.bot != true else { return nil }
        let id = message.id.rawValue
        let before = await cache.message(id)
        guard before?.content != after else { return nil }
        let authorId = message.author?.id.rawValue ?? before?.authorId
        await cache.setMessage(id, .init(authorId: authorId, content: after))
        let url = bot.jumpURL(guild: guildId, channel: message.channel_id.rawValue, message: id)
        return AuditCard("Message edited", [
            "\(AuditText.user(authorId)) in \(AuditText.channel(message.channel_id.rawValue)) · [Jump](\(url))",
            "**Before**",
            before.map { AuditText.quote($0.content) } ?? "> *unknown*",
            "**After**",
            AuditText.quote(after),
        ])
    }

    func remember(_ message: Gateway.MessageCreate) async {
        guard message.author?.bot != true else { return }
        await cache.setMessage(message.id.rawValue, .init(authorId: message.author?.id.rawValue, content: message.content))
    }
}

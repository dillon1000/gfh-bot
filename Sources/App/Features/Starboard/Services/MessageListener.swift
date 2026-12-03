import DiscordBM
import Fluent

struct MessageListener: Sendable {
    let bot: Bot

    func handle(_ event: Gateway.Event) async throws {
        switch event.data {
        case let .messageUpdate(message):
            try await update(message)
        case let .messageDelete(message):
            try await delete(message.guild_id, [message.id])
        case let .messageDeleteBulk(messages):
            try await delete(messages.guild_id, messages.ids)
        default:
            return
        }
    }

    private func update(_ message: DiscordChannel.PartialMessage) async throws {
        guard let guild = message.guild_id?.rawValue,
              let config = try await StarConfig.find(guild: guild, on: bot.db),
              try await StarPost.query(on: bot.db).filter(\.$messageId == message.id.rawValue).count() > 0 else { return }
        try await StarLock(bot: bot).run(message.id.rawValue) {
            guard let post = try await StarPost.query(on: bot.db).filter(\.$messageId == message.id.rawValue).first() else { return }
            if let content = message.content { post.content = content }
            if message.attachments != nil || message.embeds != nil {
                post.imageURL = MediaPick.image(attachments: message.attachments, embeds: message.embeds)
            }
            if let embeds = message.embeds { post.embedPreview = PreviewEmbed.from(embeds) }
            post.dirty = true
            try await post.save(on: bot.db)
            await StarPublisher(bot: bot).flushSafely(post, threshold: config.threshold)
        }
    }

    private func delete(_ guild: GuildSnowflake?, _ ids: [MessageSnowflake]) async throws {
        guard let guild = guild?.rawValue, try await StarConfig.find(guild: guild, on: bot.db) != nil else { return }
        let messageIds = ids.map(\.rawValue)
        try await StarReaction.query(on: bot.db).filter(\.$messageId ~~ messageIds).delete()
        try await StarPost.query(on: bot.db).filter(\.$boardMessageId ~~ messageIds).delete()
        let posts = try await StarPost.query(on: bot.db).filter(\.$messageId ~~ messageIds).all()
        for stale in posts {
            try await StarLock(bot: bot).run(stale.messageId) {
                guard let post = try await StarPost.find(stale.id, on: bot.db) else { return }
                post.deleted = true
                post.dirty = true
                try await post.save(on: bot.db)
                await StarPublisher(bot: bot).flushSafely(post, threshold: .max)
            }
        }
    }
}

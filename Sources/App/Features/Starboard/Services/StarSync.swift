import DiscordBM
import Fluent

struct StarSync: Sendable {
    let bot: Bot

    func run(_ config: StarConfig, channel: String, message: String) async throws {
        try await StarLock(bot: bot).run(message) {
            let reactions = try await StarReaction.query(on: bot.db).filter(\.$messageId == message).all()
            let tally = StarScore.best(reactions.map { StarVote(emoji: $0.emoji, user: $0.userId) }, tracked: config.tracked)
            let count = tally?.count ?? 0
            let existing = try await StarPost.query(on: bot.db).filter(\.$messageId == message).first()
            let created = existing == nil ? try await create(config, channel: channel, message: message, count: count) : nil
            guard let post = existing ?? created else { return }
            post.count = count
            if let tally, let display = reactions.first(where: { $0.emoji == tally.emoji })?.display {
                post.emoji = display
            }
            post.dirty = true
            try await post.save(on: bot.db)
            await StarPublisher(bot: bot).flushSafely(post, threshold: config.threshold)
        }
    }

    private func create(_ config: StarConfig, channel: String, message: String, count: Int) async throws -> StarPost? {
        guard count >= config.threshold else { return nil }
        let response = try await bot.client.getMessage(channelId: ChannelSnowflake(channel), messageId: MessageSnowflake(message))
        guard response.httpResponse.status.code != 404 else { return nil }
        let source = try response.decode()
        guard let author = source.author else { return nil }
        let post = StarPost(
            guildId: config.guildId,
            channelId: channel,
            messageId: message,
            authorId: author.id.rawValue,
            boardChannelId: config.channelId
        )
        post.content = source.content
        post.avatarURL = MediaPick.avatar(author)
        post.imageURL = MediaPick.image(attachments: source.attachments, embeds: source.embeds)
        post.embedPreview = PreviewEmbed.from(source.embeds)
        return post
    }
}

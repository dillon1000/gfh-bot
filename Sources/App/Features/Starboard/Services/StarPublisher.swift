import DiscordBM
import Fluent

struct StarPublisher: Sendable {
    let bot: Bot
    static let maxAttempts = 5

    func flushSafely(_ post: StarPost, threshold: Int) async {
        do {
            try await flush(post, threshold: threshold)
        } catch {
            bot.logger.report(error: error)
            post.attempts += 1
            try? await post.save(on: bot.db)
        }
    }

    func retry() async throws {
        let posts = try await StarPost.query(on: bot.db)
            .filter(\.$dirty == true)
            .filter(\.$attempts < Self.maxAttempts)
            .limit(25)
            .all()
        for stale in posts {
            let threshold = try await StarConfig.find(guild: stale.guildId, on: bot.db)?.threshold ?? .max
            try await StarLock(bot: bot).run(stale.messageId) {
                guard let post = try await StarPost.find(stale.id, on: bot.db), post.dirty else { return }
                await flushSafely(post, threshold: threshold)
            }
        }
    }

    private func flush(_ post: StarPost, threshold: Int) async throws {
        if StarScore.listed(count: post.count, threshold: threshold, deleted: post.deleted) {
            try await publish(post)
        } else {
            try await retract(post)
        }
    }

    private func publish(_ post: StarPost) async throws {
        let channel = ChannelSnowflake(post.boardChannelId)
        await StarPreviews(bot: bot).refresh(post)
        let card = StarCard.render(post, jump: bot.jumpURL(guild: post.guildId, channel: post.channelId, message: post.messageId))
        if let id = post.boardMessageId {
            do {
                try await bot.edit(channel, MessageSnowflake(id), card.message, files: card.files)
            } catch let DiscordHTTPError.badStatusCode(response) where response.status.code == 404 {
                post.boardMessageId = nil
            }
        }
        if post.boardMessageId == nil {
            post.boardMessageId = try await bot.send(channel, card.message, files: card.files).id.rawValue
        }
        post.dirty = false
        post.attempts = 0
        try await post.save(on: bot.db)
    }

    private func retract(_ post: StarPost) async throws {
        if let id = post.boardMessageId {
            let response = try await bot.client.deleteMessage(channelId: ChannelSnowflake(post.boardChannelId), messageId: MessageSnowflake(id))
            if response.status.code != 404 { try response.guardSuccess() }
        }
        try await post.delete(on: bot.db)
    }
}

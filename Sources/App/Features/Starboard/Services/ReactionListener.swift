import DiscordBM
import Fluent

struct ReactionListener: Sendable {
    let bot: Bot

    func handle(_ event: Gateway.Event) async throws {
        switch event.data {
        case let .messageReactionAdd(reaction):
            try await add(reaction)
        case let .messageReactionRemove(reaction):
            guard let emoji = StarEmoji(reaction.emoji) else { return }
            try await clear(reaction.guild_id, reaction.channel_id, reaction.message_id, emoji: emoji.key, user: reaction.user_id.rawValue)
        case let .messageReactionRemoveAll(reaction):
            try await clear(reaction.guild_id, reaction.channel_id, reaction.message_id)
        case let .messageReactionRemoveEmoji(reaction):
            guard let emoji = StarEmoji(reaction.emoji) else { return }
            try await clear(reaction.guild_id, reaction.channel_id, reaction.message_id, emoji: emoji.key)
        default:
            return
        }
    }

    private func add(_ reaction: Gateway.MessageReactionAdd) async throws {
        guard let guild = reaction.guild_id?.rawValue, let emoji = StarEmoji(reaction.emoji),
              let config = try await StarConfig.find(guild: guild, on: bot.db), config.enabled else { return }
        let channel = reaction.channel_id.rawValue
        let message = reaction.message_id.rawValue
        let user = reaction.user_id.rawValue
        guard config.rules.watches(channel: channel), config.rules.tracks(emoji: emoji.key),
              let author = try await author(of: reaction),
              StarRules.counts(reactor: user, author: author, isBot: reaction.member?.user?.bot == true) else { return }
        do {
            try await StarBackfill(bot: bot).run(reaction, guild: guild, emoji: emoji, author: author)
        } catch {
            bot.logger.warning("Starboard backfill failed: \(String(reflecting: error))")
        }
        let exists = try await StarReaction.query(on: bot.db)
            .filter(\.$messageId == message)
            .filter(\.$emoji == emoji.key)
            .filter(\.$userId == user)
            .count() > 0
        if !exists {
            try await StarReaction(guildId: guild, channelId: channel, messageId: message, authorId: author, emoji: emoji, userId: user)
                .create(on: bot.db)
        }
        try await StarSync(bot: bot).run(config, channel: channel, message: message)
    }

    private func clear(_ guild: GuildSnowflake?, _ channel: ChannelSnowflake, _ message: MessageSnowflake, emoji: String? = nil, user: String? = nil) async throws {
        guard let guild = guild?.rawValue, let config = try await StarConfig.find(guild: guild, on: bot.db) else { return }
        let query = StarReaction.query(on: bot.db).filter(\.$messageId == message.rawValue)
        if let emoji { query.filter(\.$emoji == emoji) }
        if let user { query.filter(\.$userId == user) }
        try await query.delete()
        guard config.enabled, config.rules.watches(channel: channel.rawValue) else { return }
        try await StarSync(bot: bot).run(config, channel: channel.rawValue, message: message.rawValue)
    }

    private func author(of reaction: Gateway.MessageReactionAdd) async throws -> String? {
        if let id = reaction.message_author_id?.rawValue { return id }
        if let known = try await StarReaction.query(on: bot.db).filter(\.$messageId == reaction.message_id.rawValue).first() {
            return known.authorId
        }
        let response = try await bot.client.getMessage(channelId: reaction.channel_id, messageId: reaction.message_id)
        guard response.httpResponse.status.code != 404 else { return nil }
        return try response.decode().author?.id.rawValue
    }
}

import DiscordBM
import Fluent

struct StarBackfill: Sendable {
    let bot: Bot

    func run(_ reaction: Gateway.MessageReactionAdd, guild: String, emoji: StarEmoji, author: String) async throws {
        let message = reaction.message_id.rawValue
        let stored = try await StarReaction.query(on: bot.db).filter(\.$messageId == message).filter(\.$emoji == emoji.key).count()
        guard stored == 0 else { return }
        let users = try await bot.client.listMessageReactionsByEmoji(
            channelId: reaction.channel_id,
            messageId: reaction.message_id,
            emoji: Reaction(emoji: reaction.emoji),
            limit: 100
        ).decode()
        for user in users where StarRules.counts(reactor: user.id.rawValue, author: author, isBot: user.bot == true) {
            try await StarReaction(guildId: guild, channelId: reaction.channel_id.rawValue, messageId: message, authorId: author, emoji: emoji, userId: user.id.rawValue)
                .create(on: bot.db)
        }
    }
}

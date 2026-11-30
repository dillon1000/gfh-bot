import DiscordBM
import Fluent

enum StarLeaderboardCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let tracked = try await StarConfig.find(guild: guild, on: ctx.db)?.tracked ?? []
        let reactions = StarReaction.query(on: ctx.db).filter(\.$guildId == guild)
        if !tracked.isEmpty { reactions.filter(\.$emoji ~~ Array(tracked)) }
        let view: UIMessage
        switch data.string("type") {
        case "authors":
            view = StarLeaderboardView.people("Top authors", Ranking.top(try await reactions.all(\.$authorId)))
        case "reactors":
            view = StarLeaderboardView.people("Top reactors", Ranking.top(try await reactions.all(\.$userId)))
        default:
            let posts = try await StarPost.query(on: ctx.db)
                .filter(\.$guildId == guild)
                .filter(\.$deleted == false)
                .filter(\.$boardMessageId != nil)
                .sort(\.$count, .descending)
                .limit(10)
                .all()
            view = StarLeaderboardView.posts(posts) { ctx.bot.jumpURL(guild: $0.guildId, channel: $0.channelId, message: $0.messageId) }
        }
        try await ctx.reply(view, ephemeral: false)
    }
}

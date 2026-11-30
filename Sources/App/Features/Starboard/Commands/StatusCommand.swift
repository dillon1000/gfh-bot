import DiscordBM
import Fluent

enum StatusCommand {
    static func run(_ ctx: InteractionContext) async throws {
        let guild = try ctx.guildId().rawValue
        guard let config = try await StarConfig.find(guild: guild, on: ctx.db) else { throw UserError("Not set up.") }
        let starred = try await StarPost.query(on: ctx.db)
            .filter(\.$guildId == guild)
            .filter(\.$deleted == false)
            .filter(\.$boardMessageId != nil)
            .count()
        try await ctx.reply(StarConfigView.render(config, starred: starred, editable: ctx.has(.manageGuild)))
    }
}

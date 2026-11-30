import DiscordBM
import Fluent

enum IgnoreComponent {
    static func run(_ ctx: InteractionContext, _ data: Interaction.MessageComponent) async throws {
        try ctx.require(.manageGuild)
        guard let config = try await StarConfig.find(guild: ctx.guildId().rawValue, on: ctx.db) else { throw UserError("Not set up.") }
        config.ignored = (data.values ?? []).filter { $0 != config.channelId }
        try await config.save(on: ctx.db)
        try await ctx.update(StarConfigView.render(config, editable: true))
    }
}

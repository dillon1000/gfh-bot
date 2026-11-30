import DiscordBM

enum ConfigViewCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try await ctx.reply(ConfigView.render(MarketConfig.forGuild(ctx.guildId().rawValue, on: ctx.db)))
    }
}

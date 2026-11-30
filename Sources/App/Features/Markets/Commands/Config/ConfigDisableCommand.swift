import DiscordBM

enum ConfigDisableCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        guard let config = try await MarketConfig.forGuild(ctx.guildId().rawValue, on: ctx.db) else { throw UserError("Not set up.") }
        config.enabled = false
        try await config.save(on: ctx.db)
        try await ctx.reply("Disabled.")
    }
}

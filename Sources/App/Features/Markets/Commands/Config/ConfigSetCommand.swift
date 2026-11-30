import DiscordBM
import Fluent

enum ConfigSetCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let config = try await MarketConfig.forGuild(guild, on: ctx.db) ?? MarketConfig(guildID: guild)
        if let forum = data.string("forum") { config.forumChannelID = forum }
        if let start = data.double("starting-balance") {
            guard start >= 0, start <= TradeEngine.maxAmount else { throw UserError("Bad balance.") }
            config.startingBalance = start
        }
        if let liquidity = data.double("liquidity") {
            guard liquidity > 0, liquidity <= 1_000_000 else { throw UserError("Bad liquidity.") }
            config.defaultLiquidity = liquidity
        }
        guard config.forumChannelID != nil else { throw UserError("Pick a forum.") }
        config.enabled = true
        try await config.save(on: ctx.db)
        try await ctx.reply(ConfigView.render(config))
    }
}

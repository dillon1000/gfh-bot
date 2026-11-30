import DiscordBM

enum TradersCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        let market = try await MarketLookup.find(data.requireString("market"), guild: guild, on: ctx.db)
        let holdings = try await MarketHoldings.open(guild: guild, market: market.requireID(), on: ctx.db)
        try await ctx.reply(TradersView.render(market, TradersView.rows(holdings)))
    }
}

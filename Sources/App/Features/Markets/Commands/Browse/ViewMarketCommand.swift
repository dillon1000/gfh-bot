import DiscordBM

enum ViewMarketCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let market = try await MarketLookup.find(data.requireString("market"), guild: ctx.guildId().rawValue, on: ctx.db)
        let outcomes = try await MarketOutcome.forMarket(market.requireID(), on: ctx.db)
        try await ctx.deferReply()
        let chart = await MarketChartLoader(bot: ctx.bot).image(market, outcomes)
        try await ctx.reply(MarketCardView.render(market, outcomes, chart: chart), files: chart.map { [$0.file] } ?? [])
    }
}

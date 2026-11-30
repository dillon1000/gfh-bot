import DiscordBM

enum ResolveCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let market = try await MarketLookup.find(data.requireString("market"), guild: ctx.guildId().rawValue, on: ctx.db)
        guard !market.status.isSettled else { throw UserError("Market settled.") }
        let outcomes = try await MarketOutcome.forMarket(market.requireID(), on: ctx.db)
        let winners = try WinnerParser.parse(data.requireString("winners"), labels: outcomes.map(\.label))
        try market.mode.validate(winners: winners, outcomeCount: outcomes.count)
        try await ctx.deferReply()
        let summary = try await MarketSettlement(bot: ctx.bot).resolve(market, winners: winners, outcomeCount: outcomes.count)
        try await ctx.reply("Resolved. Paid \(MarketFormat.coins(summary.paid)).")
    }
}

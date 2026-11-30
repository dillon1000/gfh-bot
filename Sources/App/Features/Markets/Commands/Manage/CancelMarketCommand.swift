import DiscordBM

enum CancelMarketCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let market = try await MarketLookup.find(data.requireString("market"), guild: ctx.guildId().rawValue, on: ctx.db)
        guard !market.status.isSettled else { throw UserError("Market settled.") }
        try await ctx.deferReply()
        let summary = try await MarketSettlement(bot: ctx.bot).cancel(market)
        try await ctx.reply("Cancelled. Refunded \(MarketFormat.coins(summary.paid)).")
    }
}

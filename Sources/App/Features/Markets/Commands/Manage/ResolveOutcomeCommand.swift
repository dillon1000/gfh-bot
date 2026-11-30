import DiscordBM

enum ResolveOutcomeCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let market = try await MarketLookup.find(data.requireString("market"), guild: ctx.guildId().rawValue, on: ctx.db)
        guard market.mode.winnerRule == .eachOutcome else { throw UserError("Independent markets only.") }
        guard !market.status.isSettled else { throw UserError("Market settled.") }
        let outcomes = try await MarketOutcome.forMarket(market.requireID(), on: ctx.db)
        let index = try MarketLookup.outcomeIndex(data.requireString("outcome"), in: outcomes)
        guard outcomes[index].result == nil else { throw UserError("Already resolved.") }
        guard let result = data.string("result").flatMap(OutcomeResult.init(rawValue:)) else { throw UserError("Pick yes or no.") }
        try await ctx.deferReply()
        let summary = try await MarketSettlement(bot: ctx.bot).resolveOutcome(market, index: index, result: result)
        try await ctx.reply("Resolved. Paid \(MarketFormat.coins(summary.paid)).")
    }
}

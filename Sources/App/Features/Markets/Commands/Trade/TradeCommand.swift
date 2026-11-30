import DiscordBM

enum TradeCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let guild = try ctx.guildId().rawValue
        _ = try await MarketConfig.requireEnabled(guild, on: ctx.db)
        let market = try await MarketLookup.find(data.requireString("market"), guild: guild, on: ctx.db)
        let outcomes = try await MarketOutcome.forMarket(market.requireID(), on: ctx.db)
        let index = try MarketLookup.outcomeIndex(data.requireString("outcome"), in: outcomes)
        guard let action = data.string("action").flatMap(TradeAction.init(rawValue:)) else { throw UserError("Pick buy or sell.") }
        guard let amount = data.double("amount") else { throw UserError("Missing amount.") }
        let request = TradeRequest(
            outcome: index,
            side: data.string("side").flatMap(ShareSide.init(rawValue:)) ?? .yes,
            action: action,
            amount: amount,
            unit: data.string("unit").flatMap(TradeUnit.init(rawValue:)) ?? .coins
        )
        let result = try await MarketTrading(bot: ctx.bot).execute(marketID: market.requireID(), guild: guild, user: ctx.userId.rawValue, request: request)
        try await ctx.reply(TradeModalView.receipt(result))
    }
}

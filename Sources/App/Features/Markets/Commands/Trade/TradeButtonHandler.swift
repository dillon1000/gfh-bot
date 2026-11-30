import DiscordBM
import Foundation

enum TradeButtonHandler {
    static func run(_ ctx: InteractionContext, _ id: CustomID) async throws {
        let (market, outcomes, index) = try await load(ctx, id)
        guard MarketAccess.canTrade(status: market.status, closesAt: market.closesAt) else { throw UserError("Trading closed.") }
        guard outcomes[index].result == nil else { throw UserError("Outcome resolved.") }
        try await ctx.modal(
            CustomID("market", TradeModalView.action, id.args),
            title: String("Trade · \(outcomes[index].label)".prefix(45)),
            TradeModalView.components(market.mode)
        )
    }

    static func submit(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {
        let guild = try ctx.guildId().rawValue
        _ = try await MarketConfig.requireEnabled(guild, on: ctx.db)
        let (market, _, index) = try await load(ctx, id)
        guard let (action, side) = data.value("action").flatMap(TradeModalView.parse(choice:)) else { throw UserError("Pick an action.") }
        let rawAmount = (data.value("amount") ?? "").replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces)
        guard let amount = Double(rawAmount) else { throw UserError("Invalid amount.") }
        let request = TradeRequest(
            outcome: index,
            side: side,
            action: action,
            amount: amount,
            unit: data.value("unit").flatMap(TradeUnit.init(rawValue:)) ?? .coins
        )
        let result = try await MarketTrading(bot: ctx.bot).execute(marketID: market.requireID(), guild: guild, user: ctx.userId.rawValue, request: request)
        try await ctx.reply(TradeModalView.receipt(result))
    }

    private static func load(_ ctx: InteractionContext, _ id: CustomID) async throws -> (Market, [MarketOutcome], Int) {
        let guild = try ctx.guildId().rawValue
        guard let uuid = id[0].flatMap(UUID.init(uuidString:)), let index = id[1].flatMap(Int.init),
              let market = try await Market.find(uuid, on: ctx.db), market.guildID == guild else {
            throw UserError("Market not found.")
        }
        let outcomes = try await MarketOutcome.forMarket(uuid, on: ctx.db)
        guard outcomes.indices.contains(index) else { throw UserError("Unknown outcome.") }
        return (market, outcomes, index)
    }
}

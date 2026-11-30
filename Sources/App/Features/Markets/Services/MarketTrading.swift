import Fluent
import Foundation

struct TradeResult: Sendable {
    let quote: TradeQuote
    let request: TradeRequest
    let label: String
    let mode: MarketMode
    let balance: Double
}

struct MarketTrading {
    let bot: Bot

    func execute(marketID: UUID, guild: String, user: String, request: TradeRequest) async throws -> TradeResult {
        let db = bot.db
        let keys = [MarketLocks.market(marketID), MarketLocks.wallet(guild: guild, user: user)]
        let result = try await MarketLocks(redis: bot.redis).with(keys) {
            try await db.transaction { tx in
                try await Self.apply(marketID: marketID, user: user, request: request, on: tx)
            }
        }
        await MarketRenderer(bot: bot).refresh(marketID)
        return result
    }

    private static func apply(marketID: UUID, user: String, request: TradeRequest, on tx: any Database) async throws -> TradeResult {
        guard let market = try await Market.find(marketID, on: tx) else { throw UserError("Market not found.") }
        guard MarketAccess.canTrade(status: market.status, closesAt: market.closesAt) else { throw UserError("Trading closed.") }
        let outcomes = try await MarketOutcome.forMarket(marketID, on: tx)
        guard outcomes.indices.contains(request.outcome) else { throw UserError("Unknown outcome.") }
        let outcome = outcomes[request.outcome]
        let outcomeID = try outcome.requireID()
        let wallet = try await MarketWallets.fetchOrCreate(guild: market.guildID, user: user, on: tx)
        let position = try await MarketPosition.query(on: tx)
            .filter(\.$outcomeID == outcomeID)
            .filter(\.$userID == user)
            .filter(\.$side == request.side)
            .first()
            ?? MarketPosition(guildID: market.guildID, marketID: marketID, outcomeID: outcomeID, userID: user, side: request.side)

        let quote = try TradeEngine.quote(MarketBook(market: market, outcomes: outcomes), request, balance: wallet.balance, held: position.shares)
        let delta = request.action == .buy ? quote.shares : -quote.shares
        switch request.side {
        case .yes: outcome.qYes += delta
        case .no: outcome.qNo += delta
        }
        switch request.action {
        case .buy:
            wallet.balance = max(0, wallet.balance - quote.cash)
            position.cost += quote.cash
            position.shares += quote.shares
        case .sell:
            let fraction = position.shares > 0 ? min(1, quote.shares / position.shares) : 1
            position.cost -= position.cost * fraction
            position.shares = max(0, position.shares - quote.shares)
            wallet.balance += quote.cash
        }
        market.volume += quote.cash
        market.dirty = true

        try await outcome.save(on: tx)
        try await position.save(on: tx)
        try await wallet.save(on: tx)
        try await market.save(on: tx)
        try await MarketPriceSnapshot.record(marketID, MarketBook(market: market, outcomes: outcomes), volume: quote.cash, on: tx)
        try await MarketLedgerEntry(
            wallet: wallet,
            kind: request.action == .buy ? .buy : .sell,
            amount: request.action == .buy ? -quote.cash : quote.cash,
            marketID: marketID,
            outcomeID: outcomeID,
            side: request.side,
            shares: quote.shares,
            probability: quote.probability
        ).create(on: tx)
        return TradeResult(quote: quote, request: request, label: outcome.label, mode: market.mode, balance: wallet.balance)
    }
}

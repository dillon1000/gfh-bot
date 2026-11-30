struct TradeRequest: Sendable, Equatable {
    var outcome: Int
    var side: ShareSide = .yes
    var action: TradeAction
    var amount: Double
    var unit: TradeUnit = .coins
}

struct TradeQuote: Sendable, Equatable {
    let shares: Double
    let cash: Double
    let probability: Double
}

enum TradeEngine {
    static let epsilon = 1e-9
    static let maxAmount = 1e9

    static func quote(_ book: MarketBook, _ request: TradeRequest, balance: Double, held: Double) throws -> TradeQuote {
        guard book.outcomes.indices.contains(request.outcome) else { throw UserError("Unknown outcome.") }
        guard book.mode.sides.contains(request.side) else { throw UserError("Yes only.") }
        guard book.outcomes[request.outcome].result == nil else { throw UserError("Outcome resolved.") }
        guard request.amount.isFinite, request.amount > 0, request.amount <= maxAmount else { throw UserError("Invalid amount.") }

        let lmsr = book.lmsr(for: request.outcome)
        let slot = book.slot(outcome: request.outcome, side: request.side)
        var shares: Double
        let cash: Double

        switch (request.action, request.unit) {
        case (.buy, .coins):
            cash = request.amount
            shares = lmsr.shares(spending: cash, on: slot)
        case (.buy, .shares):
            shares = request.amount
            cash = lmsr.cost(buying: shares, of: slot)
        case (.sell, .shares):
            guard request.amount <= held + epsilon else { throw UserError("Not enough shares.") }
            shares = min(request.amount, held)
            cash = lmsr.proceeds(selling: shares, of: slot)
        case (.sell, .coins):
            guard let needed = lmsr.shares(forProceeds: request.amount, of: slot), needed <= held + epsilon else {
                throw UserError("Not enough shares.")
            }
            shares = min(needed, held)
            cash = request.amount
        }

        if request.action == .buy {
            guard cash <= balance + epsilon else { throw UserError("Not enough coins.") }
        }
        guard shares > epsilon else { throw UserError("Amount too small.") }

        var after = book
        after.apply(outcome: request.outcome, side: request.side, shares: request.action == .buy ? shares : -shares)
        return TradeQuote(shares: shares, cash: cash, probability: after.probability(request.outcome))
    }
}

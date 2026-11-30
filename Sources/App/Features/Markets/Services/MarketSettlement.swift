import Fluent
import Foundation

struct SettlementSummary: Sendable {
    let positions: Int
    let paid: Double
}

struct MarketSettlement {
    enum Plan: Sendable {
        case results([Int: OutcomeResult])
        case refund
    }

    let bot: Bot

    func resolve(_ market: Market, winners: Set<Int>, outcomeCount: Int) async throws -> SettlementSummary {
        try market.mode.validate(winners: winners, outcomeCount: outcomeCount)
        return try await settle(market.requireID(), plan: .results(market.mode.results(winners: winners, outcomeCount: outcomeCount)))
    }

    func resolveOutcome(_ market: Market, index: Int, result: OutcomeResult) async throws -> SettlementSummary {
        guard market.mode.winnerRule == .eachOutcome else { throw UserError("Independent markets only.") }
        return try await settle(market.requireID(), plan: .results([index: result]))
    }

    func cancel(_ market: Market) async throws -> SettlementSummary {
        try await settle(market.requireID(), plan: .refund)
    }

    private func settle(_ marketID: UUID, plan: Plan) async throws -> SettlementSummary {
        let db = bot.db
        let locks = MarketLocks(redis: bot.redis)
        let summary = try await locks.with([MarketLocks.market(marketID)]) {
            guard let market = try await Market.find(marketID, on: db), !market.status.isSettled else { throw UserError("Already settled.") }
            let users = try await MarketPosition.query(on: db).filter(\.$marketID == marketID).filter(\.$settled == false).all().map(\.userID)
            let keys = Set(users).map { MarketLocks.wallet(guild: market.guildID, user: $0) }
            return try await locks.with(keys) {
                try await db.transaction { tx in try await Self.apply(marketID, plan, on: tx) }
            }
        }
        await MarketRenderer(bot: bot).refresh(marketID, force: true)
        if let market = try await Market.find(marketID, on: db), market.status.isSettled, let thread = market.threadID {
            await MarketForum(bot: bot).lock(thread: thread)
        }
        return summary
    }

    private static func apply(_ marketID: UUID, _ plan: Plan, on tx: any Database) async throws -> SettlementSummary {
        guard let market = try await Market.find(marketID, on: tx) else { throw UserError("Market not found.") }
        let outcomes = try await MarketOutcome.forMarket(marketID, on: tx)
        if case let .results(results) = plan {
            for (index, result) in results where outcomes.indices.contains(index) && outcomes[index].result == nil {
                outcomes[index].result = result
                try await outcomes[index].save(on: tx)
            }
        }
        if !plan.isRefund {
            try await MarketPriceSnapshot.record(marketID, MarketBook(market: market, outcomes: outcomes), on: tx)
        }
        let positions = try await MarketPosition.query(on: tx).filter(\.$marketID == marketID).filter(\.$settled == false).all()
        var wallets: [String: MarketWallet] = [:]
        var paid = 0.0
        var count = 0
        for position in positions {
            let amount: Double
            switch plan {
            case .refund:
                amount = position.cost
            case .results:
                guard let result = outcomes.first(where: { $0.id == position.outcomeID })?.result else { continue }
                amount = position.side.payout(shares: position.shares, result: result)
            }
            let wallet: MarketWallet
            if let cached = wallets[position.userID] {
                wallet = cached
            } else {
                wallet = try await MarketWallets.fetchOrCreate(guild: market.guildID, user: position.userID, on: tx)
            }
            wallets[position.userID] = wallet
            wallet.balance += amount
            position.settled = true
            position.payout = amount
            try await position.save(on: tx)
            if amount > 0 {
                try await MarketLedgerEntry(
                    wallet: wallet,
                    kind: plan.isRefund ? .refund : .payout,
                    amount: amount,
                    marketID: marketID,
                    outcomeID: position.outcomeID,
                    side: position.side,
                    shares: position.shares
                ).create(on: tx)
            }
            paid += amount
            count += 1
        }
        for wallet in wallets.values { try await wallet.save(on: tx) }
        if plan.isRefund {
            market.status = .cancelled
        } else if outcomes.allSatisfy({ $0.result != nil }) {
            market.status = .resolved
            market.resolvedAt = Date()
        }
        market.dirty = true
        try await market.save(on: tx)
        return SettlementSummary(positions: count, paid: paid)
    }
}

extension MarketSettlement.Plan {
    var isRefund: Bool {
        if case .refund = self { return true }
        return false
    }
}

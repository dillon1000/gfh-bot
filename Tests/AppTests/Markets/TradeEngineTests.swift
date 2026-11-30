@testable import App
import Foundation
import Testing

@Suite struct TradeEngineTests {
    let single = MarketBook(mode: .single, liquidity: 100, outcomes: [.init(label: "A"), .init(label: "B")])
    let independent = MarketBook(mode: .independent, liquidity: 100, outcomes: [.init(label: "A"), .init(label: "B", result: .yes)])

    @Test func buyWithCoins() throws {
        let quote = try TradeEngine.quote(single, TradeRequest(outcome: 0, action: .buy, amount: 10), balance: 100, held: 0)
        #expect(quote.cash == 10)
        #expect(quote.shares > 10)
        #expect(quote.probability > 0.5)
    }

    @Test func buyWithShares() throws {
        let quote = try TradeEngine.quote(single, TradeRequest(outcome: 1, action: .buy, amount: 20, unit: .shares), balance: 100, held: 0)
        #expect(quote.shares == 20)
        #expect(quote.cash > 10 && quote.cash < 20)
    }

    @Test func insufficientBalance() {
        #expect(throws: UserError.self) {
            try TradeEngine.quote(single, TradeRequest(outcome: 0, action: .buy, amount: 50), balance: 10, held: 0)
        }
    }

    @Test func sellRequiresHoldings() throws {
        #expect(throws: UserError.self) {
            try TradeEngine.quote(single, TradeRequest(outcome: 0, action: .sell, amount: 5, unit: .shares), balance: 0, held: 1)
        }
        var book = single
        book.apply(outcome: 0, side: .yes, shares: 30)
        let quote = try TradeEngine.quote(book, TradeRequest(outcome: 0, action: .sell, amount: 30, unit: .shares), balance: 0, held: 30)
        #expect(quote.shares == 30)
        #expect(abs(quote.probability - 0.5) < 1e-12)
    }

    @Test func sellForCoins() throws {
        var book = single
        book.apply(outcome: 0, side: .yes, shares: 50)
        let quote = try TradeEngine.quote(book, TradeRequest(outcome: 0, action: .sell, amount: 5), balance: 0, held: 50)
        #expect(quote.cash == 5)
        #expect(quote.shares > 0 && quote.shares < 50)
        #expect(throws: UserError.self) {
            try TradeEngine.quote(book, TradeRequest(outcome: 0, action: .sell, amount: 40), balance: 0, held: 50)
        }
    }

    @Test func noSideOnlyInIndependent() throws {
        #expect(throws: UserError.self) {
            try TradeEngine.quote(single, TradeRequest(outcome: 0, side: .no, action: .buy, amount: 5), balance: 100, held: 0)
        }
        let quote = try TradeEngine.quote(independent, TradeRequest(outcome: 0, side: .no, action: .buy, amount: 5), balance: 100, held: 0)
        #expect(quote.probability < 0.5)
    }

    @Test func resolvedOutcomeIsNotTradable() {
        #expect(throws: UserError.self) {
            try TradeEngine.quote(independent, TradeRequest(outcome: 1, action: .buy, amount: 5), balance: 100, held: 0)
        }
    }

    @Test(arguments: [0.0, -1.0, Double.nan, Double.infinity])
    func rejectsBadAmounts(amount: Double) {
        #expect(throws: UserError.self) {
            try TradeEngine.quote(single, TradeRequest(outcome: 0, action: .buy, amount: amount), balance: 100, held: 0)
        }
    }

    @Test func unknownOutcome() {
        #expect(throws: UserError.self) {
            try TradeEngine.quote(single, TradeRequest(outcome: 9, action: .buy, amount: 1), balance: 100, held: 0)
        }
    }
}

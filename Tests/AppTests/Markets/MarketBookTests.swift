@testable import App
import Foundation
import Testing

@Suite struct MarketBookTests {
    @Test func pooledProbabilitiesSumToOne() {
        let book = MarketBook(mode: .single, liquidity: 10, outcomes: [.init(label: "A", qYes: 5), .init(label: "B"), .init(label: "C", qYes: -2)])
        #expect(abs(book.probabilities.reduce(0, +) - 1) < 1e-12)
    }

    @Test func independentOutcomesAreSeparateBinaries() {
        var book = MarketBook(mode: .independent, liquidity: 10, outcomes: [.init(label: "A"), .init(label: "B")])
        #expect(book.probabilities == [0.5, 0.5])
        book.apply(outcome: 0, side: .yes, shares: 20)
        #expect(book.probability(0) > 0.5)
        #expect(book.probability(1) == 0.5)
        book.apply(outcome: 1, side: .no, shares: 20)
        #expect(book.probability(1) < 0.5)
        #expect(abs(book.price(1, .yes) + book.price(1, .no) - 1) < 1e-12)
    }

    @Test func resolvedOutcomePricesAreFinal() {
        let book = MarketBook(mode: .independent, liquidity: 10, outcomes: [.init(label: "A", result: .yes), .init(label: "B", result: .no)])
        #expect(book.probabilities == [1, 0])
    }

    @Test func addingToSingleWinnerScalesExistingPrices() {
        var book = MarketBook(mode: .single, liquidity: 50, outcomes: [.init(label: "A", qYes: 30), .init(label: "B")])
        let before = book.probabilities
        book.addOutcome("C")
        let after = book.probabilities
        #expect(abs(after[2] - 1.0 / 3) < 1e-12)
        #expect(abs(after.reduce(0, +) - 1) < 1e-12)
        #expect(abs(after[0] / after[1] - before[0] / before[1]) < 1e-9)
        #expect(abs(after[0] - before[0] * 2 / 3) < 1e-12)
    }

    @Test func addingToMultiWinnerUsesSameRule() {
        var book = MarketBook(mode: .multi, liquidity: 50, outcomes: [.init(label: "A"), .init(label: "B"), .init(label: "C")])
        book.addOutcome("D")
        #expect(book.probabilities.allSatisfy { abs($0 - 0.25) < 1e-12 })
    }

    @Test func addingToIndependentStartsAtHalf() {
        var book = MarketBook(mode: .independent, liquidity: 50, outcomes: [.init(label: "A", qYes: 40)])
        book.addOutcome("B")
        #expect(book.probability(1) == 0.5)
        #expect(book.probability(0) > 0.5)
    }

    @Test func modeSemantics() {
        #expect(MarketMode.single.sides == [.yes])
        #expect(MarketMode.multi.sides == [.yes])
        #expect(MarketMode.independent.sides == [.yes, .no])
        #expect(MarketMode.independent.minOutcomes == 1)
        #expect(MarketMode.single.minOutcomes == 2)
    }

    @Test func winnerValidation() throws {
        #expect(throws: UserError.self) { try MarketMode.single.validate(winners: [0, 1], outcomeCount: 3) }
        #expect(throws: UserError.self) { try MarketMode.single.validate(winners: [], outcomeCount: 3) }
        try MarketMode.single.validate(winners: [2], outcomeCount: 3)
        try MarketMode.multi.validate(winners: [0, 2], outcomeCount: 3)
        #expect(throws: UserError.self) { try MarketMode.multi.validate(winners: [], outcomeCount: 3) }
        try MarketMode.independent.validate(winners: [], outcomeCount: 3)
        #expect(throws: UserError.self) { try MarketMode.multi.validate(winners: [5], outcomeCount: 3) }
    }

    @Test func resultsMapWinnersToYes() {
        #expect(MarketMode.multi.results(winners: [0, 2], outcomeCount: 3) == [0: .yes, 1: .no, 2: .yes])
    }

    @Test func payoutRule() {
        #expect(ShareSide.yes.payout(shares: 12, result: .yes) == 12)
        #expect(ShareSide.yes.payout(shares: 12, result: .no) == 0)
        #expect(ShareSide.no.payout(shares: 7, result: .no) == 7)
        #expect(ShareSide.no.payout(shares: 7, result: .yes) == 0)
    }
}

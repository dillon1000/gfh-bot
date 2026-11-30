@testable import App
import Foundation
import Testing

private func close(_ a: Double, _ b: Double, _ tolerance: Double = 1e-9) -> Bool { abs(a - b) <= tolerance * max(1, abs(a), abs(b)) }

@Suite struct LMSRTests {
    @Test func freshMarketIsUniform() {
        let market = LMSR(liquidity: 100, outcomes: 4)
        #expect(market.prices.allSatisfy { close($0, 0.25) })
        #expect(close(market.cost, 100 * log(4)))
    }

    @Test(arguments: [[0.0, 0.0], [10, -5, 3], [500, 0, 0, 0], [1e6, 1e6 - 1, 0]])
    func pricesSumToOne(quantities: [Double]) {
        let market = LMSR(liquidity: 10, quantities: quantities)
        #expect(close(market.prices.reduce(0, +), 1))
        #expect(market.prices.allSatisfy { $0.isFinite && $0 >= 0 })
    }

    @Test func extremeQuantitiesStayFinite() {
        let market = LMSR(liquidity: 1, quantities: [100_000, 0, -100_000])
        #expect(market.cost.isFinite)
        #expect(close(market.price(0), 1))
        #expect(market.cost(buying: 5, of: 1).isFinite)
        #expect(market.shares(spending: 1000, on: 2).isFinite)
    }

    @Test func buyCostMatchesCostDifference() {
        let market = LMSR(liquidity: 50, quantities: [12, -3, 7])
        for shares in [0.001, 1, 25, 400, -10] {
            let expected = market.buying(shares, of: 1).cost - market.cost
            #expect(close(market.cost(buying: shares, of: 1), expected, 1e-7))
        }
    }

    @Test func largeBuyDoesNotOverflow() {
        let market = LMSR(liquidity: 1, outcomes: 2)
        let cost = market.cost(buying: 5000, of: 0)
        #expect(cost.isFinite)
        #expect(close(cost, 5000 - log(2), 1e-9))
    }

    @Test(arguments: [0.01, 1.0, 50.0, 1000.0, 1e6])
    func spendInverse(amount: Double) {
        let market = LMSR(liquidity: 25, quantities: [5, 40, -2])
        let shares = market.shares(spending: amount, on: 2)
        #expect(shares > 0)
        #expect(close(market.cost(buying: shares, of: 2), amount, 1e-8))
    }

    @Test func proceedsInverse() {
        let market = LMSR(liquidity: 30, quantities: [80, 0])
        for amount in [0.5, 10, 40] {
            guard let shares = market.shares(forProceeds: amount, of: 0) else {
                Issue.record("expected shares for \(amount)")
                continue
            }
            #expect(close(market.proceeds(selling: shares, of: 0), amount, 1e-8))
        }
        #expect(market.shares(forProceeds: market.maxProceeds(of: 0) + 1, of: 0) == nil)
    }

    @Test func roundTripIsFree() {
        let market = LMSR(liquidity: 40, quantities: [3, 9])
        let paid = market.cost(buying: 17, of: 0)
        let received = market.buying(17, of: 0).proceeds(selling: 17, of: 0)
        #expect(close(paid, received))
    }

    @Test func buyingRaisesPrice() {
        let market = LMSR(liquidity: 100, outcomes: 3)
        let after = market.buying(50, of: 0)
        #expect(after.price(0) > market.price(0))
        #expect(after.price(1) < market.price(1))
    }

    @Test func makerLossIsBounded() {
        let market = LMSR(liquidity: 100, outcomes: 5)
        let shares = 10_000.0
        let collected = market.cost(buying: shares, of: 3)
        #expect(shares - collected <= market.worstCaseLoss + 1e-9)
    }

    @Test func addingOutcomeKeepsRatiosAndSetsEntryPrice() {
        let market = LMSR(liquidity: 20, quantities: [10, 0, -4])
        let before = market.prices
        let after = market.adding(probability: 0.25)
        #expect(after.quantities.count == 4)
        #expect(close(after.price(3), 0.25))
        #expect(close(after.prices.reduce(0, +), 1))
        for i in 0..<3 { #expect(close(after.price(i), before[i] * 0.75)) }
        #expect(close(after.price(0) / after.price(1), before[0] / before[1]))
        #expect(close(after.cost - market.cost, -20 * log(0.75)))
    }
}

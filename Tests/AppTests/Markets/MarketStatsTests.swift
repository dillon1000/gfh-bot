@testable import App
import Foundation
import Testing

@Suite struct MarketStatsTests {
    @Test func forecastRecordUsesLastForecastPerOutcome() {
        let samples = [
            ForecastSample(market: "m1", outcome: "a", probability: 0.4, cash: -10, resolvedYes: true),
            ForecastSample(market: "m1", outcome: "a", probability: 0.8, cash: -20, resolvedYes: true),
            ForecastSample(market: "m1", outcome: "a", probability: nil, cash: 45, resolvedYes: true),
            ForecastSample(market: "m2", outcome: "b", probability: 0.7, cash: -15, resolvedYes: false),
        ]
        let record = ForecastRecord(samples: samples)
        #expect(record.markets == 2)
        #expect(record.forecasts == 2)
        #expect(record.pnl == 0)
        #expect(record.accuracy == 0.5)
        #expect(abs(record.brier! - (0.04 + 0.49) / 2) < 1e-12)
    }

    @Test func emptyRecord() {
        let record = ForecastRecord(samples: [])
        #expect(record.markets == 0)
        #expect(record.accuracy == nil)
        #expect(record.brier == nil)
    }

    @Test func coinFlipForecastsAreExcludedFromAccuracy() {
        let record = ForecastRecord(samples: [ForecastSample(market: "m", outcome: "o", probability: 0.5, cash: 0, resolvedYes: true)])
        #expect(record.accuracy == nil)
        #expect(record.brier == 0.25)
    }

    @Test func leaderboardRanking() {
        let entries = [
            LeaderboardEntry(userID: "a", balance: 500, holdings: 900, deposited: 1000),
            LeaderboardEntry(userID: "b", balance: 1200, holdings: 0, deposited: 1500),
            LeaderboardEntry(userID: "c", balance: 800, holdings: 100, deposited: 600),
        ]
        #expect(Leaderboard.rank(entries, by: .balance).map(\.userID) == ["b", "c", "a"])
        #expect(Leaderboard.rank(entries, by: .networth).map(\.userID) == ["a", "b", "c"])
        #expect(Leaderboard.rank(entries, by: .profit).map(\.userID) == ["a", "c", "b"])
        #expect(Leaderboard.rank(entries, by: .profit, limit: 1).count == 1)
    }

    @Test func formatting() {
        #expect(MarketFormat.number(1234567.891) == "1,234,567.89")
        #expect(MarketFormat.number(-0.001) == "0.00")
        #expect(MarketFormat.number(-42.5) == "-42.50")
        #expect(MarketFormat.signed(12) == "+🪙 12.00")
        #expect(MarketFormat.signed(-3.5) == "-🪙 3.50")
        #expect(MarketFormat.percent(0.625) == "62.5%")
        #expect(MarketFormat.bar(0.62) == "▰▰▰▰▰▰▱▱▱▱")
        #expect(MarketFormat.bar(1.4) == "▰▰▰▰▰▰▰▰▰▰")
    }

    @Test func access() throws {
        #expect(MarketAccess.requiresManageServer(["config", "set"]))
        #expect(MarketAccess.requiresManageServer(["grant"]))
        #expect(MarketAccess.requiresManageServer(["resolve"]))
        #expect(!MarketAccess.requiresManageServer(["trade"]))
        #expect(!MarketAccess.requiresManageServer(["portfolio"]))
        #expect(MarketAccess.autocompleteStatuses("trade") == [.open])
        #expect(MarketAccess.autocompleteStatuses("view") == Set(MarketStatus.allCases))
        let now = Date()
        #expect(MarketAccess.canTrade(status: .open, closesAt: now.addingTimeInterval(60), now: now))
        #expect(!MarketAccess.canTrade(status: .open, closesAt: now.addingTimeInterval(-1), now: now))
        #expect(!MarketAccess.canTrade(status: .paused, closesAt: now.addingTimeInterval(60), now: now))
        #expect(try MarketAccess.toggledPause(.open) == .paused)
        #expect(try MarketAccess.toggledPause(.paused) == .open)
        #expect(throws: UserError.self) { try MarketAccess.toggledPause(.resolved) }
    }

    @Test func commandDefinitionValidates() {
        let definition = MarketCommand.definition
        #expect(definition.validate().isEmpty)
        #expect((definition.options ?? []).count <= 25)
    }
}

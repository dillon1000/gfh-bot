import Foundation

struct MarketChartOutcome: Sendable, Equatable {
    var label: String
    var probability: Double
    var result: OutcomeResult?
}

struct MarketChartInput: Sendable {
    var title: String
    var outcomes: [MarketChartOutcome]
    var history: [MarketPricePoint]
    var stats: [ChartStat]
    var start: Date
    var end: Date
    var footer: String
    var generatedAt: Date
}

extension MarketChartInput {
    init(market: Market, book: MarketBook, history: [MarketPricePoint], trades: Int, now: Date) {
        let end = market.resolvedAt ?? (market.status == .open || market.status == .paused ? now : min(now, market.closesAt))
        let start = min(market.createdAt ?? history.first?.at ?? end, end.addingTimeInterval(-60))
        let outcomes = book.outcomes.indices.map { index in
            MarketChartOutcome(label: book.outcomes[index].label, probability: book.probability(index), result: book.outcomes[index].result)
        }
        self.init(
            title: market.question,
            outcomes: outcomes,
            history: history,
            stats: Self.stats(market, trades: trades),
            start: start,
            end: end,
            footer: "Market #\(market.number) · \(market.mode.label)",
            generatedAt: now
        )
    }

    static func stats(_ market: Market, trades: Int) -> [ChartStat] {
        let status: ChartStat
        switch market.status {
        case .open: status = ChartStat(icon: .clock, value: "Open", label: "· Closes \(ChartDates.day(market.closesAt))", color: "#57f287")
        case .paused: status = ChartStat(icon: .clock, value: "Paused", label: "", color: "#fee75c")
        case .closed: status = ChartStat(icon: .clock, value: "Closed", label: "· \(ChartDates.day(market.closesAt))", color: "#fee75c")
        case .resolved: status = ChartStat(icon: .check, value: "Resolved", label: market.resolvedAt.map { "· \(ChartDates.day($0))" } ?? "", color: "#57f287")
        case .cancelled: status = ChartStat(icon: .clock, value: "Cancelled", label: "", color: "#ed4245")
        }
        return [
            ChartStat(icon: .coins, value: MarketFormat.number(market.volume), label: "Volume"),
            ChartStat(icon: .swap, value: "\(trades)", label: trades == 1 ? "Trade" : "Trades"),
            status,
        ]
    }
}

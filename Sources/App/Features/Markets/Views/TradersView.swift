struct TraderRow: Sendable, Equatable {
    let userID: String
    let value: Double
    let shares: [String]
}

enum TradersView {
    static func rows(_ holdings: [MarketHolding], limit: Int = 10) -> [TraderRow] {
        let grouped = Dictionary(grouping: holdings) { $0.position.userID }
        let rows: [TraderRow] = grouped.map { user, items in
            TraderRow(userID: user, value: items.reduce(0) { $0 + $1.value }, shares: items.map(describe))
        }
        let sorted = rows.sorted { $0.value == $1.value ? $0.userID < $1.userID : $0.value > $1.value }
        return Array(sorted.prefix(limit))
    }

    static func describe(_ item: MarketHolding) -> String {
        let side = item.market.mode.sides.count > 1 ? " \(item.position.side.label)" : ""
        return "\(item.outcome.label)\(side) \(MarketFormat.number(item.position.shares))"
    }

    static func render(_ market: Market, _ rows: [TraderRow]) -> UIMessage {
        let body = rows.isEmpty ? "No holders." : rows.enumerated().map { rank, row in
            "\(rank + 1). <@\(row.userID)> · \(MarketFormat.coins(row.value))\n-# \(row.shares.joined(separator: " · "))"
        }.joined(separator: "\n")
        return [UI.container([UI.text("## Traders\n-# \(market.title)\n\(body)")])]
    }
}

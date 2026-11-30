enum LeaderboardView {
    static func render(_ entries: [LeaderboardEntry], metric: LeaderboardMetric) -> UIMessage {
        let body = entries.isEmpty ? "No traders." : entries.enumerated().map { rank, entry in
            let score = metric == .profit ? MarketFormat.signed(entry.profit) : MarketFormat.coins(entry.score(metric))
            return "\(rank + 1). <@\(entry.userID)> · \(score)"
        }.joined(separator: "\n")
        return [UI.container([UI.text("## \(metric.label)\n\(body)")])]
    }
}

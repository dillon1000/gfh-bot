enum LeaderboardMetric: String, Sendable, CaseIterable {
    case networth, balance, profit

    var label: String {
        switch self {
        case .networth: "Net worth"
        case .balance: "Balance"
        case .profit: "Profit"
        }
    }
}

struct LeaderboardEntry: Sendable, Equatable {
    let userID: String
    let balance: Double
    let holdings: Double
    let deposited: Double

    var netWorth: Double { balance + holdings }
    var profit: Double { netWorth - deposited }

    func score(_ metric: LeaderboardMetric) -> Double {
        switch metric {
        case .networth: netWorth
        case .balance: balance
        case .profit: profit
        }
    }
}

enum Leaderboard {
    static func rank(_ entries: [LeaderboardEntry], by metric: LeaderboardMetric, limit: Int = 10) -> [LeaderboardEntry] {
        Array(entries.sorted {
            let (a, b) = ($0.score(metric), $1.score(metric))
            return a == b ? $0.userID < $1.userID : a > b
        }.prefix(limit))
    }
}

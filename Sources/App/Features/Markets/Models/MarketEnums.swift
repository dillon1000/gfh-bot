import DiscordBM

enum MarketStatus: String, Codable, Sendable, CaseIterable {
    case open, paused, closed, resolved, cancelled

    var isSettled: Bool { self == .resolved || self == .cancelled }

    var label: String {
        switch self {
        case .open: "Open"
        case .paused: "Paused"
        case .closed: "Closed"
        case .resolved: "Resolved"
        case .cancelled: "Cancelled"
        }
    }
}

enum ShareSide: String, Codable, Sendable, CaseIterable {
    case yes, no

    var label: String { self == .yes ? "Yes" : "No" }

    func payout(shares: Double, result: OutcomeResult) -> Double {
        rawValue == result.rawValue ? shares * MarketMode.winningSharePayout : 0
    }
}

enum OutcomeResult: String, Codable, Sendable {
    case yes, no
}

enum LedgerKind: String, Codable, Sendable {
    case start, grant, buy, sell, payout, refund
}

enum TradeAction: String, Codable, Sendable {
    case buy, sell
}

enum TradeUnit: String, Codable, Sendable {
    case coins, shares
}

enum OutcomeButtonStyle: String, Codable, Sendable, CaseIterable {
    case primary, secondary, success, danger

    var discord: Interaction.ActionRow.Button.NonLinkStyle {
        switch self {
        case .primary: .primary
        case .secondary: .secondary
        case .success: .success
        case .danger: .danger
        }
    }
}

import Foundation

enum MarketAccess {
    static let adminSubcommands: Set<String> = [
        "config", "create", "edit", "add-outcomes", "pause-trading", "resolve", "resolve-outcome", "cancel", "grant",
    ]

    static func requiresManageServer(_ path: [String]) -> Bool {
        path.first.map(adminSubcommands.contains) ?? false
    }

    static func autocompleteStatuses(_ subcommand: String?) -> Set<MarketStatus> {
        switch subcommand {
        case "trade": [.open]
        case "pause-trading": [.open, .paused]
        case "edit", "add-outcomes", "resolve", "resolve-outcome", "cancel": [.open, .paused, .closed]
        default: Set(MarketStatus.allCases)
        }
    }

    static func canTrade(status: MarketStatus, closesAt: Date, now: Date = Date()) -> Bool {
        status == .open && closesAt > now
    }

    static func toggledPause(_ status: MarketStatus) throws -> MarketStatus {
        switch status {
        case .open: .paused
        case .paused: .open
        default: throw UserError("Market is \(status.label.lowercased()).")
        }
    }
}

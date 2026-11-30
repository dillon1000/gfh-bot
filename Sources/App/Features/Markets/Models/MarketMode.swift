enum MarketMode: String, Codable, Sendable, CaseIterable {
    case single
    case multi
    case independent

    enum Pricing: Sendable { case pooled, perOutcome }
    enum WinnerRule: Sendable { case exactlyOne, atLeastOne, eachOutcome }

    static let winningSharePayout = 1.0
    static let maxOutcomes = 20

    var pricing: Pricing { self == .independent ? .perOutcome : .pooled }

    var winnerRule: WinnerRule {
        switch self {
        case .single: .exactlyOne
        case .multi: .atLeastOne
        case .independent: .eachOutcome
        }
    }

    var sides: [ShareSide] { pricing == .pooled ? [.yes] : [.yes, .no] }

    var minOutcomes: Int { pricing == .pooled ? 2 : 1 }

    var label: String {
        switch self {
        case .single: "Single"
        case .multi: "Multi"
        case .independent: "Independent"
        }
    }

    func validate(winners: Set<Int>, outcomeCount: Int) throws {
        guard winners.allSatisfy({ (0..<outcomeCount).contains($0) }) else { throw UserError("Unknown outcome.") }
        switch winnerRule {
        case .exactlyOne: guard winners.count == 1 else { throw UserError("Pick one winner.") }
        case .atLeastOne: guard !winners.isEmpty else { throw UserError("Pick a winner.") }
        case .eachOutcome: break
        }
    }

    func results(winners: Set<Int>, outcomeCount: Int) -> [Int: OutcomeResult] {
        Dictionary(uniqueKeysWithValues: (0..<outcomeCount).map { ($0, winners.contains($0) ? .yes : .no) })
    }
}

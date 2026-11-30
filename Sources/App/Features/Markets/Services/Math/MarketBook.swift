struct OutcomeState: Sendable, Equatable {
    var label: String
    var qYes: Double = 0
    var qNo: Double = 0
    var result: OutcomeResult? = nil
}

struct MarketBook: Sendable, Equatable {
    let mode: MarketMode
    let liquidity: Double
    var outcomes: [OutcomeState]

    func lmsr(for outcome: Int) -> LMSR {
        switch mode.pricing {
        case .pooled: LMSR(liquidity: liquidity, quantities: outcomes.map(\.qYes))
        case .perOutcome: LMSR(liquidity: liquidity, quantities: [outcomes[outcome].qYes, outcomes[outcome].qNo])
        }
    }

    func slot(outcome: Int, side: ShareSide) -> Int {
        switch mode.pricing {
        case .pooled: outcome
        case .perOutcome: side == .yes ? 0 : 1
        }
    }

    func probability(_ outcome: Int) -> Double {
        if let result = outcomes[outcome].result { return result == .yes ? 1 : 0 }
        return lmsr(for: outcome).price(slot(outcome: outcome, side: .yes))
    }

    func price(_ outcome: Int, _ side: ShareSide) -> Double {
        side == .yes ? probability(outcome) : 1 - probability(outcome)
    }

    var probabilities: [Double] { outcomes.indices.map(probability) }

    mutating func apply(outcome: Int, side: ShareSide, shares: Double) {
        switch side {
        case .yes: outcomes[outcome].qYes += shares
        case .no: outcomes[outcome].qNo += shares
        }
    }

    mutating func addOutcome(_ label: String) {
        switch mode.pricing {
        case .pooled:
            let entry = 1 / Double(outcomes.count + 1)
            let next = LMSR(liquidity: liquidity, quantities: outcomes.map(\.qYes)).adding(probability: entry)
            outcomes.append(OutcomeState(label: label, qYes: next.quantities[outcomes.count]))
        case .perOutcome:
            outcomes.append(OutcomeState(label: label))
        }
    }
}

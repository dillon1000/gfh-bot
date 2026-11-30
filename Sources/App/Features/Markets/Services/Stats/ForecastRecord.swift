struct ForecastSample: Sendable, Equatable {
    let market: String
    let outcome: String
    let probability: Double?
    let cash: Double
    let resolvedYes: Bool
}

struct ForecastRecord: Sendable, Equatable {
    let markets: Int
    let forecasts: Int
    let pnl: Double
    let accuracy: Double?
    let brier: Double?

    init(samples: [ForecastSample]) {
        markets = Set(samples.map(\.market)).count
        pnl = samples.reduce(0) { $0 + $1.cash }
        var last: [String: (probability: Double, yes: Bool)] = [:]
        for sample in samples {
            if let probability = sample.probability { last[sample.outcome] = (probability, sample.resolvedYes) }
        }
        let finals = Array(last.values)
        forecasts = finals.count
        brier = finals.isEmpty ? nil : finals.reduce(0) { $0 + ($1.probability - ($1.yes ? 1 : 0)) * ($1.probability - ($1.yes ? 1 : 0)) } / Double(finals.count)
        let decisive = finals.filter { $0.probability != 0.5 }
        accuracy = decisive.isEmpty ? nil : Double(decisive.filter { ($0.probability > 0.5) == $0.yes }.count) / Double(decisive.count)
    }
}

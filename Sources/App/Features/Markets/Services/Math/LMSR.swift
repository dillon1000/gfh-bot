import Foundation

struct LMSR: Sendable, Equatable {
    let liquidity: Double
    private(set) var quantities: [Double]

    init(liquidity: Double, quantities: [Double]) {
        precondition(liquidity > 0 && !quantities.isEmpty)
        self.liquidity = liquidity
        self.quantities = quantities
    }

    init(liquidity: Double, outcomes: Int) {
        self.init(liquidity: liquidity, quantities: Array(repeating: 0, count: outcomes))
    }

    static func logSumExp(_ values: [Double]) -> Double {
        guard let peak = values.max(), peak.isFinite else { return values.max() ?? -.infinity }
        return peak + log(values.reduce(0) { $0 + exp($1 - peak) })
    }

    private var scaled: [Double] { quantities.map { $0 / liquidity } }

    var cost: Double { liquidity * Self.logSumExp(scaled) }

    var prices: [Double] {
        let values = scaled
        let peak = values.max() ?? 0
        let weights = values.map { exp($0 - peak) }
        let total = weights.reduce(0, +)
        return weights.map { $0 / total }
    }

    func price(_ outcome: Int) -> Double { prices[outcome] }

    func logPrice(_ outcome: Int) -> Double { scaled[outcome] - Self.logSumExp(scaled) }

    static func logAddExp(_ a: Double, _ b: Double) -> Double {
        let peak = max(a, b)
        guard peak.isFinite else { return peak }
        return peak + log1p(exp(min(a, b) - peak))
    }

    var worstCaseLoss: Double { liquidity * log(Double(quantities.count)) }

    func cost(buying shares: Double, of outcome: Int) -> Double {
        let p = price(outcome)
        let x = shares / liquidity
        if x > 0 { return liquidity * (x + Self.logAddExp(logPrice(outcome), log1p(-p) - x)) }
        return liquidity * log1p(p * expm1(x))
    }

    func proceeds(selling shares: Double, of outcome: Int) -> Double {
        -cost(buying: -shares, of: outcome)
    }

    func shares(spending amount: Double, on outcome: Int) -> Double {
        let p = price(outcome)
        return amount - liquidity * logPrice(outcome) + liquidity * log1p(-(1 - p) * exp(-amount / liquidity))
    }

    func maxProceeds(of outcome: Int) -> Double {
        -liquidity * log1p(-price(outcome))
    }

    func shares(forProceeds amount: Double, of outcome: Int) -> Double? {
        guard amount < maxProceeds(of: outcome) else { return nil }
        let p = price(outcome)
        return -liquidity * log1p(expm1(-amount / liquidity) / p)
    }

    func buying(_ shares: Double, of outcome: Int) -> LMSR {
        var next = self
        next.quantities[outcome] += shares
        return next
    }

    func adding(probability: Double) -> LMSR {
        precondition(probability > 0 && probability < 1)
        var next = self
        next.quantities.append(liquidity * (Self.logSumExp(scaled) + log(probability / (1 - probability))))
        return next
    }
}

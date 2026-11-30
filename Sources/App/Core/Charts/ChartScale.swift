import Foundation

struct ChartScale: Sendable, Equatable {
    var domain: (lower: Double, upper: Double)
    var range: (lower: Double, upper: Double)

    init(domain: (Double, Double), range: (Double, Double)) {
        self.domain = domain
        self.range = range
    }

    init(dates: (Date, Date), range: (Double, Double)) {
        self.init(domain: (dates.0.timeIntervalSince1970, dates.1.timeIntervalSince1970), range: range)
    }

    func callAsFunction(_ value: Double) -> Double {
        let span = domain.upper - domain.lower
        guard span != 0 else { return range.lower }
        return range.lower + (value - domain.lower) / span * (range.upper - range.lower)
    }

    func callAsFunction(_ date: Date) -> Double {
        self(date.timeIntervalSince1970)
    }

    static func == (lhs: ChartScale, rhs: ChartScale) -> Bool {
        lhs.domain == rhs.domain && lhs.range == rhs.range
    }
}

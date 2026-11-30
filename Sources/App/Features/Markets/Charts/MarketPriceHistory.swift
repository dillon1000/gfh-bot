import Foundation

struct MarketPricePoint: Sendable, Equatable {
    var at: Date
    var probabilities: [Double]
    var volume: Double
}

enum MarketPriceHistory {
    static let maxPoints = 400
    static let volumeBars = 60

    static func series(_ points: [MarketPricePoint], outcome: Int, current: Double, start: Date, end: Date) -> [ChartSample] {
        var samples = points
            .filter { $0.probabilities.indices.contains(outcome) && $0.at <= end }
            .map { ChartSample(date: max(start, $0.at), value: $0.probabilities[outcome]) }
        if samples.isEmpty { samples.append(ChartSample(date: start, value: current)) }
        samples = ChartBuckets.thin(samples, limit: maxPoints)
        samples.append(ChartSample(date: end, value: current))
        return samples
    }

    static func volume(_ points: [MarketPricePoint], start: Date, end: Date) -> [Double] {
        ChartBuckets.sum(points.map { ChartSample(date: max(start, $0.at), value: $0.volume) }, start: start, end: end, count: volumeBars)
    }
}

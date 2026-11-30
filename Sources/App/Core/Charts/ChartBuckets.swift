import Foundation

enum ChartBuckets {
    static func edges(start: Date, end: Date, count: Int) -> [Date] {
        let span = end.timeIntervalSince(start)
        return (0...max(1, count)).map { start.addingTimeInterval(span * Double($0) / Double(max(1, count))) }
    }

    static func index(of date: Date, start: Date, end: Date, count: Int) -> Int? {
        let span = end.timeIntervalSince(start)
        guard count > 0, span > 0, date >= start, date <= end else { return nil }
        return min(count - 1, Int(date.timeIntervalSince(start) / span * Double(count)))
    }

    static func sum(_ samples: [ChartSample], start: Date, end: Date, count: Int) -> [Double] {
        var totals = Array(repeating: 0.0, count: max(0, count))
        for sample in samples {
            guard let index = index(of: sample.date, start: start, end: end, count: count) else { continue }
            totals[index] += sample.value
        }
        return totals
    }

    static func thin<T>(_ items: [T], limit: Int) -> [T] {
        guard limit > 1, items.count > limit else { return items }
        let stride = Double(items.count - 1) / Double(limit - 1)
        return (0..<limit).map { items[Int((Double($0) * stride).rounded())] }
    }
}

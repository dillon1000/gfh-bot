import Foundation

struct ChartPoint: Sendable, Equatable {
    var x: Double
    var y: Double
}

struct ChartFrame: Sendable, Equatable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double

    var maxX: Double { x + width }
    var maxY: Double { y + height }
}

struct ChartSample: Sendable, Equatable {
    var date: Date
    var value: Double
}

enum ChartPath {
    static func line(_ points: [ChartPoint]) -> String {
        points.enumerated().map { index, point in
            "\(index == 0 ? "M" : "L")\(SVGCanvas.number(point.x)) \(SVGCanvas.number(point.y))"
        }.joined(separator: " ")
    }

    static func step(_ points: [ChartPoint]) -> String {
        guard let first = points.first else { return "" }
        var expanded = [first]
        for point in points.dropFirst() {
            if let last = expanded.last, last.y != point.y { expanded.append(ChartPoint(x: point.x, y: last.y)) }
            expanded.append(point)
        }
        return line(expanded)
    }
}

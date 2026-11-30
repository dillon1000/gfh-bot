enum ChartIcon: Sendable {
    case people, clock, target, coins, swap, check, lock

    func svg(at c: ChartPoint, color: String) -> String {
        let x = c.x, y = c.y
        let n = SVGCanvas.number
        let stroke = "fill=\"none\" stroke=\"\(color)\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\""
        switch self {
        case .people:
            return "<circle cx=\"\(n(x - 2))\" cy=\"\(n(y - 4))\" r=\"3.4\" \(stroke)/>"
                + "<path d=\"M\(n(x - 8.5)) \(n(y + 7.5)) a6.5 6 0 0 1 13 0\" \(stroke)/>"
                + "<path d=\"M\(n(x + 4)) \(n(y - 7.2)) a3.3 3.3 0 0 1 0 6.4 M\(n(x + 6.5)) \(n(y + 1.8)) a6 6 0 0 1 2.5 5.7\" \(stroke)/>"
        case .clock:
            return "<circle cx=\"\(n(x))\" cy=\"\(n(y))\" r=\"8\" \(stroke)/><path d=\"M\(n(x)) \(n(y - 4.5)) V\(n(y)) L\(n(x + 3.2)) \(n(y + 2.2))\" \(stroke)/>"
        case .target:
            return "<circle cx=\"\(n(x))\" cy=\"\(n(y))\" r=\"8\" \(stroke)/><circle cx=\"\(n(x))\" cy=\"\(n(y))\" r=\"4.2\" \(stroke)/><circle cx=\"\(n(x))\" cy=\"\(n(y))\" r=\"1.4\" fill=\"\(color)\"/>"
        case .coins:
            return "<ellipse cx=\"\(n(x))\" cy=\"\(n(y - 4.5))\" rx=\"7.5\" ry=\"3\" \(stroke)/>"
                + "<path d=\"M\(n(x - 7.5)) \(n(y - 4.5)) V\(n(y + 4.5)) a7.5 3 0 0 0 15 0 V\(n(y - 4.5)) M\(n(x - 7.5)) \(n(y)) a7.5 3 0 0 0 15 0\" \(stroke)/>"
        case .swap:
            return "<path d=\"M\(n(x - 7)) \(n(y - 3.5)) H\(n(x + 7)) L\(n(x + 3.5)) \(n(y - 7)) M\(n(x + 7)) \(n(y + 3.5)) H\(n(x - 7)) L\(n(x - 3.5)) \(n(y + 7))\" \(stroke)/>"
        case .check:
            return "<circle cx=\"\(n(x))\" cy=\"\(n(y))\" r=\"8\" \(stroke)/><path d=\"M\(n(x - 3.8)) \(n(y + 0.2)) L\(n(x - 1)) \(n(y + 3)) L\(n(x + 4)) \(n(y - 2.8))\" \(stroke)/>"
        case .lock:
            return "<rect x=\"\(n(x - 6.5))\" y=\"\(n(y - 1.5))\" width=\"13\" height=\"9.5\" rx=\"2\" \(stroke)/><path d=\"M\(n(x - 4)) \(n(y - 1.5)) V\(n(y - 4.5)) a4 4 0 0 1 8 0 V\(n(y - 1.5))\" \(stroke)/>"
        }
    }
}

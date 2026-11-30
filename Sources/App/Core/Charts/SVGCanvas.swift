import Foundation

struct ChartSpan: Sendable {
    var text: String
    var fill: String = ChartTheme.text
    var weight: Int = 400
}

struct SVGCanvas: Sendable {
    enum Anchor: String { case start, middle, end }

    let width: Double
    let height: Double
    private(set) var elements: [String] = []

    init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }

    static func number(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        return rounded == rounded.rounded() ? String(Int(rounded)) : String(format: "%.1f", rounded)
    }

    mutating func add(_ element: String) {
        elements.append(element)
    }

    mutating func rect(_ frame: ChartFrame, fill: String, radius: Double = 0, stroke: String? = nil, opacity: Double? = nil) {
        var attrs = "x=\"\(Self.number(frame.x))\" y=\"\(Self.number(frame.y))\" width=\"\(Self.number(max(0, frame.width)))\" height=\"\(Self.number(max(0, frame.height)))\" fill=\"\(fill)\""
        if radius > 0 { attrs += " rx=\"\(Self.number(radius))\"" }
        if let stroke { attrs += " stroke=\"\(stroke)\" stroke-width=\"1\"" }
        if let opacity { attrs += " opacity=\"\(String(format: "%.2f", opacity))\"" }
        add("<rect \(attrs)/>")
    }

    mutating func line(_ from: ChartPoint, _ to: ChartPoint, stroke: String, width: Double = 1, dash: String? = nil) {
        var attrs = "x1=\"\(Self.number(from.x))\" y1=\"\(Self.number(from.y))\" x2=\"\(Self.number(to.x))\" y2=\"\(Self.number(to.y))\" stroke=\"\(stroke)\" stroke-width=\"\(Self.number(width))\""
        if let dash { attrs += " stroke-dasharray=\"\(dash)\"" }
        add("<line \(attrs)/>")
    }

    mutating func path(_ d: String, stroke: String, width: Double, fill: String = "none", opacity: Double = 1) {
        guard !d.isEmpty else { return }
        add("<path d=\"\(d)\" fill=\"\(fill)\" stroke=\"\(stroke)\" stroke-width=\"\(Self.number(width))\" stroke-linejoin=\"round\" stroke-linecap=\"round\" opacity=\"\(String(format: "%.2f", opacity))\"/>")
    }

    mutating func circle(_ center: ChartPoint, radius: Double, fill: String, stroke: String? = nil, strokeWidth: Double = 2) {
        var attrs = "cx=\"\(Self.number(center.x))\" cy=\"\(Self.number(center.y))\" r=\"\(Self.number(radius))\" fill=\"\(fill)\""
        if let stroke { attrs += " stroke=\"\(stroke)\" stroke-width=\"\(Self.number(strokeWidth))\"" }
        add("<circle \(attrs)/>")
    }

    mutating func text(_ spans: [ChartSpan], at point: ChartPoint, size: Double, anchor: Anchor = .start, spacing: Double? = nil) {
        let body = spans.map { span in
            "<tspan fill=\"\(span.fill)\" font-weight=\"\(span.weight)\">\(ChartText.escape(span.text))</tspan>"
        }.joined()
        let tracking = spacing.map { " letter-spacing=\"\(Self.number($0))\"" } ?? ""
        add("<text x=\"\(Self.number(point.x))\" y=\"\(Self.number(point.y))\" font-size=\"\(Self.number(size))\" text-anchor=\"\(anchor.rawValue)\" xml:space=\"preserve\"\(tracking)>\(body)</text>")
    }

    mutating func text(_ text: String, at point: ChartPoint, size: Double, fill: String = ChartTheme.text, weight: Int = 400, anchor: Anchor = .start, spacing: Double? = nil) {
        self.text([ChartSpan(text: text, fill: fill, weight: weight)], at: point, size: size, anchor: anchor, spacing: spacing)
    }

    func render() -> String {
        let w = Self.number(width), h = Self.number(height)
        return "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"\(w)\" height=\"\(h)\" viewBox=\"0 0 \(w) \(h)\" font-family=\"\(ChartTheme.font)\">"
            + elements.joined() + "</svg>"
    }
}

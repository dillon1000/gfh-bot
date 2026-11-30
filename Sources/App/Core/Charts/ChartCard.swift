struct ChartStat: Sendable {
    var icon: ChartIcon
    var value: String
    var label: String
    var color: String = ChartTheme.text
}

struct ChartCard: Sendable {
    static let width: Double = 1200
    static let inset: Double = 18
    static let padding: Double = 60
    static let statsWidth: Double = 290

    var title: String
    var subtitle: String
    var stats: [ChartStat]
    var footerLeft: String
    var footerRight: String

    var contentTop: Double { max(168, 76 + Double(stats.count) * 34 + 26) }
    var contentLeft: Double { Self.padding }
    var contentWidth: Double { Self.width - 2 * Self.padding }

    func canvas(contentHeight: Double) -> SVGCanvas {
        let width = Self.width
        let height = contentTop + contentHeight + 96
        var canvas = SVGCanvas(width: width, height: height)
        canvas.rect(ChartFrame(x: 0, y: 0, width: width, height: height), fill: ChartTheme.background)
        canvas.rect(ChartFrame(x: Self.inset, y: Self.inset, width: width - 2 * Self.inset, height: height - 2 * Self.inset), fill: ChartTheme.card, radius: 22, stroke: ChartTheme.border)

        let titleWidth = contentWidth - Self.statsWidth - 30
        canvas.text(ChartText.fit(title, width: titleWidth, size: 34, bold: true), at: ChartPoint(x: Self.padding, y: 96), size: 34, weight: 700)
        canvas.text(ChartText.fit(subtitle, width: titleWidth, size: 18), at: ChartPoint(x: Self.padding, y: 132), size: 18, fill: ChartTheme.muted)

        let statsX = width - Self.padding - Self.statsWidth
        for (index, stat) in stats.enumerated() {
            let y = 82 + Double(index) * 34
            canvas.add(stat.icon.svg(at: ChartPoint(x: statsX + 9, y: y - 6), color: ChartTheme.muted))
            let label = ChartText.fit(stat.label, width: Self.statsWidth - 34 - ChartText.width(stat.value, size: 17, bold: true), size: 17)
            canvas.text([
                ChartSpan(text: stat.value, fill: stat.color, weight: 700),
                ChartSpan(text: label.isEmpty ? "" : " " + label, fill: ChartTheme.muted),
            ], at: ChartPoint(x: statsX + 30, y: y), size: 17)
        }

        let footerY = height - Self.inset - 30
        canvas.line(ChartPoint(x: Self.padding, y: footerY - 28), ChartPoint(x: width - Self.padding, y: footerY - 28), stroke: ChartTheme.grid)
        canvas.text(footerLeft, at: ChartPoint(x: Self.padding, y: footerY), size: 14, fill: ChartTheme.faint)
        canvas.text(footerRight, at: ChartPoint(x: width - Self.padding, y: footerY), size: 14, fill: ChartTheme.faint, anchor: .end)
        return canvas
    }

    static func section(_ title: String, at point: ChartPoint, into canvas: inout SVGCanvas) {
        canvas.text(title.uppercased(), at: point, size: 13, fill: ChartTheme.muted, weight: 600, spacing: 1.6)
    }
}

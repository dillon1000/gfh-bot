struct ChartLegendItem: Sendable {
    var color: String
    var label: String
    var value: String
}

enum ChartLegend {
    static let rowHeight: Double = 30

    static func layout(_ items: [ChartLegendItem], width: Double) -> [[ChartLegendItem]] {
        var rows: [[ChartLegendItem]] = [[]]
        var used = 0.0
        for item in items {
            let size = itemWidth(item)
            if used + size > width, !(rows.last ?? []).isEmpty {
                rows.append([])
                used = 0
            }
            rows[rows.count - 1].append(item)
            used += size
        }
        return rows.filter { !$0.isEmpty }
    }

    static func height(_ items: [ChartLegendItem], width: Double) -> Double {
        Double(layout(items, width: width).count) * rowHeight
    }

    static func draw(_ items: [ChartLegendItem], in frame: ChartFrame, into canvas: inout SVGCanvas) {
        for (row, entries) in layout(items, width: frame.width).enumerated() {
            var x = frame.x
            let y = frame.y + Double(row) * rowHeight + 18
            for item in entries {
                canvas.circle(ChartPoint(x: x + 6, y: y - 6), radius: 6, fill: item.color)
                canvas.text([
                    ChartSpan(text: label(item), fill: ChartTheme.text),
                    ChartSpan(text: "  " + item.value, fill: ChartTheme.muted, weight: 600),
                ], at: ChartPoint(x: x + 20, y: y), size: 17)
                x += itemWidth(item)
            }
        }
    }

    private static func label(_ item: ChartLegendItem) -> String {
        ChartText.fit(item.label, width: 260, size: 17)
    }

    private static func itemWidth(_ item: ChartLegendItem) -> Double {
        20 + ChartText.width(label(item), size: 17) + ChartText.width("  " + item.value, size: 17, bold: true) + 34
    }
}

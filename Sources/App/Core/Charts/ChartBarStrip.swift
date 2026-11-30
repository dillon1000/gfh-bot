struct ChartBarStrip: Sendable {
    var frame: ChartFrame
    var values: [Double]
    var color: String
    var label: String
    var format: @Sendable (Double) -> String

    func draw(into canvas: inout SVGCanvas) {
        canvas.line(ChartPoint(x: frame.x, y: frame.maxY), ChartPoint(x: frame.maxX, y: frame.maxY), stroke: ChartTheme.grid)
        let peak = values.max() ?? 0
        canvas.text(label, at: ChartPoint(x: frame.x - 14, y: frame.y + 12), size: 13, fill: ChartTheme.faint, anchor: .end)
        guard peak > 0, !values.isEmpty else { return }
        canvas.text("max " + format(peak), at: ChartPoint(x: frame.x - 14, y: frame.y + 30), size: 12, fill: ChartTheme.faint, anchor: .end)
        let slot = frame.width / Double(values.count)
        let gap = min(4, slot * 0.25)
        for (index, value) in values.enumerated() where value > 0 {
            let height = max(2, value / peak * frame.height)
            canvas.rect(ChartFrame(x: frame.x + Double(index) * slot + gap / 2, y: frame.maxY - height, width: slot - gap, height: height), fill: color, radius: min(3, (slot - gap) / 2), opacity: 0.85)
        }
    }
}

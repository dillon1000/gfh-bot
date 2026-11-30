import Foundation

struct ChartLineSeries: Sendable {
    var color: String
    var samples: [ChartSample]
}

struct ChartLinePlot: Sendable {
    var frame: ChartFrame
    var start: Date
    var end: Date
    var series: [ChartLineSeries]
    var stepped = false
    var empty = "No data yet"

    var x: ChartScale { ChartScale(dates: (start, end), range: (frame.x, frame.maxX)) }
    var y: ChartScale { ChartScale(domain: (0, 1), range: (frame.maxY, frame.y)) }

    func points(_ samples: [ChartSample]) -> [ChartPoint] {
        samples.map { ChartPoint(x: x($0.date), y: y(min(1, max(0, $0.value)))) }
    }

    func draw(into canvas: inout SVGCanvas) {
        for tick in stride(from: 0.0, through: 1.0, by: 0.25) {
            let ty = y(tick)
            canvas.line(ChartPoint(x: frame.x, y: ty), ChartPoint(x: frame.maxX, y: ty), stroke: ChartTheme.grid, dash: tick == 0 ? nil : "4 6")
            canvas.text("\(Int(tick * 100))%", at: ChartPoint(x: frame.x - 14, y: ty + 5), size: 14, fill: ChartTheme.faint, anchor: .end)
        }
        let span = end.timeIntervalSince(start)
        for (index, date) in ChartBuckets.edges(start: start, end: end, count: 4).enumerated() {
            let anchor: SVGCanvas.Anchor = index == 0 ? .start : index == 4 ? .end : .middle
            canvas.text(ChartDates.axis(date, span: span), at: ChartPoint(x: x(date), y: frame.maxY + 28), size: 14, fill: ChartTheme.faint, anchor: anchor)
        }
        let drawn = series.filter { !$0.samples.isEmpty }
        guard !drawn.isEmpty else {
            canvas.text(empty, at: ChartPoint(x: frame.x + frame.width / 2, y: frame.y + frame.height / 2), size: 18, fill: ChartTheme.muted, anchor: .middle)
            return
        }
        for line in drawn.reversed() {
            let pts = points(line.samples)
            canvas.path(stepped ? ChartPath.step(pts) : ChartPath.line(pts), stroke: line.color, width: 3)
            if let last = pts.last {
                canvas.circle(last, radius: 5, fill: line.color, stroke: ChartTheme.card, strokeWidth: 2.5)
            }
        }
    }
}

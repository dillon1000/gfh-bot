import Foundation

enum PollChart {
    static let historyHeight: Double = 230

    static func rowHeight(_ count: Int) -> Double {
        count <= 6 ? 54 : count <= 12 ? 42 : 32
    }

    static func svg(_ input: PollChartInput) -> String {
        let card = ChartCard(
            title: input.title,
            subtitle: input.subtitle,
            stats: input.stats,
            footerLeft: input.footer,
            footerRight: ChartDates.generated(input.generatedAt)
        )
        let barsHeight = Double(input.bars.count) * rowHeight(input.bars.count)
        let lowerHeight = input.hidden ? 70 : 56 + historyHeight + 40
        var canvas = card.canvas(contentHeight: 40 + barsHeight + lowerHeight)
        let top = card.contentTop
        ChartCard.section(input.hidden ? "Choices" : "Results", at: ChartPoint(x: card.contentLeft, y: top + 8), into: &canvas)
        drawBars(input, frame: ChartFrame(x: card.contentLeft, y: top + 30, width: card.contentWidth, height: barsHeight), into: &canvas)
        let lowerTop = top + 40 + barsHeight
        if input.hidden {
            canvas.add(ChartIcon.lock.svg(at: ChartPoint(x: card.contentLeft + 10, y: lowerTop + 30), color: ChartTheme.muted))
            canvas.text("Results hidden until close", at: ChartPoint(x: card.contentLeft + 32, y: lowerTop + 36), size: 18, fill: ChartTheme.muted)
            return canvas.render()
        }
        ChartCard.section("Vote share over time", at: ChartPoint(x: card.contentLeft, y: lowerTop + 26), into: &canvas)
        let history = input.history
        let series = input.bars.indices.map { index in
            ChartLineSeries(color: input.bars[index].color, samples: history?.samples(index) ?? [])
        }
        ChartLinePlot(
            frame: ChartFrame(x: card.contentLeft + 48, y: lowerTop + 52, width: card.contentWidth - 56, height: historyHeight),
            start: history?.times.first ?? input.start,
            end: history?.times.last ?? input.end,
            series: series,
            empty: "No votes yet"
        ).draw(into: &canvas)
        return canvas.render()
    }

    static func drawBars(_ input: PollChartInput, frame: ChartFrame, into canvas: inout SVGCanvas) {
        let row = rowHeight(input.bars.count)
        let labelWidth: Double = 270
        let valueWidth: Double = 190
        let trackX = frame.x + labelWidth
        let trackWidth = frame.width - labelWidth - valueWidth
        let thickness = min(18, row * 0.36)
        let size = row >= 42 ? 18.0 : 15.0
        for (index, bar) in input.bars.enumerated() {
            let mid = frame.y + Double(index) * row + row / 2
            canvas.circle(ChartPoint(x: frame.x + 6, y: mid), radius: 6, fill: input.hidden ? ChartTheme.faint : bar.color)
            canvas.text(ChartText.fit(bar.label, width: labelWidth - 40, size: size, bold: true), at: ChartPoint(x: frame.x + 22, y: mid + size * 0.35), size: size, weight: 600)
            let track = ChartFrame(x: trackX, y: mid - thickness / 2, width: trackWidth, height: thickness)
            canvas.rect(track, fill: ChartTheme.track, radius: thickness / 2)
            guard !input.hidden else {
                canvas.text("Hidden", at: ChartPoint(x: frame.maxX, y: mid + 6), size: 16, fill: ChartTheme.faint, anchor: .end)
                continue
            }
            let share = input.voters > 0 ? Double(bar.count) / Double(input.voters) : 0
            if bar.count > 0 {
                canvas.rect(ChartFrame(x: track.x, y: track.y, width: max(thickness, trackWidth * share), height: thickness), fill: bar.color, radius: thickness / 2)
            }
            canvas.text([
                ChartSpan(text: "\(bar.count) \(bar.count == 1 ? "vote" : "votes")", fill: ChartTheme.muted),
                ChartSpan(text: " · ", fill: ChartTheme.faint),
                ChartSpan(text: percent(share), fill: ChartTheme.text, weight: 700),
            ], at: ChartPoint(x: frame.maxX, y: mid + 6), size: 16, anchor: .end)
        }
    }

    static func percent(_ share: Double) -> String {
        let value = (share * 1000).rounded() / 10
        return value == value.rounded() ? "\(Int(value))%" : String(format: "%.1f%%", value)
    }
}

import Foundation

enum MarketChart {
    static let plotHeight: Double = 280
    static let volumeHeight: Double = 64

    static func svg(_ input: MarketChartInput) -> String {
        let card = ChartCard(
            title: input.title,
            subtitle: "Market probabilities over time",
            stats: input.stats,
            footerLeft: input.footer,
            footerRight: ChartDates.generated(input.generatedAt)
        )
        let legend = input.outcomes.enumerated().map { index, outcome in
            ChartLegendItem(color: ChartTheme.color(index), label: outcome.label, value: value(outcome))
        }
        let legendHeight = ChartLegend.height(legend, width: card.contentWidth)
        let plotTop = legendHeight + 34
        var canvas = card.canvas(contentHeight: plotTop + plotHeight + 46 + volumeHeight + 16)
        let top = card.contentTop
        ChartLegend.draw(legend, in: ChartFrame(x: card.contentLeft, y: top - 6, width: card.contentWidth, height: legendHeight), into: &canvas)

        let plotFrame = ChartFrame(x: card.contentLeft + 48, y: top + plotTop, width: card.contentWidth - 56, height: plotHeight)
        let series = input.outcomes.indices.map { index in
            ChartLineSeries(
                color: ChartTheme.color(index),
                samples: MarketPriceHistory.series(input.history, outcome: index, current: input.outcomes[index].probability, start: input.start, end: input.end)
            )
        }
        ChartLinePlot(frame: plotFrame, start: input.start, end: input.end, series: series, stepped: true).draw(into: &canvas)

        ChartBarStrip(
            frame: ChartFrame(x: plotFrame.x, y: plotFrame.maxY + 46, width: plotFrame.width, height: volumeHeight),
            values: MarketPriceHistory.volume(input.history, start: input.start, end: input.end),
            color: "#5b8def",
            label: "Volume",
            format: { MarketFormat.number($0) }
        ).draw(into: &canvas)
        return canvas.render()
    }

    static func value(_ outcome: MarketChartOutcome) -> String {
        switch outcome.result {
        case .yes: "Won"
        case .no: "Lost"
        case nil: String(format: "%.1f%%", outcome.probability * 100)
        }
    }
}

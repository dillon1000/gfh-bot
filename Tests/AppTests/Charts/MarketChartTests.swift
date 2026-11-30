@testable import App
import Foundation
import Testing

@Suite struct MarketChartTests {
    let start = Date(timeIntervalSince1970: 2_000_000)

    @Test func seriesStartsWhenOutcomeExistsAndEndsAtCurrent() {
        let points = [
            MarketPricePoint(at: start, probabilities: [0.5, 0.5], volume: 0),
            MarketPricePoint(at: start.addingTimeInterval(60), probabilities: [0.3, 0.3, 0.4], volume: 10),
        ]
        let end = start.addingTimeInterval(120)
        let added = MarketPriceHistory.series(points, outcome: 2, current: 0.45, start: start, end: end)
        #expect(added.map(\.value) == [0.4, 0.45])
        #expect(added.first?.date == start.addingTimeInterval(60))
        #expect(added.last?.date == end)
        let first = MarketPriceHistory.series(points, outcome: 0, current: 0.3, start: start, end: end)
        #expect(first.map(\.value) == [0.5, 0.3, 0.3])
    }

    @Test func seriesWithoutHistoryIsFlat() {
        let samples = MarketPriceHistory.series([], outcome: 0, current: 0.7, start: start, end: start.addingTimeInterval(10))
        #expect(samples.map(\.value) == [0.7, 0.7])
    }

    @Test func volumeBuckets() {
        let points = [
            MarketPricePoint(at: start, probabilities: [], volume: 5),
            MarketPricePoint(at: start.addingTimeInterval(599), probabilities: [], volume: 7),
        ]
        let bars = MarketPriceHistory.volume(points, start: start, end: start.addingTimeInterval(600))
        #expect(bars.count == MarketPriceHistory.volumeBars)
        #expect(bars.first == 5)
        #expect(bars.last == 7)
    }

    @Test func rendersLegendWithEscapedLabels() {
        let input = MarketChartInput(
            title: "Who <wins>?",
            outcomes: [MarketChartOutcome(label: "A&B", probability: 0.25), MarketChartOutcome(label: "C", probability: 0.75, result: .yes)],
            history: [],
            stats: [],
            start: start,
            end: start.addingTimeInterval(3600),
            footer: "Market #1",
            generatedAt: start
        )
        let svg = MarketChart.svg(input)
        #expect(svg.contains("Who &lt;wins&gt;?"))
        #expect(svg.contains("A&amp;B"))
        #expect(svg.contains("25.0%"))
        #expect(svg.contains("Won"))
    }
}

@testable import App
import Foundation
import Testing

@Suite struct ChartCoreTests {
    @Test func scaleMapsAndInverts() {
        let scale = ChartScale(domain: (0, 1), range: (300, 100))
        #expect(scale(0) == 300)
        #expect(scale(1) == 100)
        #expect(scale(0.25) == 250)
        #expect(ChartScale(domain: (5, 5), range: (10, 20))(5) == 10)
    }

    @Test func linePath() {
        let path = ChartPath.line([ChartPoint(x: 0, y: 10), ChartPoint(x: 5.25, y: 2)])
        #expect(path == "M0 10 L5.3 2")
    }

    @Test func stepPathHoldsValueUntilNextPoint() {
        let path = ChartPath.step([ChartPoint(x: 0, y: 10), ChartPoint(x: 10, y: 4), ChartPoint(x: 20, y: 4)])
        #expect(path == "M0 10 L10 10 L10 4 L20 4")
    }

    @Test func escapesUserText() {
        #expect(ChartText.escape("<b>&\"x'</b>") == "&lt;b&gt;&amp;&quot;x&apos;&lt;/b&gt;")
        #expect(ChartText.escape("a\u{0}b\nc") == "ab c")
        var canvas = SVGCanvas(width: 10, height: 10)
        canvas.text("<script>&", at: ChartPoint(x: 0, y: 0), size: 12)
        #expect(canvas.render().contains("&lt;script&gt;&amp;"))
        #expect(!canvas.render().contains("<script>"))
    }

    @Test func fitTruncates() {
        let text = ChartText.fit(String(repeating: "a", count: 200), width: 100, size: 10)
        #expect(text.hasSuffix("…"))
        #expect(text.count < 20)
        #expect(ChartText.fit("short", width: 100, size: 10) == "short")
    }

    @Test func bucketsSumAndClamp() {
        let start = Date(timeIntervalSince1970: 0)
        let end = Date(timeIntervalSince1970: 100)
        let samples = [0, 10, 49, 50, 100, 150].map { ChartSample(date: Date(timeIntervalSince1970: Double($0)), value: 1) }
        #expect(ChartBuckets.sum(samples, start: start, end: end, count: 2) == [3, 2])
        #expect(ChartBuckets.edges(start: start, end: end, count: 4).map(\.timeIntervalSince1970) == [0, 25, 50, 75, 100])
    }

    @Test func thinKeepsEnds() {
        let items = Array(0..<1000)
        let thinned = ChartBuckets.thin(items, limit: 10)
        #expect(thinned.count == 10)
        #expect(thinned.first == 0)
        #expect(thinned.last == 999)
        #expect(ChartBuckets.thin([1, 2], limit: 10) == [1, 2])
    }
}

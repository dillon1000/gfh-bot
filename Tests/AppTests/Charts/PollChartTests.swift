@testable import App
import Foundation
import Testing

@Suite struct PollChartTests {
    let start = Date(timeIntervalSince1970: 1_000_000)

    func sample(_ minutes: Double, _ user: String, _ choices: [Int], other: Bool = false) -> PollVoteSample {
        PollVoteSample(at: start.addingTimeInterval(minutes * 60), userId: user, choices: choices, other: other)
    }

    @Test func historyReplaysLatestBallotPerUser() {
        let samples = [sample(1, "a", [0]), sample(2, "b", [1]), sample(5, "a", [1])]
        let history = PollShareHistory.build(samples, choiceCount: 2, includeOther: false, start: start, end: start.addingTimeInterval(600), buckets: 10)
        #expect(history.times.count == 11)
        #expect(history.shares[0][0] == 0)
        #expect(history.shares[0][1] == 1)
        #expect(history.shares[0][2] == 0.5)
        #expect(history.shares[1][2] == 0.5)
        #expect(history.shares[0][10] == 0)
        #expect(history.shares[1][10] == 1)
    }

    @Test func historyCountsOtherSeries() {
        let samples = [sample(1, "a", [], other: true), sample(1, "b", [0])]
        let history = PollShareHistory.build(samples, choiceCount: 1, includeOther: true, start: start, end: start.addingTimeInterval(120), buckets: 2)
        #expect(history.shares.count == 2)
        #expect(history.shares[1].last == 0.5)
        #expect(history.samples(0).first?.value == 0)
    }

    @Test func emptyHistoryHasNoSamples() {
        let history = PollShareHistory.build([], choiceCount: 2, includeOther: false, start: start, end: start.addingTimeInterval(60))
        #expect(history.firstVote == nil)
        #expect(history.samples(0).isEmpty)
    }

    func input(hidden: Bool) -> PollChartInput {
        PollChartInput(
            title: "Ship <it> & go?",
            subtitle: "Standard poll · 16 voters · 2 choices",
            bars: [PollChartBar(label: "yes", count: hidden ? 0 : 7, color: "#111111"), PollChartBar(label: "no", count: hidden ? 0 : 9, color: "#222222")],
            voters: 16,
            hidden: hidden,
            stats: [],
            history: hidden ? nil : PollShareHistory.build([sample(1, "a", [0])], choiceCount: 2, includeOther: false, start: start, end: start.addingTimeInterval(600)),
            start: start,
            end: start.addingTimeInterval(600),
            footer: "Poll ID x",
            generatedAt: start
        )
    }

    @Test func rendersCountsAndEscapesTitle() {
        let svg = PollChart.svg(input(hidden: false))
        #expect(svg.contains("Ship &lt;it&gt; &amp; go?"))
        #expect(svg.contains("7 votes"))
        #expect(svg.contains("56.3%"))
        #expect(svg.contains("<path"))
    }

    @Test func hiddenVariantLeaksNothing() {
        let svg = PollChart.svg(input(hidden: true))
        #expect(svg.contains("Results hidden"))
        #expect(!svg.contains("votes"))
        #expect(!svg.contains("43.8%"))
        #expect(!svg.contains("56.3%"))
        #expect(!svg.contains("#111111"))
        #expect(!svg.contains("stroke-linejoin=\"round\" stroke-linecap=\"round\" opacity"))
    }

    @Test func percentFormatting() {
        #expect(PollChart.percent(0.125) == "12.5%")
        #expect(PollChart.percent(0.5) == "50%")
        #expect(PollChart.percent(0) == "0%")
    }
}

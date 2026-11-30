@testable import App
import Foundation
import Logging
import Testing

@Suite(.enabled(if: ProcessInfo.processInfo.environment["CHART_SAMPLES_DIR"] != nil))
struct ChartSampleRenderTests {
    let dir = URL(fileURLWithPath: ProcessInfo.processInfo.environment["CHART_SAMPLES_DIR"] ?? "/tmp")
    let now = Date(timeIntervalSince1970: 1_793_300_000)

    func write(_ name: String, _ svg: String) async throws {
        try svg.write(to: dir.appendingPathComponent(name + ".svg"), atomically: true, encoding: .utf8)
        try await ChartRasterizer.png(svg).write(to: dir.appendingPathComponent(name + ".png"))
    }

    func poll(hidden: Bool, choices: [String], mode: PollMode = .single) -> Poll {
        var config = PollConfig()
        config.mode = mode
        config.question = "Should we move game night to Fridays?"
        config.choices = choices.map { PollChoice(label: $0) }
        config.hideResults = hidden
        config.threshold = hidden ? nil : 60
        config.thresholdChoice = hidden ? nil : 0
        config.channel = "c"
        let poll = Poll(config: config, guildId: "g", creatorId: "u", closesAt: now.addingTimeInterval(hidden ? 86400 : -3600))
        poll.id = UUID(uuidString: "6F1C2A9E-3B4D-4E5F-8A7B-1C2D3E4F5A6B")
        poll.createdAt = now.addingTimeInterval(-3 * 86400)
        if !hidden {
            poll.status = .closed
            poll.closedAt = now.addingTimeInterval(-3600)
            poll.outcome = .failedThreshold
        }
        return poll
    }

    @Test func renderSamples() async throws {
        let closed = poll(hidden: false, choices: ["yes", "no"])
        var generator = SystemRandomNumberGenerator()
        var samples: [PollVoteSample] = []
        for index in 0..<16 {
            let at = closed.createdAt!.addingTimeInterval(Double(index * index) * 900 + Double.random(in: 0...1800, using: &generator))
            samples.append(PollVoteSample(at: at, userId: "u\(index)", choices: [index % 8 == 0 ? 0 : 1], other: false))
        }
        samples.append(PollVoteSample(at: closed.createdAt!.addingTimeInterval(40000), userId: "u3", choices: [0], other: false))
        samples.append(PollVoteSample(at: closed.createdAt!.addingTimeInterval(120000), userId: "u3", choices: [1], other: false))
        let tally = Tally(choiceCount: 2, ballots: [Ballot(choices: [0]), Ballot(choices: [0])] + Array(repeating: Ballot(choices: [1]), count: 14))
        try await write("poll", PollChart.svg(PollChartInput(poll: closed, tally: tally, hidden: false, samples: samples, now: now)))

        let multi = poll(hidden: false, choices: ["Pizza", "Tacos", "Sushi", "Burgers & <fries>", "Salad"], mode: .multi)
        multi.allowOther = true
        var multiSamples: [PollVoteSample] = []
        var ballots: [Ballot] = []
        for index in 0..<23 {
            let choices = [index % 5, (index * 3) % 4].sorted()
            multiSamples.append(PollVoteSample(at: multi.createdAt!.addingTimeInterval(Double(index) * 9000), userId: "m\(index)", choices: choices, other: index % 7 == 0))
            ballots.append(Ballot(choices: choices, other: index % 7 == 0 ? "x" : nil))
        }
        try await write("poll-multi", PollChart.svg(PollChartInput(poll: multi, tally: Tally(choiceCount: 5, ballots: ballots), hidden: false, samples: multiSamples, now: now)))

        let hidden = poll(hidden: true, choices: ["Approve", "Reject", "Abstain"])
        try await write("poll-hidden", PollChart.svg(PollChartInput(poll: hidden, tally: Tally(choiceCount: 3, ballots: [Ballot(choices: [0])]), hidden: true, samples: [], now: now)))

        let market = Market(guildID: "g", number: 12, question: "Who wins the community bracket?", details: nil, mode: .single, liquidity: 100, closesAt: now.addingTimeInterval(-7200), creatorID: "u", buttonStyle: .primary, tags: [])
        market.createdAt = now.addingTimeInterval(-7 * 86400)
        market.status = .resolved
        market.resolvedAt = now.addingTimeInterval(-3600)
        var points: [MarketPricePoint] = []
        var logits = [0.0, 0.0, 0.0]
        var volume = 0.0
        for step in 0..<140 {
            let at = market.createdAt!.addingTimeInterval(Double(step) * 4200 + Double.random(in: 0...600, using: &generator))
            let pick = Int.random(in: 0..<3, using: &generator)
            logits[pick] += Double.random(in: -0.15...0.35, using: &generator) + (pick == 0 ? 0.05 : 0)
            let exps = logits.map { exp($0) }
            let total = exps.reduce(0, +)
            let traded = Double.random(in: 5...120, using: &generator)
            volume += traded
            points.append(MarketPricePoint(at: at, probabilities: exps.map { $0 / total }, volume: traded))
        }
        market.volume = volume
        let book = MarketBook(mode: .single, liquidity: 100, outcomes: [
            OutcomeState(label: "Team Aurora", result: .yes), OutcomeState(label: "Night Owls", result: .no), OutcomeState(label: "The <Underdogs>", result: .no),
        ])
        try await write("market", MarketChart.svg(MarketChartInput(market: market, book: book, history: points, trades: points.count, now: now)))

        let open = Market(guildID: "g", number: 13, question: "Will the server hit 1,000 members by New Year?", details: nil, mode: .single, liquidity: 100, closesAt: now.addingTimeInterval(86400 * 20), creatorID: "u", buttonStyle: .primary, tags: [])
        open.createdAt = now.addingTimeInterval(-5 * 3600)
        let openBook = MarketBook(mode: .single, liquidity: 100, outcomes: [OutcomeState(label: "Yes", qYes: 30), OutcomeState(label: "No")])
        try await write("market-new", MarketChart.svg(MarketChartInput(market: open, book: openBook, history: [MarketPricePoint(at: open.createdAt!, probabilities: [0.5, 0.5], volume: 0), MarketPricePoint(at: open.createdAt!.addingTimeInterval(9000), probabilities: openBook.probabilities, volume: 30)], trades: 1, now: now)))
    }
}

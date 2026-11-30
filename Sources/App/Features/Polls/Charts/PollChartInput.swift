import Foundation

struct PollChartBar: Sendable, Equatable {
    var label: String
    var count: Int
    var color: String
}

struct PollChartInput: Sendable {
    var title: String
    var subtitle: String
    var bars: [PollChartBar]
    var voters: Int
    var hidden: Bool
    var stats: [ChartStat]
    var history: PollShareHistory?
    var start: Date
    var end: Date
    var footer: String
    var generatedAt: Date
}

extension PollChartInput {
    init(poll: Poll, tally: Tally, hidden: Bool, samples: [PollVoteSample], now: Date) {
        var bars = poll.choices.enumerated().map { index, choice in
            PollChartBar(label: choice.label, count: hidden ? 0 : tally.counts[index], color: ChartTheme.color(index))
        }
        if poll.allowOther { bars.append(PollChartBar(label: "Other", count: hidden ? 0 : tally.other, color: ChartTheme.other)) }
        let start = poll.createdAt ?? now
        let end = max(start.addingTimeInterval(60), poll.closedAt ?? min(now, poll.closesAt))
        let kind = poll.mode == .multi ? "Multi-choice poll" : "Standard poll"
        var subtitle = [kind, "\(tally.voters) \(tally.voters == 1 ? "voter" : "voters")", "\(bars.count) choices"]
        if poll.anonymous { subtitle.append("Anonymous") }
        self.init(
            title: poll.question,
            subtitle: subtitle.joined(separator: " · "),
            bars: bars,
            voters: tally.voters,
            hidden: hidden,
            stats: Self.stats(poll, tally: tally),
            history: hidden ? nil : PollShareHistory.build(samples, choiceCount: poll.choices.count, includeOther: poll.allowOther, start: start, end: end),
            start: start,
            end: end,
            footer: "Poll ID \(poll.id?.uuidString.lowercased() ?? "-")",
            generatedAt: now
        )
    }

    static func stats(_ poll: Poll, tally: Tally) -> [ChartStat] {
        var stats = [ChartStat(icon: .people, value: "\(tally.voters)", label: tally.voters == 1 ? "Voter" : "Voters")]
        switch poll.status {
        case .open: stats.append(ChartStat(icon: .clock, value: "Open", label: "· Closes \(ChartDates.day(poll.closesAt))", color: "#57f287"))
        case .cancelled: stats.append(ChartStat(icon: .clock, value: "Cancelled", label: "", color: "#fee75c"))
        case .closed: stats.append(ChartStat(icon: .clock, value: "Closed", label: "· \(ChartDates.day(poll.closedAt ?? poll.closesAt))"))
        }
        if let threshold = poll.threshold {
            let target = poll.thresholdChoice.flatMap { poll.choices.indices.contains($0) ? poll.choices[$0].label : nil } ?? "top"
            stats.append(ChartStat(icon: .target, value: "Pass \(Int(threshold.rounded()))%", label: "· \(target)"))
        } else {
            stats.append(ChartStat(icon: .target, value: "—", label: "No threshold"))
        }
        if let quorum = poll.quorum {
            stats.append(ChartStat(icon: .people, value: "Quorum", label: "\(quorum)"))
        }
        if poll.status == .closed, let outcome = poll.outcome {
            stats.append(ChartStat(icon: .check, value: outcome == .passed ? "Passed" : "Failed", label: outcome == .failedQuorum ? "· no quorum" : "", color: outcome == .passed ? "#57f287" : "#ed4245"))
        }
        return stats
    }
}

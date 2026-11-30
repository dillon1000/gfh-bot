import Foundation

enum ResultsView {
    static func message(_ poll: Poll, _ tally: Tally, votes: [PollVote], url: String?, chart: ChartImage? = nil) -> UIMessage {
        var children: [UIComponent] = [UI.text("## \(poll.question)")]
        if let chart { children.append(chart.component) }
        if poll.mode != .freeform {
            children.append(UI.text(PollFormat.summary(poll, tally, hidden: false)))
        }
        let written = votes.compactMap { vote -> String? in
            guard let answer = vote.text ?? vote.other else { return nil }
            let line = "• \(PollFormat.truncate(answer, 200))"
            return poll.anonymous ? line : "\(line) — <@\(vote.userId)>"
        }
        if !written.isEmpty {
            children.append(UI.separator())
            children.append(UI.text(PollFormat.truncate(written.joined(separator: "\n"), 3000)))
        }
        if let outcome = poll.rule.evaluate(tally), poll.isOpen {
            children.append(UI.text("-# Tracking: \(outcome.label)"))
        }
        children.append(UI.text("-# \(PollFormat.rules(poll))\n-# \(PollView.status(poll, tally))"))
        if let url { children.append(UI.row([UI.link("View", url)])) }
        return [UI.container(children, accent: PollView.accent(poll))]
    }
}

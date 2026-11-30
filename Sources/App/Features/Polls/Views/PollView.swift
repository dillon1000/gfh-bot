import DiscordBM
import Foundation

enum PollView {
    static func message(_ poll: Poll, _ tally: Tally) -> UIMessage {
        var children: [UIComponent] = [UI.text("## \(poll.question)")]
        if let details = poll.details { children.append(UI.text(details)) }
        children.append(UI.separator())
        if poll.mode == .freeform {
            children.append(UI.text("\(tally.voters) answers"))
        } else if poll.hideResults, poll.isOpen {
            children.append(UI.text(poll.choices.map(\.display).joined(separator: "\n") + (poll.allowOther ? "\nOther" : "")))
            children.append(UI.text("-# Results hidden until close."))
        } else {
            children.append(UI.text(PollFormat.choiceLines(poll.choices, tally, otherEnabled: poll.allowOther)))
        }
        children.append(UI.separator())
        children.append(UI.text("-# \(PollFormat.rules(poll))\n-# \(status(poll, tally))"))
        if !poll.allowedRoles.isEmpty {
            children.append(UI.text("-# Voters: \(PollFormat.roles(poll.allowedRoles))"))
        }
        if poll.isOpen { children += PollVoteControls.controls(poll) }
        return [UI.container(children, accent: accent(poll))]
    }

    static func status(_ poll: Poll, _ tally: Tally) -> String {
        let votes = "\(tally.voters) \(tally.voters == 1 ? "voter" : "voters")"
        switch poll.status {
        case .open: return "\(votes) · Closes \(PollFormat.time(poll.closesAt))"
        case .cancelled: return "\(votes) · Cancelled"
        case .closed:
            let closed = "Closed \(PollFormat.time(poll.closedAt ?? poll.closesAt))"
            return [votes, closed, poll.outcome?.label].compactMap { $0 }.joined(separator: " · ")
        }
    }

    static func accent(_ poll: Poll) -> DiscordColor {
        switch (poll.status, poll.outcome) {
        case (.open, _): UI.accent
        case (.cancelled, _): UI.warning
        case (.closed, .passed): UI.success
        case (.closed, .failedQuorum), (.closed, .failedThreshold): UI.danger
        case (.closed, nil): UI.accent
        }
    }

    static func closed(_ poll: Poll, _ tally: Tally, url: String?) -> UIMessage {
        var children: [UIComponent] = [UI.text("### Closed: \(poll.question)")]
        if poll.mode != .freeform {
            children.append(UI.text(PollFormat.choiceLines(poll.choices, tally, otherEnabled: poll.allowOther)))
        }
        children.append(UI.text("-# \(status(poll, tally))"))
        if let url { children.append(UI.row([UI.link("View", url)])) }
        return [UI.container(children, accent: accent(poll))]
    }

    static func reminder(_ poll: Poll, url: String?) -> UIMessage {
        var children: [UIComponent] = [UI.text("\(poll.reminderRole.map { "<@&\($0)> " } ?? "")**\(poll.question)** closes \(PollFormat.time(poll.closesAt))")]
        if let url { children.append(UI.row([UI.link("Vote", url)])) }
        return [UI.container(children)]
    }
}

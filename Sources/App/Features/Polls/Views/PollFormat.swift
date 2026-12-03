import DiscordBM
import Foundation

enum PollFormat {
    static func time(_ date: Date, _ style: String = "R") -> String {
        "<t:\(Int(date.timeIntervalSince1970)):\(style)>"
    }

    static func percent(_ value: Double) -> String {
        "\(Int(value.rounded()))%"
    }

    static func roles(_ ids: [String]) -> String {
        ids.isEmpty ? "—" : ids.map { "<@&\($0)>" }.joined(separator: " ")
    }

    static func truncate(_ text: String, _ limit: Int) -> String {
        text.count <= limit ? text : String(text.prefix(limit - 1)) + "…"
    }

    static func header(_ poll: Poll, level: String = "##", prefix: String = "") -> String {
        "\(level) \(prefix)\(poll.question)\n-# \(byline(poll))"
    }

    static func byline(_ poll: Poll) -> String {
        var parts = [creator(poll), poll.mode.label].compactMap { $0 }
        if poll.anonymous { parts.append("Anonymous") }
        return parts.joined(separator: " · ")
    }

    static func creator(_ poll: Poll) -> String? {
        guard !poll.creatorId.isEmpty, poll.creatorId.allSatisfy(\.isNumber) else { return nil }
        return "By <@\(poll.creatorId)>"
    }

    static func results(_ poll: Poll, _ tally: Tally, hidden: Bool) -> String {
        var rows = poll.choices.enumerated().map { index, choice in
            (choice.display, tally.counts[index], tally.share(index))
        }
        if poll.allowOther { rows.append(("Other", tally.other, tally.otherShare)) }
        if hidden { return rows.map(\.0).joined(separator: " · ") + "\n-# Results hidden until close" }
        let top = tally.voters > 0 ? rows.map(\.1).max() : nil
        return rows.map { label, count, share in
            let line = "\(label) — \(count) · \(percent(share))"
            return count == top ? "**\(line)**" : line
        }.joined(separator: "\n")
    }

    static func status(_ poll: Poll, _ tally: Tally) -> String {
        let voters = "\(tally.voters) \(tally.voters == 1 ? "voter" : "voters")"
        switch poll.status {
        case .open: return "\(voters) · Closes \(time(poll.closesAt))"
        case .cancelled: return "**Cancelled** · \(voters)"
        case .closed:
            let closed = "Closed \(time(poll.closedAt ?? poll.closesAt))"
            return [poll.outcome.map { "**\($0.label)**" }, voters, closed].compactMap { $0 }.joined(separator: " · ")
        }
    }

    static func rules(_ poll: Poll) -> String? {
        var parts: [String] = []
        if let threshold = poll.threshold {
            let target = poll.thresholdChoice.flatMap { poll.choices.indices.contains($0) ? poll.choices[$0].label : nil } ?? "top"
            parts.append("Pass \(percent(threshold)) \(target)")
        }
        if let quorum = poll.quorum { parts.append("Quorum \(quorum)") }
        if !poll.reminderOffsets.isEmpty {
            parts.append("Reminders " + poll.reminderOffsets.map { TimeParser.format(TimeInterval($0)) }.joined(separator: ", "))
        }
        if !poll.allowedRoles.isEmpty { parts.append("Voters \(roles(poll.allowedRoles))") }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    static func footer(_ poll: Poll, _ tally: Tally) -> String {
        [status(poll, tally), rules(poll).map { "-# \($0)" }].compactMap { $0 }.joined(separator: "\n")
    }
}

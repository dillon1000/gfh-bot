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

    static func summary(_ poll: Poll, _ tally: Tally, hidden: Bool) -> String {
        var parts = poll.choices.enumerated().map { index, choice in
            hidden ? choice.display : "\(choice.display) **\(tally.counts[index])**"
        }
        if poll.allowOther { parts.append(hidden ? "Other" : "Other **\(tally.other)**") }
        return parts.joined(separator: " · ")
    }

    static func creator(_ poll: Poll) -> String? {
        guard !poll.creatorId.isEmpty, poll.creatorId.allSatisfy(\.isNumber) else { return nil }
        return "By <@\(poll.creatorId)>"
    }

    static func rules(_ poll: Poll) -> String {
        var parts = [poll.mode.label]
        if poll.anonymous { parts.append("Anonymous") }
        if poll.hideResults { parts.append("Hidden") }
        if let quorum = poll.quorum { parts.append("Quorum \(quorum)") }
        if let threshold = poll.threshold {
            let target = poll.thresholdChoice.flatMap { poll.choices.indices.contains($0) ? poll.choices[$0].label : nil } ?? "top"
            parts.append("Pass \(percent(threshold)) \(target)")
        }
        return parts.joined(separator: " · ")
    }
}

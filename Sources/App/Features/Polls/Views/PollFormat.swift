import DiscordBM
import Foundation

enum PollFormat {
    static func time(_ date: Date, _ style: String = "R") -> String {
        "<t:\(Int(date.timeIntervalSince1970)):\(style)>"
    }

    static func percent(_ value: Double) -> String {
        "\(Int(value.rounded()))%"
    }

    static func bar(_ value: Double, width: Int = 10) -> String {
        let filled = max(0, min(width, Int((value / 100 * Double(width)).rounded())))
        return String(repeating: "▰", count: filled) + String(repeating: "▱", count: width - filled)
    }

    static func roles(_ ids: [String]) -> String {
        ids.isEmpty ? "—" : ids.map { "<@&\($0)>" }.joined(separator: " ")
    }

    static func truncate(_ text: String, _ limit: Int) -> String {
        text.count <= limit ? text : String(text.prefix(limit - 1)) + "…"
    }

    static func choiceLines(_ choices: [PollChoice], _ tally: Tally, otherEnabled: Bool) -> String {
        var lines = choices.enumerated().map { index, choice in
            "\(choice.display)\n`\(bar(tally.share(index)))` \(tally.counts[index]) · \(percent(tally.share(index)))"
        }
        if otherEnabled {
            lines.append("Other\n`\(bar(tally.otherShare))` \(tally.other) · \(percent(tally.otherShare))")
        }
        return lines.joined(separator: "\n")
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

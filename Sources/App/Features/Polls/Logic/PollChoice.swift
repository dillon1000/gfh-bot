struct PollChoice: Codable, Sendable, Equatable {
    var label: String
    var emoji: String?

    var display: String {
        guard let emoji, !emoji.isEmpty else { return label }
        return "\(emoji) \(label)"
    }

    static func parseLines(_ raw: String) -> [PollChoice] {
        raw.split(whereSeparator: \.isNewline).compactMap { line in
            let parts = line.split(separator: "|", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            guard let label = parts.first, !label.isEmpty else { return nil }
            let emoji = parts.count > 1 && !parts[1].isEmpty ? parts[1] : nil
            return PollChoice(label: String(label.prefix(80)), emoji: emoji)
        }
    }

    static func lines(_ choices: [PollChoice]) -> String {
        choices.map { choice in choice.emoji.map { "\(choice.label) | \($0)" } ?? choice.label }.joined(separator: "\n")
    }
}

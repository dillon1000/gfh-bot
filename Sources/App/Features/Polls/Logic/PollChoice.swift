import DiscordBM

struct PollChoice: Codable, Sendable, Equatable {
    var label: String
    var emoji: String?

    init(label: String, emoji: String? = nil) {
        self.label = label
        self.emoji = emoji
    }

    var display: String {
        guard let emoji, !emoji.isEmpty else { return label }
        return "\(emoji) \(label)"
    }

    static func parseLines(_ raw: String) -> [PollChoice] {
        raw.split(whereSeparator: \.isNewline).compactMap { parse(String($0)) }
    }

    static func parse(_ line: String) -> PollChoice? {
        let parts = line.split(separator: "|", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
        guard let text = parts.first, !text.isEmpty else { return nil }
        if parts.count > 1 { return PollChoice(label: String(text.prefix(80)), emoji: parts[1].isEmpty ? nil : parts[1]) }
        let token = String(text.prefix { !$0.isWhitespace })
        let rest = text.dropFirst(token.count).trimmingCharacters(in: .whitespaces)
        guard isEmoji(token), !rest.isEmpty else { return PollChoice(label: String(text.prefix(80))) }
        return PollChoice(label: String(rest.prefix(80)), emoji: token)
    }

    static func isEmoji(_ raw: String) -> Bool {
        if raw.hasPrefix("<") { return Emoji.parse(raw)?.id != nil }
        return !raw.isEmpty && raw.allSatisfy { character in
            let scalars = character.unicodeScalars
            return scalars.contains { $0.properties.isEmojiPresentation }
                || (scalars.first?.properties.isEmoji == true && scalars.contains("\u{FE0F}"))
        }
    }

    static func lines(_ choices: [PollChoice]) -> String {
        choices.map(\.display).joined(separator: "\n")
    }
}

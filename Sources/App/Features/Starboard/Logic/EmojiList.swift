enum EmojiList {
    static let limit = 5

    static func parse(_ input: String) throws -> [StarEmoji] {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.lowercased() == "any" { return [] }
        var found: [StarEmoji] = []
        var rest = Substring(trimmed)
        while let first = rest.first {
            if first.isWhitespace || first == "," {
                rest = rest.dropFirst()
                continue
            }
            if first == "<", let end = rest.firstIndex(of: ">") {
                guard let emoji = StarEmoji(text: String(rest[...end])) else { throw UserError("Bad emoji.") }
                found.append(emoji)
                rest = rest[rest.index(after: end)...]
                continue
            }
            guard isEmoji(first) else { throw UserError("Bad emoji.") }
            found.append(StarEmoji(key: String(first), display: String(first)))
            rest = rest.dropFirst()
        }
        var seen = Set<String>()
        let unique = found.filter { seen.insert($0.key).inserted }
        guard (1...limit).contains(unique.count) else { throw UserError("Use 1-\(limit) emojis or any.") }
        return unique
    }

    static func isEmoji(_ character: Character) -> Bool {
        guard let scalar = character.unicodeScalars.first else { return false }
        return scalar.properties.isEmojiPresentation || (scalar.properties.isEmoji && (scalar.value > 0x238C || character.unicodeScalars.count > 1))
    }
}

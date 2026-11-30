import DiscordBM

struct StarEmoji: Sendable, Equatable {
    let key: String
    let display: String

    init(key: String, display: String) {
        self.key = String(key.unicodeScalars.filter { $0.value != 0xFE0F })
        self.display = display
    }

    init?(_ emoji: Emoji) {
        if let id = emoji.id?.rawValue {
            key = id
            display = "<\(emoji.animated == true ? "a" : ""):\(emoji.name ?? "_"):\(id)>"
        } else if let name = emoji.name, !name.isEmpty {
            key = name
            display = name
        } else {
            return nil
        }
    }

    init?(text: String) {
        let text = text.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return nil }
        guard text.hasPrefix("<"), text.hasSuffix(">") else {
            self.init(key: text, display: text)
            return
        }
        let parts = text.dropFirst().dropLast().split(separator: ":", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 3, parts[0].isEmpty || parts[0] == "a", !parts[1].isEmpty,
              !parts[2].isEmpty, parts[2].allSatisfy(\.isNumber) else { return nil }
        self.init(key: parts[2], display: text)
    }
}

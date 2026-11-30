import DiscordBM

extension Emoji {
    static func parse(_ raw: String?) -> Emoji? {
        guard let raw = raw?.trimmingCharacters(in: .whitespaces), !raw.isEmpty else { return nil }
        if raw.hasPrefix("<"), raw.hasSuffix(">") {
            let parts = raw.dropFirst().dropLast().split(separator: ":", omittingEmptySubsequences: false).map(String.init)
            guard parts.count == 3 else { return nil }
            return Emoji(id: EmojiSnowflake(parts[2]), name: parts[1], animated: parts[0] == "a")
        }
        return Emoji(name: raw)
    }

    var mention: String {
        guard let id else { return name ?? "" }
        return "<\(animated == true ? "a" : ""):\(name ?? "_"):\(id.rawValue)>"
    }
}

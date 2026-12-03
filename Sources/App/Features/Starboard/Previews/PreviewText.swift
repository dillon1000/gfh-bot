import Foundation

enum PreviewText {
    static func clean(_ text: String) -> String {
        decode(text)
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\u{2028}", with: "\n")
            .replacingOccurrences(of: "\u{2029}", with: "\n\n")
            .replacingOccurrences(of: "\u{200B}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func compact(_ value: Int) -> String {
        let number = Double(value)
        switch value {
        case ..<1000: return String(value)
        case ..<1_000_000: return trim(number / 1000) + "K"
        case ..<1_000_000_000: return trim(number / 1_000_000) + "M"
        default: return trim(number / 1_000_000_000) + "B"
        }
    }

    static func stats(_ items: [(Int?, String, String)]) -> [String] {
        items.compactMap { value, one, many in
            guard let value else { return nil }
            return "\(compact(value)) \(value == 1 ? one : many)"
        }
    }

    static func decode(_ text: String) -> String {
        guard text.contains("&") else { return text }
        var out = ""
        var rest = Substring(text)
        while let amp = rest.firstIndex(of: "&") {
            out += rest[..<amp]
            let after = rest[amp...]
            guard let semi = after.prefix(12).firstIndex(of: ";") else {
                out += "&"
                rest = rest[rest.index(after: amp)...]
                continue
            }
            let entity = String(rest[rest.index(after: amp)..<semi])
            if let decoded = character(entity) {
                out += decoded
            } else {
                out += rest[amp...semi]
            }
            rest = rest[rest.index(after: semi)...]
        }
        return out + rest
    }

    private static let named = ["amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " ", "hellip": "…", "mdash": "—", "ndash": "–", "rsquo": "’", "lsquo": "‘", "rdquo": "”", "ldquo": "“"]

    private static func character(_ entity: String) -> String? {
        if let value = named[entity] { return value }
        guard entity.hasPrefix("#") else { return nil }
        let body = entity.dropFirst()
        let code = body.hasPrefix("x") || body.hasPrefix("X") ? UInt32(body.dropFirst(), radix: 16) : UInt32(body)
        return code.flatMap(Unicode.Scalar.init).map { String(Character($0)) }
    }

    private static func trim(_ value: Double) -> String {
        let rounded = (value * 10).rounded(.down) / 10
        return rounded == rounded.rounded() || rounded >= 100 ? String(Int(rounded)) : String(format: "%.1f", rounded)
    }
}

enum PreviewJSON {
    static func stringLiteral(_ text: Substring) -> String? {
        let trimmed = text.drop { $0 == " " }
        guard trimmed.first == "\"" else { return nil }
        var escaped = false
        var end = trimmed.startIndex
        for index in trimmed.indices.dropFirst() {
            let char = trimmed[index]
            if escaped { escaped = false; continue }
            if char == "\\" { escaped = true; continue }
            if char == "\"" { end = index; break }
        }
        guard end > trimmed.startIndex else { return nil }
        let literal = String(trimmed[trimmed.startIndex...end])
        return try? JSONDecoder().decode(String.self, from: Data("[\(literal)]".utf8).dropFirst().dropLast())
    }
}

enum AuditColumnName {
    static let maxBytes = 63

    static func make(_ path: [String]) -> String {
        let parts = path.map(sanitize)
        let name = "f_" + parts.joined(separator: "__")
        let clean = zip(path, parts).allSatisfy { raw, part in
            raw == part && !part.isEmpty && !part.contains("__") && !part.hasPrefix("_") && !part.hasSuffix("_")
        }
        guard !clean || name.utf8.count > maxBytes else { return name }
        return String(name.prefix(maxBytes - 9)) + "_" + hash(path.joined(separator: "\u{1F}"))
    }

    static func sanitize(_ key: String) -> String {
        String(key.lowercased().unicodeScalars.map { scalar in
            ("a" ... "z").contains(scalar) || ("0" ... "9").contains(scalar) || scalar == "_" ? Character(scalar) : "_"
        })
    }

    static func hash(_ text: String) -> String {
        let value = text.utf8.reduce(UInt32(2_166_136_261)) { ($0 ^ UInt32($1)) &* 16_777_619 }
        let hex = String(value, radix: 16)
        return String(repeating: "0", count: 8 - hex.count) + hex
    }
}

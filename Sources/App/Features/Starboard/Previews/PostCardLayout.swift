import Foundation

enum PostCardLayout {
    static let width: Double = 1000
    static let padding: Double = 48
    static let textSize: Double = 28
    static let lineHeight: Double = 40
    static let maxLines = 36
    static let quoteLines = 8

    static func advance(_ scalar: Unicode.Scalar) -> Double {
        let value = scalar.value
        if scalar.properties.isEmojiPresentation || (0x1F000...0x1FFFF).contains(value) { return 1.15 }
        if (0x2E80...0xA4CF).contains(value) || (0xAC00...0xD7A3).contains(value) || (0xF900...0xFAFF).contains(value) || (0xFF00...0xFF60).contains(value) { return 1.0 }
        if (0x0300...0x036F).contains(value) || (0xFE00...0xFE0F).contains(value) || value == 0x200D { return 0 }
        if "il.,:;'|!".unicodeScalars.contains(scalar) { return 0.3 }
        if "mwMW@".unicodeScalars.contains(scalar) { return 0.85 }
        if CharacterSet.uppercaseLetters.contains(scalar) || CharacterSet.decimalDigits.contains(scalar) { return 0.66 }
        return 0.55
    }

    static func measure(_ text: Substring, size: Double) -> Double {
        text.unicodeScalars.reduce(0) { $0 + advance($1) } * size
    }

    static func wrap(_ text: String, width: Double, size: Double) -> [String] {
        var lines: [String] = []
        for paragraph in text.split(separator: "\n", omittingEmptySubsequences: false) {
            var line = ""
            for word in paragraph.split(separator: " ", omittingEmptySubsequences: false) {
                let candidate = line.isEmpty ? String(word) : line + " " + word
                if measure(Substring(candidate), size: size) <= width {
                    line = candidate
                    continue
                }
                if !line.isEmpty { lines.append(line) }
                line = ""
                var piece = ""
                for char in word {
                    if measure(Substring(piece + String(char)), size: size) > width, !piece.isEmpty {
                        lines.append(piece)
                        piece = ""
                    }
                    piece.append(char)
                }
                line = piece
            }
            lines.append(line)
        }
        while lines.last?.isEmpty == true { lines.removeLast() }
        return lines
    }

    static func clipped(_ lines: [String], max: Int) -> (lines: [String], truncated: Bool) {
        guard lines.count > max else { return (lines, false) }
        var kept = Array(lines.prefix(max))
        kept[max - 1] = kept[max - 1].trimmingCharacters(in: .whitespaces) + " …"
        return (kept, true)
    }

    static func bodyLines(_ preview: LinkPreview) -> (lines: [String], truncated: Bool) {
        clipped(wrap(preview.text, width: width - 2 * padding, size: textSize), max: maxLines)
    }
}

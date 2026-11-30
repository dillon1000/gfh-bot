import Foundation

enum EmojiCheck {
    static func isValid(_ input: String) -> Bool {
        let text = input.trimmingCharacters(in: .whitespaces)
        if text.hasPrefix("<"), text.hasSuffix(">") {
            let parts = text.dropFirst().dropLast().split(separator: ":", omittingEmptySubsequences: false)
            guard parts.count == 3, parts[0].isEmpty || parts[0] == "a", !parts[1].isEmpty else { return false }
            return !parts[2].isEmpty && parts[2].allSatisfy(\.isNumber)
        }
        guard text.count == 1, let first = text.unicodeScalars.first else { return false }
        return first.properties.isEmojiPresentation || (first.properties.isEmoji && first.value > 0x7F)
    }
}

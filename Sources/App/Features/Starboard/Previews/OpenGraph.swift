import Foundation

struct OpenGraph: Sendable {
    var tags: [String: String] = [:]
    var title: String?

    init(_ html: String) {
        let head = html.range(of: "</head>", options: .caseInsensitive).map { String(html[..<$0.upperBound]) } ?? String(html.prefix(400_000))
        for tag in Self.matches(#"<meta\s[^>]*>"#, in: head) {
            guard let key = Self.attribute("property", in: tag) ?? Self.attribute("name", in: tag) ?? Self.attribute("itemprop", in: tag),
                  let content = Self.attribute("content", in: tag), !content.isEmpty else { continue }
            let name = key.lowercased()
            if tags[name] == nil { tags[name] = PreviewText.decode(content) }
        }
        title = Self.matches(#"<title[^>]*>[^<]*</title>"#, in: head).first.map {
            PreviewText.decode($0.replacingOccurrences(of: #"</?title[^>]*>"#, with: "", options: .regularExpression)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }

    subscript(_ keys: String...) -> String? {
        keys.lazy.compactMap { tags[$0] }.first { !$0.isEmpty }
    }

    var isEmpty: Bool { self["og:title", "twitter:title", "og:description", "description"] == nil }

    static func caption(_ html: String) -> String? {
        guard let start = html.range(of: "class=\"Caption\"") else { return nil }
        let tail = html[start.upperBound...]
        let end = tail.range(of: "class=\"CaptionComments\"")?.lowerBound ?? tail.range(of: "</div>")?.lowerBound ?? tail.endIndex
        var body = String(tail[..<end])
        if let open = body.firstIndex(of: ">") { body = String(body[body.index(after: open)...]) }
        body = body.replacingOccurrences(of: #"<br\s*/?>"#, with: "\n", options: .regularExpression)
        body = body.replacingOccurrences(of: #"<a class="CaptionUsername"[^>]*>[^<]*</a>"#, with: "", options: .regularExpression)
        body = body.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
        let text = PreviewText.clean(body)
        return text.isEmpty ? nil : text
    }

    private static func matches(_ pattern: String, in text: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return [] }
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { Range($0.range, in: text).map { String(text[$0]) } }
    }

    private static func attribute(_ name: String, in tag: String) -> String? {
        let pattern = "\\s\(name)\\s*=\\s*(\"([^\"]*)\"|'([^']*)')"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: tag, range: NSRange(tag.startIndex..., in: tag)) else { return nil }
        for group in [2, 3] {
            if let range = Range(match.range(at: group), in: tag) { return String(tag[range]) }
        }
        return nil
    }
}

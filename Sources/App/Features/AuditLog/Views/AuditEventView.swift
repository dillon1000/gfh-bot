import DiscordBM
import Foundation
import NIOCore

enum AuditEventView {
    static let limit = 4000
    static let fence = ("```json\n", "\n```")
    static let ellipsis = "\n…"

    static func post(title: String, bucket: AuditBucket, json: String, occurred: Date) -> AuditPost {
        let header = "**\(title)**"
        let fields = [
            "**Bucket**\n\(bucket.rawValue)",
            "**Source**\ngateway",
            "**Occurred**\n<t:\(Int(occurred.timeIntervalSince1970)):F>",
        ]
        let body = json.replacingOccurrences(of: "```", with: "`\u{200B}``")
        let budget = limit - ([header] + fields).reduce(0) { $0 + $1.utf16.count } - fence.0.utf16.count - fence.1.utf16.count
        let fits = body.utf16.count <= budget
        let shown = fits ? body : truncate(body, to: budget - ellipsis.utf16.count) + ellipsis
        let filename = "\(title).json"
        var children: [UIComponent] = [UI.text(header), UI.text(fence.0 + shown + fence.1)]
        if !fits { children.append(.file(.init(file: .init(url: .attachment(name: filename))))) }
        children += fields.map(UI.text)
        let files = fits ? [] : [RawFile(data: ByteBuffer(string: json), filename: filename)]
        return AuditPost(title: title, message: [UI.container(children, accent: bucket.accent)], files: files)
    }

    static func truncate(_ text: String, to budget: Int) -> String {
        var used = 0
        var lines: [Substring] = []
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let cost = line.utf16.count + (lines.isEmpty ? 0 : 1)
            guard used + cost <= budget else { break }
            lines.append(line)
            used += cost
        }
        if lines.isEmpty { return String(text.unicodeScalars.prefix(max(budget, 0)).map(Character.init)) }
        return lines.joined(separator: "\n")
    }
}

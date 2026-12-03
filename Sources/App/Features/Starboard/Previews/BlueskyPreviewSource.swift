import Foundation

struct BlueskyPreviewSource: Sendable {
    let http: PreviewHTTP

    func fetch(handle: String, post: String) async -> LinkPreview? {
        var components = URLComponents(string: "https://public.api.bsky.app/xrpc/app.bsky.feed.getPostThread")!
        components.queryItems = [
            .init(name: "uri", value: "at://\(handle)/app.bsky.feed.post/\(post)"),
            .init(name: "depth", value: "0"),
            .init(name: "parentHeight", value: "0"),
        ]
        guard let url = components.url?.absoluteString,
              let view = await http.json(BskyThread.self, url)?.thread.post else { return nil }
        var preview = LinkPreview(kind: .post, site: "Bluesky", url: "https://bsky.app/profile/\(handle)/post/\(post)")
        preview.name = view.author.displayName.flatMap { $0.isEmpty ? nil : $0 } ?? view.author.handle
        preview.handle = view.author.handle
        preview.avatar = view.author.avatar.map { $0.contains("@") ? $0 : $0 + "@jpeg" }
        preview.text = view.record.text ?? ""
        preview.media = Self.media(view.embed) + Self.media(view.embed?.media)
        if let quote = view.embed?.record?.quoted {
            preview.quote = PreviewQuote(name: quote.author?.displayName ?? quote.author?.handle ?? "", handle: quote.author?.handle, text: quote.value?.text ?? "")
        }
        if preview.media.isEmpty, let thumb = (view.embed?.external ?? view.embed?.media?.external)?.thumb {
            preview.media = [PreviewMedia(url: thumb)]
        }
        preview.stats = PreviewText.stats([(view.replyCount, "reply", "replies"), (view.repostCount, "repost", "reposts"), (view.likeCount, "like", "likes")])
        preview.date = view.record.createdAt.flatMap { ISO8601DateFormatter.fractional.date(from: $0) ?? ISO8601DateFormatter().date(from: $0) }
        preview.cap()
        return preview
    }

    private static func media(_ embed: BskyMedia?) -> [PreviewMedia] {
        guard let embed else { return [] }
        if let images = embed.images {
            return images.map { PreviewMedia(url: $0.fullsize, alt: $0.alt.flatMap { $0.isEmpty ? nil : $0 }) }
        }
        if let thumbnail = embed.thumbnail { return [PreviewMedia(url: thumbnail)] }
        return []
    }

    private static func media(_ embed: BskyEmbed?) -> [PreviewMedia] {
        guard let embed else { return [] }
        return media(BskyMedia(images: embed.images, thumbnail: embed.thumbnail, external: nil))
    }
}

extension ISO8601DateFormatter {
    nonisolated(unsafe) static let fractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
}

private struct BskyThread: Decodable {
    struct Thread: Decodable { let post: BskyPost }
    let thread: Thread
}

private struct BskyAuthor: Decodable {
    let handle: String
    let displayName: String?
    let avatar: String?
}

private struct BskyRecord: Decodable {
    let text: String?
    let createdAt: String?
}

private struct BskyImage: Decodable {
    let fullsize: String
    let alt: String?
}

private struct BskyExternal: Decodable {
    let thumb: String?
}

private struct BskyMedia: Decodable {
    let images: [BskyImage]?
    let thumbnail: String?
    let external: BskyExternal?
}

private struct BskyQuoted: Decodable {
    let author: BskyAuthor?
    let value: BskyRecord?
}

private struct BskyQuoteView: Decodable {
    let author: BskyAuthor?
    let value: BskyRecord?
    let record: BskyQuoted?

    var quoted: BskyQuoted? {
        if author != nil { return BskyQuoted(author: author, value: value) }
        return record
    }
}

private struct BskyEmbed: Decodable {
    let images: [BskyImage]?
    let thumbnail: String?
    let external: BskyExternal?
    let record: BskyQuoteView?
    let media: BskyMedia?
}

private struct BskyPost: Decodable {
    let author: BskyAuthor
    let record: BskyRecord
    let embed: BskyEmbed?
    let replyCount: Int?
    let repostCount: Int?
    let likeCount: Int?
}

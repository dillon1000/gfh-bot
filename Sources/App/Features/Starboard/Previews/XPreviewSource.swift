import Foundation

struct XPreviewSource: Sendable {
    let http: PreviewHTTP

    func fetch(_ id: String) async -> LinkPreview? {
        if let fx = await http.json(FxResponse.self, "https://api.fxtwitter.com/i/status/\(id)")?.tweet {
            return fx.preview
        }
        return await http.json(VxTweet.self, "https://api.vxtwitter.com/i/status/\(id)")?.preview
    }
}

private struct FxResponse: Decodable {
    let tweet: FxTweet?
}

private struct FxAuthor: Decodable {
    struct Verification: Decodable { let verified: Bool? }
    let name: String?
    let screen_name: String?
    let avatar_url: String?
    let verification: Verification?
}

private struct FxMedia: Decodable {
    struct Item: Decodable {
        let type: String?
        let url: String?
        let thumbnail_url: String?
        let altText: String?
    }
    let all: [Item]?
}

private struct FxArticle: Decodable {
    let title: String?
    let preview_text: String?
}

private struct FxQuote: Decodable {
    let text: String?
    let author: FxAuthor?
    let media: FxMedia?
}

private struct FxTweet: Decodable {
    let url: String?
    let text: String?
    let author: FxAuthor?
    let replies: Int?
    let retweets: Int?
    let likes: Int?
    let views: Int?
    let created_timestamp: Double?
    let media: FxMedia?
    let quote: FxQuote?
    let article: FxArticle?

    var preview: LinkPreview {
        var body = text ?? ""
        if body.isEmpty, let article { body = [article.title, article.preview_text].compactMap { $0 }.joined(separator: "\n\n") }
        var preview = LinkPreview(kind: .post, site: "X", url: url ?? "")
        preview.name = author?.name
        preview.handle = author?.screen_name
        preview.avatar = author?.avatar_url
        preview.verified = author?.verification?.verified == true
        preview.text = body
        preview.media = Self.media(media) + Self.media(quote?.media)
        if let quote, let author = quote.author {
            preview.quote = PreviewQuote(name: author.name ?? author.screen_name ?? "", handle: author.screen_name, text: quote.text ?? "")
        }
        preview.stats = PreviewText.stats([(replies, "reply", "replies"), (retweets, "repost", "reposts"), (likes, "like", "likes"), (views, "view", "views")])
        preview.date = created_timestamp.map { Date(timeIntervalSince1970: $0) }
        preview.cap()
        return preview
    }

    static func media(_ media: FxMedia?) -> [PreviewMedia] {
        (media?.all ?? []).compactMap { item in
            guard let url = item.url else { return nil }
            return PreviewMedia(url: url, video: item.type == "video" || item.type == "gif", alt: item.altText)
        }
    }
}

private struct VxTweet: Decodable {
    struct Media: Decodable {
        let type: String?
        let url: String?
        let altText: String?
    }
    struct Quote: Decodable {
        let text: String?
        let user_name: String?
        let user_screen_name: String?
    }
    let text: String?
    let tweetURL: String?
    let user_name: String?
    let user_screen_name: String?
    let user_profile_image_url: String?
    let likes: Int?
    let retweets: Int?
    let replies: Int?
    let date_epoch: Double?
    let media_extended: [Media]?
    let qrt: Quote?

    var preview: LinkPreview {
        var preview = LinkPreview(kind: .post, site: "X", url: tweetURL ?? "")
        preview.name = user_name
        preview.handle = user_screen_name
        preview.avatar = user_profile_image_url?.replacingOccurrences(of: "_normal.", with: "_200x200.")
        preview.text = text ?? ""
        preview.media = (media_extended ?? []).compactMap { item in
            item.url.map { PreviewMedia(url: $0, video: item.type == "video" || item.type == "gif", alt: item.altText) }
        }
        if let qrt {
            preview.quote = PreviewQuote(name: qrt.user_name ?? "", handle: qrt.user_screen_name, text: qrt.text ?? "")
        }
        preview.stats = PreviewText.stats([(replies, "reply", "replies"), (retweets, "repost", "reposts"), (likes, "like", "likes")])
        preview.date = date_epoch.map { Date(timeIntervalSince1970: $0) }
        preview.cap()
        return preview
    }
}

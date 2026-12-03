import Foundation

struct InstagramPreviewSource: Sendable {
    let http: PreviewHTTP

    func fetch(_ code: String) async -> LinkPreview? {
        let url = "https://www.instagram.com/p/\(code)/"
        if let html = await http.html("\(url)embed/captioned/", agent: PreviewHTTP.mobile),
           let media = Self.media(html) {
            return Self.preview(media, url: url, html: html)
        }
        var fallback = await OpenGraphSource(http: http).fetch(url, agents: [PreviewHTTP.facebook, PreviewHTTP.discord])
        fallback?.site = "Instagram"
        fallback?.kind = .post
        return fallback
    }

    static func media(_ html: String) -> IgMedia? {
        guard let start = html.range(of: "\"contextJSON\":") else { return nil }
        let tail = html[start.upperBound...]
        guard let literal = PreviewJSON.stringLiteral(tail),
              let data = literal.data(using: .utf8),
              let context = try? JSONDecoder().decode(IgContext.self, from: data) else { return nil }
        return context.gql_data?.shortcode_media
    }

    static func preview(_ media: IgMedia, url: String, html: String) -> LinkPreview {
        var preview = LinkPreview(kind: .post, site: "Instagram", url: url)
        preview.name = media.owner?.full_name.flatMap { $0.isEmpty ? nil : $0 } ?? media.owner?.username
        preview.handle = media.owner?.username
        preview.avatar = media.owner?.profile_pic_url
        preview.verified = media.owner?.is_verified == true
        preview.text = media.edge_media_to_caption?.edges.first?.node.text ?? OpenGraph.caption(html) ?? ""
        let children = media.edge_sidecar_to_children?.edges.map(\.node) ?? []
        preview.media = (children.isEmpty ? [media.node] : children).compactMap { node in
            if node.is_video == true, let video = node.video_url { return PreviewMedia(url: video, video: true) }
            return node.display_url.map { PreviewMedia(url: $0, alt: node.accessibility_caption) }
        }
        preview.stats = PreviewText.stats([
            (media.edge_media_to_comment?.count, "comment", "comments"),
            ((media.edge_liked_by ?? media.edge_media_preview_like)?.count, "like", "likes"),
        ])
        preview.date = media.taken_at_timestamp.map { Date(timeIntervalSince1970: $0) }
        preview.cap()
        return preview
    }
}

struct IgCount: Decodable { let count: Int? }

struct IgNode: Decodable {
    let display_url: String?
    let video_url: String?
    let is_video: Bool?
    let accessibility_caption: String?
}

struct IgMedia: Decodable {
    struct Owner: Decodable {
        let username: String?
        let full_name: String?
        let profile_pic_url: String?
        let is_verified: Bool?
    }
    struct Caption: Decodable {
        struct Edge: Decodable { struct Node: Decodable { let text: String? }; let node: Node }
        let edges: [Edge]
    }
    struct Children: Decodable {
        struct Edge: Decodable { let node: IgNode }
        let edges: [Edge]
    }
    let display_url: String?
    let video_url: String?
    let is_video: Bool?
    let accessibility_caption: String?
    let owner: Owner?
    let edge_media_to_caption: Caption?
    let edge_sidecar_to_children: Children?
    let edge_media_to_comment: IgCount?
    let edge_liked_by: IgCount?
    let edge_media_preview_like: IgCount?
    let taken_at_timestamp: Double?

    var node: IgNode { IgNode(display_url: display_url, video_url: video_url, is_video: is_video, accessibility_caption: accessibility_caption) }
}

private struct IgContext: Decodable {
    struct Gql: Decodable { let shortcode_media: IgMedia? }
    let gql_data: Gql?
}

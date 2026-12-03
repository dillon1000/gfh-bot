import Foundation

struct OpenGraphSource: Sendable {
    let http: PreviewHTTP

    func fetch(_ url: String, agents: [String] = PreviewHTTP.crawlers) async -> LinkPreview? {
        for agent in agents {
            guard let html = await http.html(url, agent: agent) else { continue }
            let graph = OpenGraph(html)
            if !graph.isEmpty, !Self.blocked(graph) { return Self.preview(graph, url: url) }
        }
        if let preview = await microlink(url) { return preview }
        return await reader(url)
    }

    static func preview(_ graph: OpenGraph, url: String) -> LinkPreview {
        var preview = LinkPreview(kind: .article, site: graph["og:site_name", "application-name"] ?? host(url), url: graph["og:url"] ?? url)
        preview.title = graph["og:title", "twitter:title"] ?? graph.title
        preview.text = graph["og:description", "twitter:description", "description"] ?? ""
        preview.name = graph["article:author", "author", "twitter:creator"].flatMap { $0.hasPrefix("http") ? nil : $0 }
        if let image = graph["og:image:secure_url", "og:image", "twitter:image", "twitter:image:src"] {
            preview.media = [PreviewMedia(url: absolute(image, base: url))]
        }
        preview.date = graph["article:published_time", "og:published_time", "date"].flatMap { ISO8601DateFormatter().date(from: $0) }
        preview.cap()
        return preview
    }

    static func blocked(_ graph: OpenGraph) -> Bool {
        let title = (graph["og:title"] ?? graph.title ?? "").lowercased()
        return ["just a moment", "attention required", "access denied", "are you a robot", "log in", "sign in", "403 forbidden", "captcha"].contains { title.contains($0) }
    }

    static func host(_ url: String) -> String {
        let host = URL(string: url)?.host ?? url
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    static func absolute(_ path: String, base: String) -> String {
        if path.hasPrefix("//") { return "https:" + path }
        guard !path.hasPrefix("http"), let base = URL(string: base), let url = URL(string: path, relativeTo: base) else { return path }
        return url.absoluteString
    }

    private func microlink(_ url: String) async -> LinkPreview? {
        var components = URLComponents(string: "https://api.microlink.io/")!
        components.queryItems = [.init(name: "url", value: url)]
        guard let endpoint = components.url?.absoluteString,
              let data = await http.json(Microlink.self, endpoint)?.data, let title = data.title else { return nil }
        var preview = LinkPreview(kind: .article, site: data.publisher ?? Self.host(url), url: data.url ?? url)
        preview.title = title
        preview.text = data.description ?? ""
        preview.name = data.author
        preview.media = data.image?.url.map { [PreviewMedia(url: $0)] } ?? []
        preview.date = data.date.flatMap { ISO8601DateFormatter.fractional.date(from: $0) ?? ISO8601DateFormatter().date(from: $0) }
        preview.cap()
        return preview
    }

    private func reader(_ url: String) async -> LinkPreview? {
        guard let data = await http.json(Reader.self, "https://r.jina.ai/\(url)")?.data,
              data.warning == nil, let title = data.title, !title.isEmpty else { return nil }
        var preview = LinkPreview(kind: .article, site: Self.host(url), url: url)
        preview.title = title
        let summary = data.description.flatMap { $0.isEmpty ? nil : $0 } ?? data.content.map { String($0.prefix(400)) }
        preview.text = summary ?? ""
        preview.cap()
        return preview
    }
}

private struct Microlink: Decodable {
    struct Image: Decodable { let url: String? }
    struct Payload: Decodable {
        let title: String?
        let description: String?
        let author: String?
        let publisher: String?
        let date: String?
        let url: String?
        let image: Image?
    }
    let data: Payload?
}

private struct Reader: Decodable {
    struct Payload: Decodable {
        let title: String?
        let description: String?
        let content: String?
        let warning: String?
    }
    let data: Payload?
}

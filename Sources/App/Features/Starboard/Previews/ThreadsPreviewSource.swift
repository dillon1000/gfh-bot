import Foundation

struct ThreadsPreviewSource: Sendable {
    let http: PreviewHTTP

    func fetch(_ url: URL) async -> LinkPreview? {
        for agent in [PreviewHTTP.discord, PreviewHTTP.facebook] {
            guard let html = await http.html(url.absoluteString, agent: agent) else { continue }
            let graph = OpenGraph(html)
            guard let title = graph["og:title"], title.contains(" on Threads") else { continue }
            var preview = LinkPreview(kind: .post, site: "Threads", url: url.absoluteString)
            let match = title.range(of: #"^(.*) \(@([^)]+)\) on Threads"#, options: .regularExpression)
            if match != nil, let open = title.range(of: " (@", options: .backwards) {
                preview.name = String(title[..<open.lowerBound])
                preview.handle = String(title[open.upperBound...].prefix { $0 != ")" })
            }
            preview.text = graph["og:description", "description"] ?? ""
            if let image = graph["og:image"] {
                if image.contains("t51.2885-19") {
                    preview.avatar = image
                } else {
                    preview.snapshot = image
                }
            }
            preview.cap()
            return preview
        }
        return nil
    }
}

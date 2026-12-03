import Foundation

struct StarPreviews: Sendable {
    let bot: Bot
    static let budget: Duration = .seconds(25)

    func refresh(_ post: StarPost) async {
        let found = PreviewLink.first(in: post.content)
        let key = found?.raw ?? ""
        let retry = post.preview == nil && post.embedPreview != nil && found != nil
        guard post.previewLink != key || retry else { return }
        post.previewLink = key
        post.preview = nil
        post.previewPNG = nil
        guard let found else { return }
        let http = PreviewHTTP(client: bot.app.http.client.shared)
        let logger = bot.logger
        let fetched: (LinkPreview, Data?)? = await Self.within(Self.budget) { () async -> (LinkPreview, Data?)? in
            guard let preview = await PreviewResolver(http: http).resolve(found.link) else { return nil }
            return (preview, preview.kind == .post && preview.snapshot == nil ? await PostCardImage.render(preview, http: http, logger: logger) : nil)
        }
        if let fetched {
            post.preview = fetched.0
            post.previewPNG = fetched.1
        } else {
            post.preview = post.embedPreview
        }
    }

    static func within<T: Sendable>(_ limit: Duration, _ body: @escaping @Sendable () async -> T?) async -> T? {
        await withTaskGroup(of: T?.self) { group in
            group.addTask { await body() }
            group.addTask {
                try? await Task.sleep(for: limit)
                return nil
            }
            let first = await group.next() ?? nil
            group.cancelAll()
            return first
        }
    }
}

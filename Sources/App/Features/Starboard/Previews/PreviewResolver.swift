import Foundation

struct PreviewResolver: Sendable {
    let http: PreviewHTTP

    func resolve(_ link: PreviewLink) async -> LinkPreview? {
        switch link {
        case let .x(id): await XPreviewSource(http: http).fetch(id)
        case let .bluesky(handle, post): await BlueskyPreviewSource(http: http).fetch(handle: handle, post: post)
        case let .threads(url): await ThreadsPreviewSource(http: http).fetch(url)
        case let .instagram(code): await InstagramPreviewSource(http: http).fetch(code)
        case let .web(url): await OpenGraphSource(http: http).fetch(url.absoluteString)
        }
    }
}

@testable import App
import Foundation
import Testing

@Suite struct StarPreviewTests {
    @Test func parsesLinks() {
        #expect(PreviewLink.parse("https://x.com/votehub/status/2128506859619295312?s=46") == .x(id: "2128506859619295312"))
        #expect(PreviewLink.parse("https://fixvx.com/a/status/12/photo/1") == .x(id: "12"))
        #expect(PreviewLink.parse("https://d.fxtwitter.com/a/status/34") == .x(id: "34"))
        #expect(PreviewLink.parse("https://bsky.app/profile/bsky.app/post/3l6") == .bluesky(handle: "bsky.app", post: "3l6"))
        #expect(PreviewLink.parse("https://www.kkinstagram.com/reel/Abc_1/") == .instagram(code: "Abc_1"))
        #expect(PreviewLink.parse("https://www.threads.net/@zuck/post/Dfa") == .threads(URL(string: "https://www.threads.com/@zuck/post/Dfa")!))
        #expect(PreviewLink.parse("https://cdn.example.com/cat.png") == nil)
        #expect(PreviewLink.parse("https://discord.com/channels/1/2/3") == nil)
        #expect(PreviewLink.first(in: "look <https://x.com/a/status/9>!")?.raw == "https://x.com/a/status/9")
    }

    @Test func formatsText() {
        #expect(PreviewText.compact(999) == "999")
        #expect(PreviewText.compact(3410) == "3.4K")
        #expect(PreviewText.compact(122_525) == "122K")
        #expect(PreviewText.compact(1_200_000) == "1.2M")
        #expect(PreviewText.decode("Mark (&#064;zuck) &amp; &#x2022; &quot;x&quot;") == "Mark (@zuck) & • \"x\"")
        #expect(PreviewText.stats([(1, "like", "likes"), (nil, "view", "views"), (2, "reply", "replies")]) == ["1 like", "2 replies"])
    }

    @Test func readsOpenGraph() {
        let html = #"<html><head><title>Fallback</title><meta property="og:title" content="Big &amp; Bold"><meta name='description' content='Desc'><meta property="og:image" content="/img.jpg"></head></html>"#
        let preview = OpenGraphSource.preview(OpenGraph(html), url: "https://www.example.com/a")
        #expect(preview.title == "Big & Bold")
        #expect(preview.text == "Desc")
        #expect(preview.site == "example.com")
        #expect(preview.media.first?.url == "https://www.example.com/img.jpg")
        #expect(OpenGraphSource.blocked(OpenGraph("<title>Just a moment...</title>")))
    }

    @Test func readsInstagramEmbed() throws {
        let context = #"{"gql_data":{"shortcode_media":{"display_url":"https://a/1.jpg","owner":{"username":"cat","is_verified":true},"edge_media_to_caption":{"edges":[{"node":{"text":"hi"}}]},"edge_sidecar_to_children":{"edges":[{"node":{"display_url":"https://a/1.jpg"}},{"node":{"is_video":true,"video_url":"https://a/2.mp4","display_url":"https://a/2.jpg"}}]},"edge_liked_by":{"count":1500}}}}"#
        let literal = String(data: try JSONEncoder().encode(context), encoding: .utf8)!
        let html = #"<script>{"contextJSON":"# + literal + "}</script>"
        let media = try #require(InstagramPreviewSource.media(html))
        let preview = InstagramPreviewSource.preview(media, url: "https://www.instagram.com/p/x/", html: html)
        #expect(preview.handle == "cat")
        #expect(preview.text == "hi")
        #expect(preview.media == [PreviewMedia(url: "https://a/1.jpg"), PreviewMedia(url: "https://a/2.mp4", video: true)])
        #expect(preview.stats == ["1.5K likes"])
    }

    @Test func wrapsAndClipsLongText() {
        var preview = LinkPreview(kind: .post, site: "X", url: "https://x.com")
        preview.text = String(repeating: "word ", count: 4000)
        let body = PostCardLayout.bodyLines(preview)
        #expect(body.truncated)
        #expect(body.lines.count == PostCardLayout.maxLines)
        #expect(PostCardLayout.wrap(String(repeating: "a", count: 300), width: 400, size: 28).count > 1)
        let svg = PostCardSVG.render(preview, avatar: nil)
        #expect(svg.contains("Full text attached"))
    }

    @Test func cardShowsGalleriesAndFullText() {
        var preview = LinkPreview(kind: .post, site: "X", url: "https://x.com/a/status/1")
        preview.text = String(repeating: "long ", count: 5000)
        preview.media = (0..<20).map { PreviewMedia(url: "https://m/\($0).jpg") }
        let post = StarPost(guildId: "g", channelId: "1", messageId: "2", authorId: "3", boardChannelId: "4")
        post.content = "https://x.com/a/status/1"
        post.previewLink = post.content
        post.preview = preview
        post.previewPNG = Data([1, 2, 3])
        let card = StarCard.render(post, jump: "https://discord.com/channels/g/1/2")
        #expect(card.files.map(\.filename) == [PostCardImage.filename, StarPreviewView.textFile])
        guard case let .container(container)? = card.message.first?.components.first else {
            Issue.record("Expected container")
            return
        }
        let galleries = container.components.compactMap { component -> Int? in
            if case let .mediaGallery(gallery) = component { return gallery.items.count }
            return nil
        }
        #expect(galleries == [1, 10, 10])
    }
}

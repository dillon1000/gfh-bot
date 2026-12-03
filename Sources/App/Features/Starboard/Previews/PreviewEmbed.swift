import DiscordBM
import Foundation

enum PreviewEmbed {
    static func from(_ embeds: [Embed]?) -> LinkPreview? {
        guard let embed = embeds?.first(where: { $0.url != nil && ($0.title != nil || $0.description != nil || $0.author != nil) }),
              let url = embed.url else { return nil }
        let social = embed.author != nil && (embed.title == nil || embed.provider?.name == nil)
        var preview = LinkPreview(kind: social ? .post : .article, site: embed.provider?.name ?? OpenGraphSource.host(url), url: url)
        preview.title = social ? nil : embed.title
        preview.name = embed.author?.name ?? (social ? embed.title : nil)
        preview.avatar = embed.author?.icon_url?.asString
        preview.text = embed.description ?? ""
        let images = (embeds ?? []).filter { $0.url == embed.url }.compactMap { ($0.image ?? $0.thumbnail)?.url.asString }
        preview.media = images.map { PreviewMedia(url: $0) }
        if let video = embed.video?.url.asString, preview.media.isEmpty { preview.media = [PreviewMedia(url: video, video: true)] }
        preview.date = embed.timestamp.map { $0.date }
        preview.cap()
        return preview
    }
}

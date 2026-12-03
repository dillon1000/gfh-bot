import DiscordBM

enum StarCard {
    static let gold = DiscordColor(value: 0xF1C40F)!

    static func render(_ post: StarPost, jump: String) -> (message: UIMessage, files: [RawFile]) {
        let header = "\(post.emoji) **\(post.count)** · <#\(post.channelId)>\n<@\(post.authorId)>"
        var children: [UIComponent] = [
            post.avatarURL.map { UI.section(header, accessory: .thumbnail(.init(media: .init(url: .exact($0))))) } ?? UI.text(header)
        ]
        var files: [RawFile] = []
        let content = post.preview == nil ? post.content : strip(post.content, link: post.previewLink)
        if !content.isEmpty { children.append(UI.text(MediaPick.clip(content))) }
        if let preview = post.preview {
            let rendered = StarPreviewView.render(preview, png: post.previewPNG)
            children += rendered.components
            files = rendered.files
        } else if let image = post.imageURL {
            children.append(.mediaGallery(.init(items: [.init(media: .init(url: .exact(image)))])))
        }
        var buttons = [UI.link("Jump", jump)]
        if let preview = post.preview, preview.url.hasPrefix("http") { buttons.append(UI.link(String(preview.site.prefix(30)), preview.url)) }
        children.append(UI.row(buttons))
        return ([UI.container(children, accent: gold)], files)
    }

    static func strip(_ content: String, link: String?) -> String {
        guard let link, !link.isEmpty else { return content }
        return content
            .replacingOccurrences(of: "<\(link)>", with: "")
            .replacingOccurrences(of: link, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

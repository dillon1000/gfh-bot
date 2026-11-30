import DiscordBM

enum StarCard {
    static let gold = DiscordColor(value: 0xF1C40F)!

    static func render(_ post: StarPost, jump: String) -> UIMessage {
        let header = "\(post.emoji) **\(post.count)** · <#\(post.channelId)>\n<@\(post.authorId)>"
        var children: [UIComponent] = [
            post.avatarURL.map { UI.section(header, accessory: .thumbnail(.init(media: .init(url: .exact($0))))) } ?? UI.text(header)
        ]
        if !post.content.isEmpty { children.append(UI.text(MediaPick.clip(post.content))) }
        if let image = post.imageURL {
            children.append(.mediaGallery(.init(items: [.init(media: .init(url: .exact(image)))])))
        }
        children.append(UI.row([UI.link("Jump", jump)]))
        return [UI.container(children, accent: gold)]
    }
}

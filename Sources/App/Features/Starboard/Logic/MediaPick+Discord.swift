import DiscordBM

extension MediaPick {
    static func image(attachments: [DiscordChannel.Message.Attachment]?, embeds: [Embed]?) -> String? {
        image(
            (attachments ?? []).map { MediaFile(url: $0.url, contentType: $0.content_type, filename: $0.filename) },
            embeds: (embeds ?? []).compactMap { ($0.image ?? $0.thumbnail)?.url.asString }
        )
    }

    static func avatar(_ user: DiscordUser?) -> String? {
        guard let user, let hash = user.avatar else { return nil }
        return "https://cdn.discordapp.com/avatars/\(user.id.rawValue)/\(hash).png"
    }
}

import Fluent
import Foundation

final class StarPost: Model, @unchecked Sendable {
    static let schema = "star_posts"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "channel_id") var channelId: String
    @Field(key: "message_id") var messageId: String
    @Field(key: "author_id") var authorId: String
    @OptionalField(key: "avatar_url") var avatarURL: String?
    @Field(key: "content") var content: String
    @OptionalField(key: "image_url") var imageURL: String?
    @Field(key: "emoji") var emoji: String
    @Field(key: "count") var count: Int
    @Field(key: "board_channel_id") var boardChannelId: String
    @OptionalField(key: "board_message_id") var boardMessageId: String?
    @Field(key: "deleted") var deleted: Bool
    @Field(key: "dirty") var dirty: Bool
    @Field(key: "attempts") var attempts: Int
    @OptionalField(key: "preview_link") var previewLink: String?
    @OptionalField(key: "preview") var preview: LinkPreview?
    @OptionalField(key: "preview_png") var previewPNG: Data?
    @OptionalField(key: "embed_preview") var embedPreview: LinkPreview?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(guildId: String, channelId: String, messageId: String, authorId: String, boardChannelId: String) {
        self.guildId = guildId
        self.channelId = channelId
        self.messageId = messageId
        self.authorId = authorId
        self.content = ""
        self.emoji = ""
        self.count = 0
        self.boardChannelId = boardChannelId
        self.deleted = false
        self.dirty = true
        self.attempts = 0
    }
}

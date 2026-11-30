import Fluent
import Foundation

final class StarReaction: Model, @unchecked Sendable {
    static let schema = "star_reactions"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "channel_id") var channelId: String
    @Field(key: "message_id") var messageId: String
    @Field(key: "author_id") var authorId: String
    @Field(key: "emoji") var emoji: String
    @Field(key: "display") var display: String
    @Field(key: "user_id") var userId: String
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(guildId: String, channelId: String, messageId: String, authorId: String, emoji: StarEmoji, userId: String) {
        self.guildId = guildId
        self.channelId = channelId
        self.messageId = messageId
        self.authorId = authorId
        self.emoji = emoji.key
        self.display = emoji.display
        self.userId = userId
    }
}

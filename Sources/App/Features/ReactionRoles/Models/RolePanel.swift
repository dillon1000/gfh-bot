import Fluent
import Foundation

final class RolePanel: Model, @unchecked Sendable {
    static let schema = "role_panels"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "channel_id") var channelId: String
    @OptionalField(key: "message_id") var messageId: String?
    @Field(key: "title") var title: String
    @OptionalField(key: "body") var body: String?
    @Field(key: "exclusive") var exclusive: Bool
    @Field(key: "created_by") var createdBy: String
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?
    @Children(for: \.$panel) var options: [RolePanelOption]

    init() {}

    init(guildId: String, channelId: String, title: String, body: String?, exclusive: Bool, createdBy: String) {
        self.guildId = guildId
        self.channelId = channelId
        self.title = title
        self.body = body
        self.exclusive = exclusive
        self.createdBy = createdBy
    }

    var sortedOptions: [RolePanelOption] { $options.value?.sorted { $0.position < $1.position } ?? [] }
}

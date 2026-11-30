import Fluent
import Foundation

final class RemovalSettings: Model, @unchecked Sendable {
    static let schema = "removal_settings"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "member_role_id") var memberRoleId: String
    @Field(key: "announce_channel_id") var announceChannelId: String

    init() {}

    init(guildId: String, memberRoleId: String, announceChannelId: String) {
        self.guildId = guildId
        self.memberRoleId = memberRoleId
        self.announceChannelId = announceChannelId
    }
}

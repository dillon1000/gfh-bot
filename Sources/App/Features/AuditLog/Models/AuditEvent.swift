import Fluent
import Foundation

final class AuditEvent: Model, @unchecked Sendable {
    static let schema = "audit_events"

    @ID(key: .id) var id: UUID?
    @Field(key: "name") var name: String
    @OptionalField(key: "guild_id") var guildId: String?
    @OptionalField(key: "channel_id") var channelId: String?
    @OptionalField(key: "user_id") var userId: String?
    @Field(key: "payload") var payload: [String: JSONValue]
    @Field(key: "received_at") var receivedAt: Date

    init() {}

    init(name: String, meta: EventMeta, payload: [String: JSONValue], receivedAt: Date) {
        id = UUID()
        self.name = name
        guildId = meta.guildId
        channelId = meta.channelId
        userId = meta.userId
        self.payload = payload
        self.receivedAt = receivedAt
    }
}

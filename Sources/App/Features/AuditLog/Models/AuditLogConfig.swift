import Fluent
import Foundation

final class AuditLogConfig: Model, @unchecked Sendable {
    static let schema = "audit_log_configs"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "main_channel_id") var mainChannelId: String
    @Field(key: "noisy_channel_id") var noisyChannelId: String
    @Timestamp(key: "updated_at", on: .update) var updatedAt: Date?

    init() {}

    init(guildId: String, mainChannelId: String, noisyChannelId: String) {
        self.guildId = guildId
        self.mainChannelId = mainChannelId
        self.noisyChannelId = noisyChannelId
    }

    var channels: LogChannels {
        LogChannels(main: mainChannelId, noisy: noisyChannelId)
    }
}

struct LogChannels: Sendable, Equatable {
    let main: String
    let noisy: String

    var all: Set<String> { [main, noisy] }
}

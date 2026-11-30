import Fluent
import Foundation

final class StarConfig: Model, @unchecked Sendable {
    static let schema = "star_configs"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "enabled") var enabled: Bool
    @Field(key: "channel_id") var channelId: String
    @Field(key: "threshold") var threshold: Int
    @Field(key: "emojis") var emojis: [String]
    @Field(key: "ignored") var ignored: [String]

    init() {}

    init(guildId: String, channelId: String, threshold: Int, emojis: [String]) {
        self.guildId = guildId
        self.enabled = true
        self.channelId = channelId
        self.threshold = threshold
        self.emojis = emojis
        self.ignored = []
    }

    var tracked: Set<String> { Set(emojis.compactMap { StarEmoji(text: $0)?.key }) }

    var rules: StarRules { StarRules(board: channelId, ignored: Set(ignored), tracked: tracked) }

    static func find(guild: String, on db: any Database) async throws -> StarConfig? {
        try await query(on: db).filter(\.$guildId == guild).first()
    }
}

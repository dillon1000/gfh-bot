import Fluent
import Foundation

final class MarketConfig: Model, @unchecked Sendable {
    static let schema = "market_configs"
    static let defaultStartingBalance = 1000.0
    static let defaultLiquidity = 100.0

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildID: String
    @OptionalField(key: "forum_channel_id") var forumChannelID: String?
    @Field(key: "starting_balance") var startingBalance: Double
    @Field(key: "default_liquidity") var defaultLiquidity: Double
    @Field(key: "enabled") var enabled: Bool

    init() {}

    init(guildID: String) {
        self.guildID = guildID
        startingBalance = Self.defaultStartingBalance
        defaultLiquidity = Self.defaultLiquidity
        enabled = false
    }

    static func forGuild(_ guildID: String, on db: any Database) async throws -> MarketConfig? {
        try await query(on: db).filter(\.$guildID == guildID).first()
    }

    static func requireEnabled(_ guildID: String, on db: any Database) async throws -> MarketConfig {
        guard let config = try await forGuild(guildID, on: db), config.enabled, config.forumChannelID != nil else {
            throw UserError("Markets are off. Run /market config set.")
        }
        return config
    }
}

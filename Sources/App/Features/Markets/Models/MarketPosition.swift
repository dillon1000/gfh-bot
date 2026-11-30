import Fluent
import Foundation

final class MarketPosition: Model, @unchecked Sendable {
    static let schema = "market_positions"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildID: String
    @Field(key: "market_id") var marketID: UUID
    @Field(key: "outcome_id") var outcomeID: UUID
    @Field(key: "user_id") var userID: String
    @Field(key: "side") var side: ShareSide
    @Field(key: "shares") var shares: Double
    @Field(key: "cost") var cost: Double
    @Field(key: "settled") var settled: Bool
    @Field(key: "payout") var payout: Double

    init() {}

    init(guildID: String, marketID: UUID, outcomeID: UUID, userID: String, side: ShareSide) {
        self.guildID = guildID
        self.marketID = marketID
        self.outcomeID = outcomeID
        self.userID = userID
        self.side = side
        shares = 0
        cost = 0
        settled = false
        payout = 0
    }
}

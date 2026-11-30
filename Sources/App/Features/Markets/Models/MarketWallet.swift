import Fluent
import Foundation

final class MarketWallet: Model, @unchecked Sendable {
    static let schema = "market_wallets"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildID: String
    @Field(key: "user_id") var userID: String
    @Field(key: "balance") var balance: Double
    @Field(key: "deposited") var deposited: Double

    init() {}

    init(guildID: String, userID: String, balance: Double) {
        self.guildID = guildID
        self.userID = userID
        self.balance = balance
        deposited = balance
    }
}

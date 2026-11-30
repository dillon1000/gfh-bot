import Fluent
import Foundation

final class MarketLedgerEntry: Model, @unchecked Sendable {
    static let schema = "market_ledger"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildID: String
    @Field(key: "user_id") var userID: String
    @OptionalField(key: "market_id") var marketID: UUID?
    @OptionalField(key: "outcome_id") var outcomeID: UUID?
    @Field(key: "kind") var kind: LedgerKind
    @OptionalField(key: "side") var side: ShareSide?
    @Field(key: "shares") var shares: Double
    @Field(key: "amount") var amount: Double
    @OptionalField(key: "probability") var probability: Double?
    @Field(key: "balance_after") var balanceAfter: Double
    @OptionalField(key: "actor_id") var actorID: String?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(wallet: MarketWallet, kind: LedgerKind, amount: Double, marketID: UUID? = nil, outcomeID: UUID? = nil, side: ShareSide? = nil, shares: Double = 0, probability: Double? = nil, actorID: String? = nil) {
        guildID = wallet.guildID
        userID = wallet.userID
        self.kind = kind
        self.amount = amount
        self.marketID = marketID
        self.outcomeID = outcomeID
        self.side = side
        self.shares = shares
        self.probability = probability
        self.actorID = actorID
        balanceAfter = wallet.balance
    }
}

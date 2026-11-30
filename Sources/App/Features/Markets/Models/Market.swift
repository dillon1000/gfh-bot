import Fluent
import Foundation

final class Market: Model, @unchecked Sendable {
    static let schema = "markets"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildID: String
    @Field(key: "number") var number: Int
    @Field(key: "question") var question: String
    @OptionalField(key: "details") var details: String?
    @Field(key: "mode") var mode: MarketMode
    @Field(key: "liquidity") var liquidity: Double
    @Field(key: "status") var status: MarketStatus
    @Field(key: "closes_at") var closesAt: Date
    @Field(key: "creator_id") var creatorID: String
    @Field(key: "button_style") var buttonStyle: OutcomeButtonStyle
    @Field(key: "tags") var tags: [String]
    @Field(key: "volume") var volume: Double
    @OptionalField(key: "thread_id") var threadID: String?
    @OptionalField(key: "message_id") var messageID: String?
    @Field(key: "dirty") var dirty: Bool
    @OptionalField(key: "rendered_at") var renderedAt: Date?
    @OptionalField(key: "resolved_at") var resolvedAt: Date?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(id: UUID = UUID(), guildID: String, number: Int, question: String, details: String?, mode: MarketMode, liquidity: Double, closesAt: Date, creatorID: String, buttonStyle: OutcomeButtonStyle, tags: [String]) {
        self.id = id
        self.guildID = guildID
        self.number = number
        self.question = question
        self.details = details
        self.mode = mode
        self.liquidity = liquidity
        self.closesAt = closesAt
        self.creatorID = creatorID
        self.buttonStyle = buttonStyle
        self.tags = tags
        status = .open
        volume = 0
        dirty = false
    }

    var title: String { "#\(number) \(question)" }
}

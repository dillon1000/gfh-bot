import Fluent
import Foundation

final class RemovalRequest: Model, @unchecked Sendable {
    static let schema = "removal_requests"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "target_id") var targetId: String
    @Field(key: "target_name") var targetName: String
    @Field(key: "requester_id") var requesterId: String
    @Field(key: "vote_channel_id") var voteChannelId: String
    @Field(key: "announce_channel_id") var announceChannelId: String
    @OptionalField(key: "announce_message_id") var announceMessageId: String?
    @Field(key: "status") var status: RemovalStatus
    @Field(key: "support_deadline") var supportDeadline: Date
    @OptionalField(key: "vote_at") var voteAt: Date?
    @OptionalField(key: "next_attempt_at") var nextAttemptAt: Date?
    @OptionalField(key: "give_up_at") var giveUpAt: Date?
    @Field(key: "attempts") var attempts: Int
    @OptionalField(key: "poll_id") var pollId: UUID?
    @OptionalField(key: "outcome") var outcome: Outcome?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?
    @Timestamp(key: "updated_at", on: .update) var updatedAt: Date?
    @Children(for: \.$request) var supports: [RemovalSupport]

    init() {}

    init(guildId: String, targetId: String, targetName: String, requesterId: String, voteChannelId: String, announceChannelId: String, now: Date) {
        self.guildId = guildId
        self.targetId = targetId
        self.targetName = targetName
        self.requesterId = requesterId
        self.voteChannelId = voteChannelId
        self.announceChannelId = announceChannelId
        status = .collecting
        supportDeadline = now.addingTimeInterval(RemovalRules.supportWindow)
        attempts = 0
    }

    var timeline: RemovalRules.Timeline {
        get { .init(status: status, supportDeadline: supportDeadline, voteAt: voteAt, nextAttemptAt: nextAttemptAt, giveUpAt: giveUpAt) }
        set {
            status = newValue.status
            supportDeadline = newValue.supportDeadline
            voteAt = newValue.voteAt
            nextAttemptAt = newValue.nextAttemptAt
            giveUpAt = newValue.giveUpAt
        }
    }
}

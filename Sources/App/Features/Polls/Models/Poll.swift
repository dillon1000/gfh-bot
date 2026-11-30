import Fluent
import Foundation

final class Poll: Model, @unchecked Sendable {
    static let schema = "polls"

    @ID(key: .id) var id: UUID?
    @Field(key: "guild_id") var guildId: String
    @Field(key: "channel_id") var channelId: String
    @OptionalField(key: "message_id") var messageId: String?
    @OptionalField(key: "thread_id") var threadId: String?
    @Field(key: "creator_id") var creatorId: String
    @Field(key: "mode") var mode: PollMode
    @Field(key: "question") var question: String
    @OptionalField(key: "details") var details: String?
    @Field(key: "choices") var choices: [PollChoice]
    @Field(key: "allow_other") var allowOther: Bool
    @Field(key: "anonymous") var anonymous: Bool
    @Field(key: "hide_results") var hideResults: Bool
    @Field(key: "allowed_roles") var allowedRoles: [String]
    @Field(key: "blocked_roles") var blockedRoles: [String]
    @OptionalField(key: "quorum") var quorum: Int?
    @OptionalField(key: "threshold") var threshold: Double?
    @OptionalField(key: "threshold_choice") var thresholdChoice: Int?
    @Field(key: "reminder_offsets") var reminderOffsets: [Int]
    @OptionalField(key: "reminder_role") var reminderRole: String?
    @Field(key: "thread") var thread: Bool
    @Field(key: "status") var status: PollStatus
    @OptionalField(key: "outcome") var outcome: Outcome?
    @Field(key: "closes_at") var closesAt: Date
    @OptionalField(key: "closed_at") var closedAt: Date?
    @OptionalField(key: "chart_dirty") var chartDirty: Bool?
    @OptionalField(key: "charted_at") var chartedAt: Date?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(config: PollConfig, guildId: String, creatorId: String, closesAt: Date) {
        self.guildId = guildId
        channelId = config.channel ?? ""
        self.creatorId = creatorId
        mode = config.mode
        question = config.question
        details = config.details
        choices = config.mode == .freeform ? [] : config.choices
        allowOther = config.mode != .freeform && config.allowOther
        anonymous = config.anonymous
        hideResults = config.hideResults
        allowedRoles = config.allowedRoles
        blockedRoles = config.blockedRoles
        quorum = config.quorum
        threshold = config.threshold
        thresholdChoice = config.thresholdChoice
        reminderOffsets = config.reminders
        reminderRole = config.reminderRole
        thread = config.thread
        status = .open
        self.closesAt = closesAt
    }

    var config: PollConfig {
        let span = closesAt.timeIntervalSince(createdAt ?? closesAt)
        return PollConfig(
            mode: mode, question: question, details: details, choices: choices, allowOther: allowOther,
            anonymous: anonymous, hideResults: hideResults, allowedRoles: allowedRoles, blockedRoles: blockedRoles,
            quorum: quorum, threshold: threshold, thresholdChoice: thresholdChoice,
            close: span > 60 ? TimeParser.format(span) : "1d",
            reminders: reminderOffsets, reminderRole: reminderRole, thread: thread, channel: channelId
        )
    }

    var rule: OutcomeRule { OutcomeRule(quorum: quorum, threshold: threshold, thresholdChoice: thresholdChoice) }
    var isOpen: Bool { status == .open }
}

import Fluent
import Foundation

final class PollVoteEvent: Model, @unchecked Sendable {
    static let schema = "poll_vote_events"

    @ID(key: .id) var id: UUID?
    @Parent(key: "poll_id") var poll: Poll
    @Field(key: "user_id") var userId: String
    @Field(key: "choices") var choices: [Int]
    @OptionalField(key: "other") var other: String?
    @OptionalField(key: "text") var text: String?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(pollId: UUID, userId: String, ballot: Ballot) {
        $poll.id = pollId
        self.userId = userId
        choices = ballot.choices
        other = ballot.other
        text = ballot.text
    }

    var entry: AuditEntry {
        AuditEntry(userId: userId, choices: choices, other: other, text: text, at: createdAt ?? .distantPast)
    }
}

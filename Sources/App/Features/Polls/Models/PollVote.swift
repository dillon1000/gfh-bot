import Fluent
import Foundation

final class PollVote: Model, @unchecked Sendable {
    static let schema = "poll_votes"

    @ID(key: .id) var id: UUID?
    @Parent(key: "poll_id") var poll: Poll
    @Field(key: "user_id") var userId: String
    @Field(key: "choices") var choices: [Int]
    @OptionalField(key: "other") var other: String?
    @OptionalField(key: "text") var text: String?
    @Timestamp(key: "updated_at", on: .update) var updatedAt: Date?
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(pollId: UUID, userId: String, ballot: Ballot) {
        $poll.id = pollId
        self.userId = userId
        apply(ballot)
    }

    func apply(_ ballot: Ballot) {
        choices = ballot.choices
        other = ballot.other
        text = ballot.text
    }

    var ballot: Ballot { Ballot(choices: choices, other: other, text: text) }
}

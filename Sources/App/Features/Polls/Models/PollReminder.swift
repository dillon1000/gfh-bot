import Fluent
import Foundation

final class PollReminder: Model, @unchecked Sendable {
    static let schema = "poll_reminders"

    @ID(key: .id) var id: UUID?
    @Parent(key: "poll_id") var poll: Poll
    @Field(key: "fire_at") var fireAt: Date
    @Field(key: "sent") var sent: Bool

    init() {}

    init(pollId: UUID, fireAt: Date) {
        $poll.id = pollId
        self.fireAt = fireAt
        sent = false
    }
}

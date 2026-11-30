import Fluent
import Foundation

extension PollService {
    func vote(_ poll: Poll, userId: String, roles: [String], ballot: Ballot, now: Date = Date()) async throws {
        try ensureCanVote(poll, roles: roles, now: now)
        let ballot = try Self.normalize(ballot, for: poll)
        let pollId = try poll.requireID()
        try await db.transaction { db in
            if let existing = try await PollVote.query(on: db).filter(\.$poll.$id == pollId).filter(\.$userId == userId).first() {
                existing.apply(ballot)
                try await existing.save(on: db)
            } else {
                try await PollVote(pollId: pollId, userId: userId, ballot: ballot).create(on: db)
            }
            try await PollVoteEvent(pollId: pollId, userId: userId, ballot: ballot).create(on: db)
        }
    }

    func ensureCanVote(_ poll: Poll, roles: [String], now: Date = Date()) throws {
        guard poll.isOpen, poll.closesAt > now else { throw UserError("Poll closed.") }
        guard Eligibility.canVote(roles: roles, allowed: poll.allowedRoles, blocked: poll.blockedRoles) else { throw UserError("Not eligible.") }
    }

    static func normalize(_ ballot: Ballot, for poll: Poll) throws -> Ballot {
        let clean = { (value: String?) -> String? in
            guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
            return String(value.prefix(1000))
        }
        switch poll.mode {
        case .freeform:
            guard let text = clean(ballot.text) else { throw UserError("Empty answer.") }
            return Ballot(choices: [], text: text)
        case .single, .multi:
            let choices = Array(Set(ballot.choices)).sorted()
            let other = poll.allowOther ? clean(ballot.other) : nil
            guard choices.allSatisfy(poll.choices.indices.contains) else { throw UserError("Bad choice.") }
            guard !choices.isEmpty || other != nil else { throw UserError("Pick a choice.") }
            if poll.mode == .single, choices.count + (other == nil ? 0 : 1) > 1 { throw UserError("Pick one.") }
            return Ballot(choices: choices, other: other)
        }
    }
}

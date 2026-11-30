import DiscordBM
import Fluent
import Foundation

extension PollService {
    func close(_ poll: Poll, now: Date = Date()) async throws {
        let tally = try await tally(poll)
        poll.status = .closed
        poll.closedAt = now
        poll.outcome = poll.rule.evaluate(tally)
        poll.chartedAt = now
        poll.chartDirty = false
        try await poll.save(on: db)
        try await clearReminders(poll)
        let image = await chart(poll, tally, hidden: false, now: now)
        let files = image.map { [$0.file] } ?? []
        try await refresh(poll, tally: tally, image: image)
        try await bot.send(ChannelSnowflake(poll.channelId), PollView.closed(poll, tally, url: url(poll), chart: image), files: files)
    }

    func cancel(_ poll: Poll) async throws {
        guard poll.isOpen else { throw UserError("Not open.") }
        poll.status = .cancelled
        poll.closedAt = Date()
        try await poll.save(on: db)
        try await clearReminders(poll)
        try await refresh(poll)
    }

    func reopen(_ poll: Poll, until closesAt: Date) async throws {
        guard !poll.isOpen else { throw UserError("Already open.") }
        poll.status = .open
        poll.outcome = nil
        poll.closedAt = nil
        poll.closesAt = closesAt
        try await poll.save(on: db)
        try await scheduleReminders(poll)
        try await refresh(poll)
    }

    func extend(_ poll: Poll, to closesAt: Date) async throws {
        guard poll.isOpen else { throw UserError("Not open.") }
        guard closesAt > poll.closesAt else { throw UserError("Must be later.") }
        poll.closesAt = closesAt
        try await poll.save(on: db)
        try await scheduleReminders(poll)
        try await refresh(poll)
    }

    func edit(_ poll: Poll, question: String, details: String?, closesAt: Date?) async throws {
        poll.question = question
        poll.details = details
        if let closesAt, poll.isOpen, closesAt != poll.closesAt {
            poll.closesAt = closesAt
            try await poll.save(on: db)
            try await scheduleReminders(poll)
        } else {
            try await poll.save(on: db)
        }
        try await refresh(poll)
    }

    func scheduleReminders(_ poll: Poll, now: Date = Date()) async throws {
        try await clearReminders(poll)
        let pollId = try poll.requireID()
        for offset in Set(poll.reminderOffsets) {
            let fireAt = poll.closesAt.addingTimeInterval(-TimeInterval(offset))
            guard fireAt > now else { continue }
            try await PollReminder(pollId: pollId, fireAt: fireAt).create(on: db)
        }
    }

    func clearReminders(_ poll: Poll) async throws {
        try await PollReminder.query(on: db).filter(\.$poll.$id == poll.requireID()).filter(\.$sent == false).delete()
    }
}

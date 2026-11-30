import DiscordBM
import Fluent
import Foundation

struct PollService: Sendable {
    let bot: Bot

    var db: any Database { bot.db }

    @discardableResult
    func publish(_ config: PollConfig, guildId: String, creatorId: String, now: Date = Date()) async throws -> Poll {
        try config.validate()
        let closesAt = try Self.closeDate(config.close, now: now)
        let poll = Poll(config: config, guildId: guildId, creatorId: creatorId, closesAt: closesAt)
        try await poll.save(on: db)
        do {
            let tally = Tally(choiceCount: poll.choices.count, ballots: [])
            let image = await chart(poll, tally, hidden: poll.hidesResults, now: now)
            poll.chartedAt = now
            let message = try await bot.send(ChannelSnowflake(poll.channelId), PollView.message(poll, tally, chart: image), files: image.map { [$0.file] } ?? [])
            poll.messageId = message.id.rawValue
            try await poll.save(on: db)
        } catch {
            try? await poll.delete(on: db)
            throw error
        }
        try await scheduleReminders(poll, now: now)
        if poll.thread, let messageId = poll.messageId {
            do {
                let thread = try await bot.client.createThreadFromMessage(
                    channelId: ChannelSnowflake(poll.channelId),
                    messageId: MessageSnowflake(messageId),
                    payload: .init(name: PollFormat.truncate(poll.question, 100))
                ).decode()
                poll.threadId = thread.id.rawValue
                try await poll.save(on: db)
            } catch {
                bot.logger.report(error: error)
            }
        }
        return poll
    }

    static func closeDate(_ raw: String, now: Date) throws -> Date {
        guard let date = TimeParser.resolve(raw, now: now) else { throw UserError("Bad time. Try 1d or 2026-12-31 18:00.") }
        guard date > now.addingTimeInterval(60) else { throw UserError("Time must be in the future.") }
        guard date < now.addingTimeInterval(366 * 86400) else { throw UserError("Max 1 year.") }
        return date
    }

    func find(_ raw: String?, guildId: String) async throws -> Poll {
        guard let raw, let id = UUID(uuidString: raw), let poll = try await Poll.find(id, on: db), poll.guildId == guildId else {
            throw UserError("Poll not found.")
        }
        return poll
    }

    func votes(_ poll: Poll) async throws -> [PollVote] {
        try await PollVote.query(on: db).filter(\.$poll.$id == poll.requireID()).sort(\.$createdAt).all()
    }

    func tally(_ poll: Poll) async throws -> Tally {
        Tally(choiceCount: poll.choices.count, ballots: try await votes(poll).map(\.ballot))
    }

    func refresh(_ poll: Poll, now: Date = Date()) async throws {
        guard poll.messageId != nil else { return }
        poll.chartedAt = now
        poll.chartDirty = false
        try await poll.save(on: db)
        let tally = try await tally(poll)
        try await refresh(poll, tally: tally, image: chart(poll, tally, hidden: poll.hidesResults, now: now))
    }

    func refresh(_ poll: Poll, tally: Tally, image: ChartImage?) async throws {
        guard let messageId = poll.messageId else { return }
        let message = PollView.message(poll, tally, chart: image)
        try await bot.edit(ChannelSnowflake(poll.channelId), MessageSnowflake(messageId), message, files: image.map { [$0.file] } ?? [])
    }

    func url(_ poll: Poll) -> String? {
        poll.messageId.map { bot.jumpURL(guild: poll.guildId, channel: poll.channelId, message: $0) }
    }

    func recent(guildId: String, limit: Int = 100) async throws -> [Poll] {
        try await Poll.query(on: db).filter(\.$guildId == guildId).sort(\.$createdAt, .descending).limit(limit).all()
    }
}

extension Poll {
    func canManage(userId: String, manager: Bool) -> Bool {
        manager || creatorId == userId
    }

    var hidesResults: Bool { hideResults && isOpen }

    func canSeeResults(userId: String, manager: Bool) -> Bool {
        !(hideResults && isOpen) || canManage(userId: userId, manager: manager)
    }
}

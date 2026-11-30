import DiscordBM
import Fluent
import Foundation

extension RemovalService {
    func tick(now: Date = Date()) async throws {
        let pending = try await RemovalRequest.query(on: db).filter(\.$status ~~ RemovalStatus.active).all()
        for request in pending {
            do {
                try await process(request, now: now)
            } catch {
                bot.logger.report(error: error)
            }
        }
    }

    func process(_ request: RemovalRequest, now: Date) async throws {
        if request.status == .voting {
            guard let pollId = request.pollId else { return }
            let poll = try await Poll.find(pollId, on: db)
            guard poll.map({ !$0.isOpen }) ?? true else { return }
            request.status = poll?.status == .closed ? .done : .failed
            request.outcome = poll?.outcome
            if request.outcome == .passed {
                do {
                    try await RemovalEnforcer(bot: bot).remove(request)
                } catch {
                    bot.logger.error("Removal enforcement failed: \(String(reflecting: error))")
                }
            }
            try await request.save(on: db)
            return try await refresh(request)
        }
        switch RemovalRules.step(request.timeline, now: now) {
        case .none:
            return
        case .expire:
            request.status = .expired
        case .giveUp:
            request.status = .failed
        case .startVote:
            request.attempts += 1
            do {
                let poll = try await startVote(request)
                request.pollId = poll.id
                request.status = .voting
                request.nextAttemptAt = nil
            } catch {
                bot.logger.warning("Removal vote failed: \(String(reflecting: error))")
                request.timeline = RemovalRules.afterFailure(request.timeline, now: now)
            }
        }
        try await request.save(on: db)
        try await refresh(request)
    }

    func startVote(_ request: RemovalRequest) async throws -> Poll {
        let settings = try await settings(guildId: request.guildId)
        let config = RemovalRules.pollConfig(
            name: request.targetName,
            supporters: try await supporters(request),
            memberRole: settings.memberRoleId,
            channel: request.voteChannelId
        )
        return try await PollService(bot: bot).publish(config, guildId: request.guildId, creatorId: "removals")
    }
}

import DiscordBM
import Fluent
import Foundation

extension PollService {
    static let chartThrottle: TimeInterval = 15
    static let chartFile = "poll.png"

    func chart(_ poll: Poll, _ tally: Tally, hidden: Bool, now: Date = Date()) async -> ChartImage? {
        guard poll.mode != .freeform else { return nil }
        do {
            let samples = hidden ? [] : try await PollVoteEvent.query(on: db)
                .filter(\.$poll.$id == poll.requireID())
                .sort(\.$createdAt)
                .all()
                .map { PollVoteSample(at: $0.createdAt ?? now, userId: $0.userId, choices: $0.choices, other: $0.other != nil) }
            let input = PollChartInput(poll: poll, tally: tally, hidden: hidden, samples: samples, now: now)
            return await ChartImage.render(PollChart.svg(input), filename: Self.chartFile, alt: "Poll results", logger: bot.logger)
        } catch {
            bot.logger.report(error: error)
            return nil
        }
    }

    func touch(_ poll: Poll, now: Date = Date()) async throws {
        if let last = poll.chartedAt, now.timeIntervalSince(last) < Self.chartThrottle {
            poll.chartDirty = true
            try await poll.save(on: db)
        } else {
            try await refresh(poll)
        }
    }

    func redrawDirty(now: Date = Date()) async throws {
        let dirty = try await Poll.query(on: db).filter(\.$chartDirty == true).limit(25).all()
        for poll in dirty {
            do {
                try await refresh(poll)
            } catch {
                bot.logger.report(error: error)
            }
        }
    }
}

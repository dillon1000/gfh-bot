import Foundation

enum RemovalRules {
    static let supportersNeeded = 3
    static let supportWindow: TimeInterval = 86400
    static let waitingPeriod: TimeInterval = 86400
    static let retryInterval: TimeInterval = 900
    static let retryWindow: TimeInterval = 5 * 86400
    static let voteDuration = "24h"
    static let passThreshold = 60.0

    struct Timeline: Sendable, Equatable {
        var status: RemovalStatus
        var supportDeadline: Date
        var voteAt: Date?
        var nextAttemptAt: Date?
        var giveUpAt: Date?
    }

    enum Step: Sendable, Equatable { case none, expire, startVote, giveUp }

    static func canSecond(_ timeline: Timeline, now: Date) -> Bool {
        timeline.status == .collecting && now < timeline.supportDeadline
    }

    static func afterSupport(_ timeline: Timeline, supporters: Int, now: Date) -> Timeline {
        guard timeline.status == .collecting, supporters >= supportersNeeded, now < timeline.supportDeadline else { return timeline }
        var next = timeline
        let voteAt = now.addingTimeInterval(waitingPeriod)
        next.status = .waiting
        next.voteAt = voteAt
        next.nextAttemptAt = voteAt
        next.giveUpAt = voteAt.addingTimeInterval(retryWindow)
        return next
    }

    static func step(_ timeline: Timeline, now: Date) -> Step {
        switch timeline.status {
        case .collecting:
            return now >= timeline.supportDeadline ? .expire : .none
        case .waiting:
            guard let due = timeline.nextAttemptAt ?? timeline.voteAt, now >= due else { return .none }
            if let giveUpAt = timeline.giveUpAt, now >= giveUpAt { return .giveUp }
            return .startVote
        default:
            return .none
        }
    }

    static func afterFailure(_ timeline: Timeline, now: Date) -> Timeline {
        var next = timeline
        let retry = now.addingTimeInterval(retryInterval)
        if let giveUpAt = timeline.giveUpAt, retry >= giveUpAt {
            next.status = .failed
            next.nextAttemptAt = nil
        } else {
            next.nextAttemptAt = retry
        }
        return next
    }

    static func pollConfig(name: String, supporters: [String], memberRole: String, channel: String) -> PollConfig {
        var config = PollConfig()
        config.mode = .single
        config.question = "Remove \(name) from membership?"
        config.details = "Supported by \(supporters.map { "<@\($0)>" }.joined(separator: ", "))."
        config.choices = [PollChoice(label: "Yes", emoji: "✅"), PollChoice(label: "No", emoji: "❌")]
        config.anonymous = false
        config.hideResults = false
        config.allowedRoles = [memberRole]
        config.threshold = passThreshold
        config.thresholdChoice = 0
        config.close = voteDuration
        config.channel = channel
        return config
    }
}

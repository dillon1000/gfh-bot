@testable import App
import Foundation
import Testing

@Suite struct RemovalRulesTests {
    let start = Date(timeIntervalSince1970: 1_800_000_000)

    var fresh: RemovalRules.Timeline {
        .init(status: .collecting, supportDeadline: start.addingTimeInterval(RemovalRules.supportWindow))
    }

    @Test func needsThreeSupporters() {
        let now = start.addingTimeInterval(3600)
        #expect(RemovalRules.afterSupport(fresh, supporters: 2, now: now) == fresh)
        let waiting = RemovalRules.afterSupport(fresh, supporters: 3, now: now)
        #expect(waiting.status == .waiting)
        #expect(waiting.voteAt == now.addingTimeInterval(86400))
        #expect(waiting.giveUpAt == now.addingTimeInterval(86400 * 6))
    }

    @Test func supportAfterDeadlineDoesNothing() {
        let late = start.addingTimeInterval(RemovalRules.supportWindow + 1)
        #expect(!RemovalRules.canSecond(fresh, now: late))
        #expect(RemovalRules.afterSupport(fresh, supporters: 3, now: late).status == .collecting)
    }

    @Test func expires() {
        #expect(RemovalRules.step(fresh, now: start.addingTimeInterval(100)) == .none)
        #expect(RemovalRules.step(fresh, now: start.addingTimeInterval(RemovalRules.supportWindow)) == .expire)
    }

    @Test func waitsThenStartsVote() {
        let waiting = RemovalRules.afterSupport(fresh, supporters: 3, now: start)
        #expect(RemovalRules.step(waiting, now: start.addingTimeInterval(86399)) == .none)
        #expect(RemovalRules.step(waiting, now: start.addingTimeInterval(86400)) == .startVote)
    }

    @Test func retriesEveryFifteenMinutesThenGivesUp() {
        var timeline = RemovalRules.afterSupport(fresh, supporters: 3, now: start)
        var now = timeline.voteAt!
        var attempts = 0
        while timeline.status == .waiting {
            #expect(RemovalRules.step(timeline, now: now) == .startVote)
            attempts += 1
            timeline = RemovalRules.afterFailure(timeline, now: now)
            if let next = timeline.nextAttemptAt {
                #expect(next == now.addingTimeInterval(900))
                #expect(RemovalRules.step(timeline, now: next.addingTimeInterval(-1)) == .none)
                now = next
            }
        }
        #expect(timeline.status == .failed)
        #expect(attempts == 5 * 24 * 4)
    }

    @Test func givesUpWhenTickedLate() {
        let waiting = RemovalRules.afterSupport(fresh, supporters: 3, now: start)
        #expect(RemovalRules.step(waiting, now: waiting.giveUpAt!) == .giveUp)
    }

    @Test func removalPoll() throws {
        let config = RemovalRules.pollConfig(name: "Sam", supporters: ["1", "2", "3"], memberRole: "r", channel: "c")
        #expect(config.question == "Remove Sam from membership?")
        #expect(config.details == "Supported by <@1>, <@2>, <@3>.")
        #expect(config.choices.map(\.label) == ["Yes", "No"])
        #expect(!config.anonymous)
        #expect(config.allowedRoles == ["r"])
        #expect(config.threshold == 60)
        #expect(config.thresholdChoice == 0)
        #expect(TimeParser.duration(config.close) == 86400)
        try config.validate()
    }

    @Test func statuses() {
        #expect(RemovalStatus.active == [.collecting, .waiting, .voting])
        #expect(!RemovalStatus.expired.isActive)
    }
}

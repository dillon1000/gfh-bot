@testable import App
import Testing

@Suite struct PollTallyTests {
    let ballots = [
        Ballot(choices: [0]), Ballot(choices: [0]), Ballot(choices: [0]),
        Ballot(choices: [1]), Ballot(choices: [], other: "Maybe"),
    ]

    @Test func counts() {
        let tally = Tally(choiceCount: 2, ballots: ballots)
        #expect(tally.counts == [3, 1])
        #expect(tally.other == 1)
        #expect(tally.voters == 5)
        #expect(tally.share(0) == 60)
        #expect(tally.otherShare == 20)
        #expect(tally.leader == 0)
    }

    @Test func multiCountsEachVoterOncePerChoice() {
        let tally = Tally(choiceCount: 3, ballots: [Ballot(choices: [0, 1, 1]), Ballot(choices: [1, 2]), Ballot(choices: [9])])
        #expect(tally.counts == [1, 2, 1])
        #expect(tally.voters == 3)
    }

    @Test func empty() {
        let tally = Tally(choiceCount: 2, ballots: [])
        #expect(tally.leader == nil)
        #expect(tally.share(0) == 0)
    }

    @Test func outcomes() {
        let tally = Tally(choiceCount: 2, ballots: ballots)
        #expect(OutcomeRule().evaluate(tally) == nil)
        #expect(OutcomeRule(quorum: 5).evaluate(tally) == .passed)
        #expect(OutcomeRule(quorum: 6).evaluate(tally) == .failedQuorum)
        #expect(OutcomeRule(threshold: 60, thresholdChoice: 0).evaluate(tally) == .passed)
        #expect(OutcomeRule(threshold: 61, thresholdChoice: 0).evaluate(tally) == .failedThreshold)
        #expect(OutcomeRule(threshold: 50, thresholdChoice: 1).evaluate(tally) == .failedThreshold)
        #expect(OutcomeRule(threshold: 50).evaluate(tally) == .passed)
        #expect(OutcomeRule(quorum: 10, threshold: 10).evaluate(tally) == .failedQuorum)
        #expect(OutcomeRule(threshold: 50).evaluate(Tally(choiceCount: 2, ballots: [])) == .failedThreshold)
    }

    @Test func eligibility() {
        #expect(Eligibility.canVote(roles: [], allowed: [], blocked: []))
        #expect(Eligibility.canVote(roles: ["a"], allowed: ["a", "b"], blocked: []))
        #expect(!Eligibility.canVote(roles: ["c"], allowed: ["a"], blocked: []))
        #expect(!Eligibility.canVote(roles: ["a", "x"], allowed: ["a"], blocked: ["x"]))
        #expect(!Eligibility.canVote(roles: ["x"], allowed: [], blocked: ["x"]))
    }
}

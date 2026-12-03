@testable import App
import Testing

@Suite struct PollConfigTests {
    func valid() -> PollConfig {
        var config = PollConfig()
        config.question = "Lunch?"
        config.choices = [PollChoice(label: "Pizza"), PollChoice(label: "Tacos")]
        config.channel = "1"
        return config
    }

    @Test func accepts() throws {
        try valid().validate()
        var freeform = valid()
        freeform.mode = .freeform
        freeform.choices = []
        try freeform.validate()
    }

    @Test func rejects() {
        var config = valid()
        config.question = " "
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.choices = [PollChoice(label: "Only")]
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.choices = (1...25).map { PollChoice(label: "\($0)") }
        config.allowOther = true
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.threshold = 120
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.thresholdChoice = 5
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.allowedRoles = ["a"]
        config.blockedRoles = ["a"]
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.reminders = [3600]
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.channel = nil
        #expect(throws: UserError.self) { try config.validate() }
        config = valid()
        config.mode = .freeform
        config.threshold = 50
        #expect(throws: UserError.self) { try config.validate() }
    }

    @Test func parsesChoiceLines() {
        let choices = PollChoice.parseLines("Yes | ✅\n\nNo\nCustom | <:party:123>\n | 🙂")
        #expect(choices == [PollChoice(label: "Yes", emoji: "✅"), PollChoice(label: "No"), PollChoice(label: "Custom", emoji: "<:party:123>")])
        #expect(PollChoice.parseLines(PollChoice.lines(choices)) == choices)
    }

    @Test func normalizesBallots() throws {
        let poll = Poll(config: valid(), guildId: "g", creatorId: "c", closesAt: .distantFuture)
        #expect(try PollService.normalize(Ballot(choices: [1]), for: poll) == Ballot(choices: [1]))
        #expect(throws: UserError.self) { try PollService.normalize(Ballot(choices: [0, 1]), for: poll) }
        #expect(throws: UserError.self) { try PollService.normalize(Ballot(choices: [7]), for: poll) }
        #expect(throws: UserError.self) { try PollService.normalize(Ballot(choices: [], other: "x"), for: poll) }
        poll.allowOther = true
        #expect(try PollService.normalize(Ballot(choices: [], other: " x "), for: poll) == Ballot(choices: [], other: "x"))
        poll.mode = .multi
        #expect(try PollService.normalize(Ballot(choices: [1, 0, 1], other: "y"), for: poll) == Ballot(choices: [0, 1], other: "y"))
        poll.mode = .freeform
        #expect(throws: UserError.self) { try PollService.normalize(Ballot(choices: [], text: "  "), for: poll) }
    }

    @Test func showsCreator() {
        let poll = Poll(config: valid(), guildId: "g", creatorId: "123", closesAt: .distantFuture)
        #expect(PollFormat.byline(poll).hasPrefix("By <@123> · "))
        #expect(PollFormat.status(poll, Tally(choiceCount: 2, ballots: [])).hasPrefix("0 voters · Closes"))
        poll.creatorId = "removals"
        #expect(PollFormat.creator(poll) == nil)
    }

    @Test func voteControls() {
        let poll = Poll(config: valid(), guildId: "g", creatorId: "c", closesAt: .distantFuture)
        poll.id = .init()
        guard case let .actionRow(row) = PollVoteControls.controls(poll).first, case .button = row.components.first else {
            Issue.record("Expected buttons")
            return
        }
        poll.mode = .multi
        guard case let .actionRow(multi) = PollVoteControls.controls(poll).first, case let .stringSelect(select) = multi.components.first else {
            Issue.record("Expected select")
            return
        }
        #expect(select.max_values == 2)
    }

    @Test func access() {
        let poll = Poll(config: valid(), guildId: "g", creatorId: "c", closesAt: .distantFuture)
        poll.hideResults = true
        #expect(!poll.canSeeResults(userId: "u", manager: false))
        #expect(poll.canSeeResults(userId: "c", manager: false))
        #expect(poll.canSeeResults(userId: "u", manager: true))
        poll.status = .closed
        #expect(poll.canSeeResults(userId: "u", manager: false))
        #expect(!poll.canManage(userId: "u", manager: false))
    }
}

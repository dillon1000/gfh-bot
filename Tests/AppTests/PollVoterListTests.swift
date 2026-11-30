@testable import App
import Testing

struct PollVoterListTests {
    let choices = [PollChoice(label: "Yes"), PollChoice(label: "No")]
    let entries = [
        PollVoterEntry(userId: "1", choices: [0], other: nil, text: nil),
        PollVoterEntry(userId: "2", choices: [1], other: nil, text: nil),
        PollVoterEntry(userId: "3", choices: [0], other: nil, text: nil),
        PollVoterEntry(userId: "4", choices: [], other: "Maybe", text: nil),
    ]

    @Test func namesVoters() {
        let sections = PollVoterList.sections(choices: choices, entries: entries, anonymous: false)
        #expect(sections[0] == "**Yes** · 2\n<@1> <@3>")
        #expect(sections[1] == "**No** · 1\n<@2>")
        #expect(sections[2] == "**Other** · 1\n• Maybe — <@4>")
    }

    @Test func anonymousHidesVoters() {
        let sections = PollVoterList.sections(choices: choices, entries: entries, anonymous: true)
        #expect(sections == ["**Yes** · 2", "**No** · 1", "**Other** · 1\n• Maybe"])
        #expect(!sections.joined().contains("<@"))
    }
}

@testable import App
import Testing

@Suite struct PollChoiceParseTests {
    @Test func emojiPrefix() {
        let choices = PollChoice.parseLines("🍕 Pizza\n<:taco:123> Tacos\n<a:spin:9> Spin\nSushi roll\n1 Thing\n🍣")
        #expect(choices == [
            PollChoice(label: "Pizza", emoji: "🍕"),
            PollChoice(label: "Tacos", emoji: "<:taco:123>"),
            PollChoice(label: "Spin", emoji: "<a:spin:9>"),
            PollChoice(label: "Sushi roll"),
            PollChoice(label: "1 Thing"),
            PollChoice(label: "🍣"),
        ])
        #expect(PollChoice.parseLines(PollChoice.lines(choices)) == choices)
    }

    @Test func emojiCheck() {
        #expect(PollChoice.isEmoji("✅"))
        #expect(PollChoice.isEmoji("❤️"))
        #expect(PollChoice.isEmoji("1️⃣"))
        #expect(PollChoice.isEmoji("<:x:1>"))
        #expect(!PollChoice.isEmoji("abc"))
        #expect(!PollChoice.isEmoji("1"))
        #expect(!PollChoice.isEmoji("<:broken>"))
    }
}

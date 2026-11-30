@testable import App
import DiscordBM
import Testing

@Suite struct StarboardTests {
    @Test func parsesUnicodeAndCustomEmojis() throws {
        let list = try EmojiList.parse("⭐ 🔥,<:pog:123> <a:dance:456>❤️")
        #expect(list.map(\.key) == ["⭐", "🔥", "123", "456", "❤"])
        #expect(list[2].display == "<:pog:123>")
    }

    @Test func variationSelectorDoesNotSplitKeys() {
        #expect(StarEmoji(text: "❤️")?.key == StarEmoji(text: "❤")?.key)
    }

    @Test func parsesTextStyleEmoji() throws {
        #expect(try EmojiList.parse("❤ ☺").map(\.key) == ["❤", "☺"])
    }

    @Test func parsesAny() throws {
        #expect(try EmojiList.parse(" ANY ").isEmpty)
    }

    @Test func rejectsBadEmojiInput() {
        #expect(throws: UserError.self) { try EmojiList.parse("star") }
        #expect(throws: UserError.self) { try EmojiList.parse("") }
        #expect(throws: UserError.self) { try EmojiList.parse("1") }
        #expect(throws: UserError.self) { try EmojiList.parse("<:bad:x>") }
        #expect(throws: UserError.self) { try EmojiList.parse("⭐🔥😀😂🎉👍") }
    }

    @Test func dedupesEmojis() throws {
        #expect(try EmojiList.parse("⭐⭐⭐").count == 1)
    }

    @Test func emojiKeysMatchGatewayEmoji() {
        #expect(StarEmoji(Emoji(id: EmojiSnowflake("123"), name: "pog"))?.key == StarEmoji(text: "<:pog:123>")?.key)
        #expect(StarEmoji(Emoji(id: EmojiSnowflake("9"), name: "d", animated: true))?.display == "<a:d:9>")
        #expect(StarEmoji(Emoji(name: "⭐"))?.key == "⭐")
        #expect(StarEmoji(Emoji()) == nil)
    }

    @Test func scoresUniqueReactorsOnTrackedEmojis() {
        let votes = [
            StarVote(emoji: "⭐", user: "a"), StarVote(emoji: "⭐", user: "b"), StarVote(emoji: "⭐", user: "a"),
            StarVote(emoji: "🔥", user: "a"), StarVote(emoji: "🔥", user: "b"), StarVote(emoji: "🔥", user: "c"),
        ]
        #expect(StarScore.best(votes, tracked: ["⭐"]) == StarTally(emoji: "⭐", count: 2))
        #expect(StarScore.best(votes, tracked: []) == StarTally(emoji: "🔥", count: 3))
        #expect(StarScore.best(votes, tracked: ["👍"]) == nil)
    }

    @Test func breaksTiesDeterministically() {
        let votes = [StarVote(emoji: "b", user: "1"), StarVote(emoji: "a", user: "1")]
        #expect(StarScore.best(votes, tracked: [])?.emoji == "a")
    }

    @Test func listingRespectsThresholdAndDeletion() {
        #expect(StarScore.listed(count: 3, threshold: 3, deleted: false))
        #expect(!StarScore.listed(count: 2, threshold: 3, deleted: false))
        #expect(!StarScore.listed(count: 9, threshold: 3, deleted: true))
    }

    @Test func eligibility() {
        let rules = StarRules(board: "board", ignored: ["muted"], tracked: ["⭐"])
        #expect(rules.watches(channel: "general"))
        #expect(!rules.watches(channel: "board"))
        #expect(!rules.watches(channel: "muted"))
        #expect(rules.tracks(emoji: "⭐"))
        #expect(!rules.tracks(emoji: "🔥"))
        #expect(StarRules(board: "b", ignored: [], tracked: []).tracks(emoji: "🔥"))
        #expect(StarRules.counts(reactor: "u", author: "a", isBot: false))
        #expect(!StarRules.counts(reactor: "a", author: "a", isBot: false))
        #expect(!StarRules.counts(reactor: "u", author: "a", isBot: true))
    }

    @Test func ranksByCountThenId() {
        let ranked = Ranking.top(["b", "a", "c", "c", "b", "c"], limit: 2)
        #expect(ranked == [RankEntry(id: "c", count: 3), RankEntry(id: "b", count: 2)])
        #expect(Ranking.top(["z", "y"]) == [RankEntry(id: "y", count: 1), RankEntry(id: "z", count: 1)])
    }

    @Test func picksFirstImage() {
        let files = [
            MediaFile(url: "doc", contentType: "application/pdf", filename: "a.pdf"),
            MediaFile(url: "pic", contentType: nil, filename: "b.PNG"),
            MediaFile(url: "late", contentType: "image/gif", filename: "c.gif"),
        ]
        #expect(MediaPick.image(files) == "pic")
        #expect(MediaPick.image([], embeds: ["embed"]) == "embed")
        #expect(MediaPick.image([MediaFile(url: "x", contentType: nil, filename: "noext")]) == nil)
    }

    @Test func clipsLongContent() {
        #expect(MediaPick.clip("short") == "short")
        let clipped = MediaPick.clip(String(repeating: "a", count: 50), max: 10)
        #expect(clipped.count == 10)
        #expect(clipped.hasSuffix("…"))
    }
}

@testable import App
import Testing

@Test func digestAggregatesByKey() {
    var digest = Digest()
    digest.add(key: "typing:1:2", text: "a typing")
    digest.add(key: "typing:1:2", text: "a typing")
    digest.add(key: "presence:1", text: "a online", replace: true)
    digest.add(key: "presence:1", text: "a idle", replace: true)
    #expect(digest.render(maxChars: 1000) == "a typing ×2\na idle ×2")
}

@Test func digestTruncatesWithRemainder() {
    var digest = Digest()
    for i in 0 ..< 50 { digest.add(key: "\(i)", text: String(repeating: "x", count: 20)) }
    let output = digest.render(maxChars: 100)
    #expect(output.count <= 100)
    #expect(output.hasSuffix("more"))
}

@Test func batcherRespectsCardAndCharLimits() {
    let cards = (0 ..< 20).map { AuditCard("T\($0)") }
    #expect(CardBatcher.batches(cards, maxCards: 8).map(\.count) == [8, 8, 4])
    let big = (0 ..< 3).map { _ in AuditCard(String(repeating: "y", count: 300)) }
    #expect(CardBatcher.batches(big, maxCards: 8, maxChars: 700).map(\.count) == [2, 1])
}

@Test func cardTextIsTruncated() {
    let card = AuditCard("Message deleted", [String(repeating: "z", count: 1000)])
    #expect(card.text.count == 450)
    #expect(card.text.hasPrefix("**Message deleted**\n"))
}

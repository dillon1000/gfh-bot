import DiscordBM

enum DigestView {
    static func message(_ digest: Digest) -> UIMessage {
        [UI.container([UI.text(digest.render(maxChars: 3900))])]
    }
}

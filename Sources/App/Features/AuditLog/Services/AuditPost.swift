import DiscordBM

struct AuditPost: Sendable {
    let title: String
    let message: UIMessage
    let files: [RawFile]
}

import DiscordBM

enum AuditLogViews {
    static func enabled(main: Bool) -> UIMessage {
        [UI.container([UI.text(main ? "**Audit log on.**" : "**Noisy log on.**")], accent: UI.success)]
    }
}

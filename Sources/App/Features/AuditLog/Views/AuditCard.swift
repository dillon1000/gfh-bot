import DiscordBM

struct AuditCard: Sendable, Equatable {
    enum Tone: Sendable { case info, added, removed, changed }

    var title: String
    var lines: [String]
    var tone: Tone

    init(_ title: String, _ lines: [String?] = [], tone: Tone = .changed) {
        self.title = title
        self.lines = lines.compactMap { $0 }
        self.tone = tone
    }

    var text: String {
        AuditText.truncate((["**\(title)**"] + lines).joined(separator: "\n"), 450)
    }

    var ui: Interaction.ActionRow {
        UI.container([UI.text(text)], accent: accent)
    }

    private var accent: DiscordColor {
        switch tone {
        case .info: UI.accent
        case .added: UI.success
        case .removed: UI.danger
        case .changed: UI.warning
        }
    }
}

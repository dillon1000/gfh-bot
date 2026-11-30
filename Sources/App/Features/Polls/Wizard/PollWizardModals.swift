import DiscordBM
import Foundation

enum PollWizardModals {
    static func open(_ ctx: InteractionContext, _ kind: String, _ draft: PollDraft) async throws {
        let config = draft.config
        let id = CustomID("poll", "wm", [kind])
        let value = { (key: String, current: String?) in draft.pending[key] ?? current }
        switch kind {
        case "text":
            try await ctx.modal(id, title: "Question", [
                UI.input("Question", "q", value: value("q", config.question.isEmpty ? nil : config.question), maxLength: 300),
                UI.input("Description", "d", long: true, value: value("d", config.details), required: false, maxLength: 2000),
            ])
        case "choices":
            try await ctx.modal(id, title: "Choices", [
                UI.input("One per line", "c", long: true, value: value("c", config.choices.isEmpty ? nil : PollChoice.lines(config.choices)), placeholder: "🍕 Pizza\n<:taco:123> Tacos\nSushi", maxLength: 3000),
            ])
        case "rules":
            try await ctx.modal(id, title: "Rules", [
                UI.input("Quorum (voters)", "quorum", value: value("quorum", config.quorum.map(String.init)), required: false, maxLength: 6),
                UI.input("Pass %", "threshold", value: value("threshold", config.threshold.map { String(Int($0)) }), required: false, maxLength: 5),
            ])
        default:
            let reminders = config.reminders.map { TimeParser.format(TimeInterval($0)) }.joined(separator: ", ")
            try await ctx.modal(id, title: "Schedule", [
                UI.input("Close (1d or 2026-12-31 18:00)", "close", value: value("close", config.close), maxLength: 60),
                UI.input("Reminders before close", "rem", value: value("rem", reminders), placeholder: "1h, 10m", required: false, maxLength: 100),
            ])
        }
    }

    static func submit(_ ctx: InteractionContext, _ kind: String, _ data: Interaction.ModalSubmit) async throws {
        var draft = try await ctx.loadPollDraft()
        var error: String?
        do {
            try apply(kind, data, to: &draft.config)
            draft.pending = [:]
        } catch let failure as UserError {
            error = failure.message
            draft.pending = Dictionary(uniqueKeysWithValues: keys(kind).map { ($0, data.value($0) ?? "") })
        }
        try await ctx.savePollDraft(draft)
        try await ctx.update(PollWizardView.message(draft, error: error))
    }

    private static func keys(_ kind: String) -> [String] {
        switch kind {
        case "text": ["q", "d"]
        case "choices": ["c"]
        case "rules": ["quorum", "threshold"]
        default: ["close", "rem"]
        }
    }

    private static func apply(_ kind: String, _ data: Interaction.ModalSubmit, to config: inout PollConfig) throws {
        switch kind {
        case "text":
            config.question = data.value("q") ?? ""
            config.details = data.value("d")
        case "choices":
            let choices = PollChoice.parseLines(data.value("c") ?? "")
            guard choices.count <= PollConfig.maxChoices else { throw UserError("Max 25 choices.") }
            if let bad = choices.first(where: { $0.emoji.map { !PollChoice.isEmoji($0) } ?? false }) { throw UserError("Bad emoji: \(bad.emoji ?? "")") }
            config.choices = choices
            if let index = config.thresholdChoice, !choices.indices.contains(index) { config.thresholdChoice = nil }
        case "rules":
            config.quorum = try parse(data.value("quorum"), "quorum") { Int($0).flatMap { $0 > 0 ? $0 : nil } }
            config.threshold = try parse(data.value("threshold"), "pass %") {
                Double($0.replacingOccurrences(of: "%", with: "")).flatMap { $0 > 0 && $0 <= 100 ? $0 : nil }
            }
        default:
            let close = data.value("close") ?? "1d"
            _ = try PollService.closeDate(close, now: Date())
            guard let reminders = TimeParser.durations(data.value("rem") ?? "") else { throw UserError("Bad reminders. Try 1h, 10m.") }
            config.close = close
            config.reminders = reminders.map { Int($0) }
        }
    }

    private static func parse<T>(_ raw: String?, _ name: String, _ transform: (String) -> T?) throws -> T? {
        guard let raw = raw?.trimmingCharacters(in: .whitespaces), !raw.isEmpty else { return nil }
        guard let value = transform(raw) else { throw UserError("Bad \(name).") }
        return value
    }
}

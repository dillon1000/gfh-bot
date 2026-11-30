import DiscordBM
import Foundation

enum WizardModals {
    static func open(_ ctx: InteractionContext, _ kind: String, _ config: PollConfig) async throws {
        let id = CustomID("poll", "wm", [kind])
        switch kind {
        case "text":
            try await ctx.modal(id, title: "Text", [
                UI.input("Question", "q", value: config.question.isEmpty ? nil : config.question, maxLength: 300),
                UI.input("Details", "d", long: true, value: config.details, required: false, maxLength: 2000),
            ])
        case "choices":
            try await ctx.modal(id, title: "Choices", [
                UI.input("One per line: label | emoji", "c", long: true, value: config.choices.isEmpty ? nil : PollChoice.lines(config.choices), placeholder: "Yes | ✅\nNo | ❌", maxLength: 3000),
            ])
        case "rules":
            try await ctx.modal(id, title: "Rules", [
                UI.input("Quorum (voters)", "quorum", value: config.quorum.map(String.init), required: false, maxLength: 6),
                UI.input("Pass threshold %", "threshold", value: config.threshold.map { String(Int($0)) }, required: false, maxLength: 5),
            ])
        default:
            try await ctx.modal(id, title: "Timing", [
                UI.input("Close (1d or 2026-12-31 18:00)", "close", value: config.close, maxLength: 60),
                UI.input("Reminders before close", "rem", value: config.reminders.map { TimeParser.format(TimeInterval($0)) }.joined(separator: ", "), placeholder: "1h, 10m", required: false, maxLength: 100),
            ])
        }
    }

    static func submit(_ ctx: InteractionContext, _ kind: String, _ data: Interaction.ModalSubmit) async throws {
        var draft = try await ctx.loadPollDraft()
        switch kind {
        case "text":
            draft.config.question = data.value("q") ?? ""
            draft.config.details = data.value("d")
        case "choices":
            let choices = PollChoice.parseLines(data.value("c") ?? "")
            guard choices.count <= PollConfig.maxChoices else { throw UserError("Max 25 choices.") }
            if let bad = choices.first(where: { $0.emoji != nil && Emoji.parse($0.emoji) == nil }) { throw UserError("Bad emoji: \(bad.emoji ?? "")") }
            draft.config.choices = choices
            if let index = draft.config.thresholdChoice, !choices.indices.contains(index) { draft.config.thresholdChoice = nil }
        case "rules":
            draft.config.quorum = try parse(data.value("quorum"), "Quorum") { Int($0).flatMap { $0 > 0 ? $0 : nil } }
            draft.config.threshold = try parse(data.value("threshold"), "Threshold") {
                Double($0.replacingOccurrences(of: "%", with: "")).flatMap { $0 > 0 && $0 <= 100 ? $0 : nil }
            }
            if draft.config.mode == .freeform { draft.config.threshold = nil }
        default:
            let close = data.value("close") ?? "1d"
            _ = try PollService.closeDate(close, now: Date())
            draft.config.close = close
            guard let reminders = TimeParser.durations(data.value("rem") ?? "") else { throw UserError("Bad reminders. Try 1h, 10m.") }
            draft.config.reminders = reminders.map { Int($0) }
        }
        try await ctx.savePollDraft(draft)
        try await ctx.update(WizardView.message(draft))
    }

    private static func parse<T>(_ raw: String?, _ name: String, _ transform: (String) -> T?) throws -> T? {
        guard let raw = raw?.trimmingCharacters(in: .whitespaces), !raw.isEmpty else { return nil }
        guard let value = transform(raw) else { throw UserError("Bad \(name.lowercased()).") }
        return value
    }
}

import DiscordBM

enum WizardPage: String, Codable, Sendable, CaseIterable {
    case basics, choices, access, rules, timing, post

    var label: String { rawValue.prefix(1).uppercased() + rawValue.dropFirst() }
}

struct PollDraft: Codable, Sendable {
    var config = PollConfig()
    var page = WizardPage.basics
}

extension InteractionContext {
    var pollDraftKey: String {
        get throws { "poll:\(try guildId().rawValue):\(userId.rawValue)" }
    }

    func loadPollDraft() async throws -> PollDraft {
        guard let draft = try await bot.drafts.get(pollDraftKey, as: PollDraft.self) else { throw UserError("Draft expired. Run /poll-builder.") }
        return draft
    }

    func savePollDraft(_ draft: PollDraft) async throws {
        try await bot.drafts.set(pollDraftKey, draft)
    }
}

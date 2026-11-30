import DiscordBM

struct PollDraft: Codable, Sendable {
    var config = PollConfig()
    var step = PollWizardStep.type
    var typed = false
    var pending: [String: String] = [:]
}

extension InteractionContext {
    var pollDraftKey: String {
        get throws { "pollwizard:\(try guildId().rawValue):\(userId.rawValue)" }
    }

    func loadPollDraft() async throws -> PollDraft {
        guard let draft = try? await bot.drafts.get(pollDraftKey, as: PollDraft.self) else { throw UserError("Draft expired. Run /poll-builder.") }
        return draft
    }

    func savePollDraft(_ draft: PollDraft) async throws {
        try await bot.drafts.set(pollDraftKey, draft)
    }
}

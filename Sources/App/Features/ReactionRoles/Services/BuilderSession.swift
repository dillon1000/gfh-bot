struct BuilderSession {
    let ctx: InteractionContext

    var key: String {
        get throws { "rr:builder:\(try ctx.guildId().rawValue):\(ctx.userId.rawValue)" }
    }

    func load() async throws -> PanelDraft {
        guard let draft = try await ctx.bot.drafts.get(try key, as: PanelDraft.self) else {
            throw UserError("Expired. Run /reaction-role-builder.")
        }
        return draft
    }

    func save(_ draft: PanelDraft) async throws {
        try await ctx.bot.drafts.set(try key, draft)
    }

    func clear() async throws {
        try await ctx.bot.drafts.delete(try key)
    }
}

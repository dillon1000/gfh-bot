import DiscordBM

enum BuilderCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try ctx.require(.manageRoles)
        let session = BuilderSession(ctx: ctx)
        let draft: PanelDraft
        if let id = data.string("panel") {
            draft = draftFrom(try await PanelStore.find(id, guild: try ctx.guildId().rawValue, on: ctx.db))
        } else if let saved = try await ctx.bot.drafts.get(try session.key, as: PanelDraft.self) {
            draft = saved
        } else {
            var fresh = PanelDraft()
            fresh.channelId = try ctx.channelId().rawValue
            draft = fresh
        }
        try await session.save(draft)
        try await ctx.reply(BuilderView.message(draft))
    }

    static func draftFrom(_ panel: RolePanel) -> PanelDraft {
        var draft = PanelDraft()
        draft.panelId = panel.id
        draft.title = panel.title
        draft.body = panel.body
        draft.exclusive = panel.exclusive
        draft.channelId = panel.channelId
        draft.roles = panel.sortedOptions.map { .init(id: $0.roleId, name: $0.label, label: $0.label, emoji: $0.emoji) }
        return draft
    }
}

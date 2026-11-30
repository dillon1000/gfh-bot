import DiscordBM

enum SelectionHandler {
    static func set(_ ctx: InteractionContext, _ id: CustomID, _ values: [String]) async throws {
        let panel = try await PanelStore.find(id[0], guild: try ctx.guildId().rawValue, on: ctx.db)
        let fromPicker = ctx.interaction.message?.flags?.contains(.ephemeral) == true
        if fromPicker { try await ctx.deferUpdate() } else { try await ctx.deferReply() }
        let result = try await RoleApplier(ctx: ctx).apply(panel, selected: values)
        if fromPicker {
            try await ctx.update(PanelView.picker(PanelContent(panel: panel), panelId: id[0] ?? "", current: result.after, notice: result.summary))
        } else {
            try await ctx.reply(result.summary)
        }
    }

    static func pick(_ ctx: InteractionContext, _ id: CustomID) async throws {
        let panel = try await PanelStore.find(id[0], guild: try ctx.guildId().rawValue, on: ctx.db)
        let current = RoleApplier(ctx: ctx).current(panel)
        try await ctx.reply(PanelView.picker(PanelContent(panel: panel), panelId: id[0] ?? "", current: current))
    }
}

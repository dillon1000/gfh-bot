enum ListPanelsCommand {
    static func run(_ ctx: InteractionContext) async throws {
        try ctx.require(.manageRoles)
        let guild = try ctx.guildId().rawValue
        let panels = try await PanelStore.all(guild: guild, on: ctx.db)
        try await ctx.reply(PanelListView.message(panels) { panel in
            panel.messageId.map { ctx.bot.jumpURL(guild: guild, channel: panel.channelId, message: $0) }
        })
    }
}

import DiscordBM

enum DeletePanelCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try ctx.require(.manageRoles)
        let panel = try await PanelStore.find(data.string("panel"), guild: try ctx.guildId().rawValue, on: ctx.db)
        if let message = panel.messageId {
            _ = try? await ctx.client.deleteMessage(channelId: ChannelSnowflake(panel.channelId), messageId: MessageSnowflake(message))
        }
        try await PanelStore.delete(panel, on: ctx.db)
        try await ctx.reply("Deleted.")
    }
}

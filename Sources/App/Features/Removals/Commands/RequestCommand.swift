import DiscordBM

enum RequestCommand {
    static func handle(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand, _ service: RemovalService) async throws {
        let settings = try await service.settings(guildId: ctx.guildId().rawValue)
        try RemoveCommand.requireMember(ctx, settings)
        let targetId = try data.requireString("member")
        guard targetId != ctx.userId.rawValue else { throw UserError("Not yourself.") }
        let snowflake = UserSnowflake(targetId)
        let user = data.resolved?.users?[snowflake]
        let member = data.resolved?.members?[snowflake]
        guard let member, member.roles?.contains(RoleSnowflake(settings.memberRoleId)) == true else { throw UserError("Not a member.") }
        let name = member.nick ?? user?.global_name ?? user?.username ?? "member"
        let request = try await service.request(
            settings: settings, targetId: targetId, targetName: name,
            requesterId: ctx.userId.rawValue, voteChannelId: data.string("vote_channel") ?? ctx.channelId().rawValue
        )
        var children: [UIComponent] = [UI.text("Requested.")]
        if let messageId = request.announceMessageId {
            children.append(UI.row([UI.link("View", ctx.bot.jumpURL(guild: request.guildId, channel: request.announceChannelId, message: messageId))]))
        }
        try await ctx.reply([UI.container(children)])
    }
}

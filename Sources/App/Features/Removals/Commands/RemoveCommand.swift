import DiscordBM
import Foundation

enum RemoveCommand {
    static let channelTypes: [DiscordChannel.Kind] = [.guildText, .guildAnnouncement]

    static var definition: Payloads.ApplicationCommandCreate {
        .init(name: "remove", description: "Membership removals", options: [
            .init(type: .subCommand, name: "configure", description: "Set member role and channel", options: [
                .init(type: .role, name: "role", description: "Member role", required: true),
                .init(type: .channel, name: "channel", description: "Announce channel", channel_types: channelTypes),
            ]),
            .init(type: .subCommand, name: "request", description: "Request a removal", options: [
                .init(type: .user, name: "member", description: "Member", required: true),
                .init(type: .channel, name: "vote_channel", description: "Vote channel", required: false, channel_types: channelTypes),
            ]),
            .init(type: .subCommand, name: "second", description: "Back a request", options: [
                .init(type: .user, name: "member", description: "Member", required: true),
            ]),
            .init(type: .subCommand, name: "status", description: "Request status", options: [
                .init(type: .user, name: "member", description: "Member", required: true),
            ]),
        ], contexts: [.guild])
    }

    static func handle(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        let service = RemovalService(bot: ctx.bot)
        let guildId = try ctx.guildId().rawValue
        switch data.path.first {
        case "configure":
            try ctx.require(.manageGuild)
            try await service.configure(guildId: guildId, roleId: data.requireString("role"), channelId: data.string("channel") ?? ctx.channelId().rawValue)
            try await ctx.reply("Saved.")
        case "request":
            try await RequestCommand.handle(ctx, data, service)
        case "second":
            let settings = try await service.settings(guildId: guildId)
            try requireMember(ctx, settings)
            guard let request = try await service.active(guildId: guildId, targetId: data.requireString("member")) else { throw UserError("No open request.") }
            try await service.second(request, userId: ctx.userId.rawValue)
            try await ctx.reply("Seconded.")
        case "status":
            _ = try await service.settings(guildId: guildId)
            guard let request = try await service.latest(guildId: guildId, targetId: data.requireString("member")) else { throw UserError("No requests.") }
            try await ctx.reply(RemovalView.status(request, supporters: service.supporters(request), pollURL: service.pollURL(request)))
        default:
            return
        }
    }

    static func requireMember(_ ctx: InteractionContext, _ settings: RemovalSettings) throws {
        guard ctx.roles.contains(RoleSnowflake(settings.memberRoleId)) else { throw UserError("Members only.") }
    }

    static func second(_ ctx: InteractionContext, _ id: CustomID) async throws {
        let service = RemovalService(bot: ctx.bot)
        let settings = try await service.settings(guildId: ctx.guildId().rawValue)
        try requireMember(ctx, settings)
        guard let raw = id[0], let uuid = UUID(uuidString: raw), let request = try await RemovalRequest.find(uuid, on: service.db), request.guildId == settings.guildId else {
            throw UserError("Request not found.")
        }
        try await service.second(request, userId: ctx.userId.rawValue)
        try await ctx.reply("Seconded.")
    }
}

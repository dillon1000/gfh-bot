import DiscordBM

enum CreatePanelCommand {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try ctx.require(.manageRoles)
        var draft = PanelDraft()
        draft.title = try data.requireString("title")
        draft.body = data.string("description")
        draft.exclusive = data.bool("exclusive") ?? false
        draft.channelId = try data.string("channel") ?? ctx.channelId().rawValue
        let ids = data.leafOptions.filter { $0.type == .role }.compactMap { option -> String? in
            if case let .string(id) = option.value { return id }
            return nil
        }
        draft.setRoles(ids, names: names(data.resolved))
        if draft.roles.isEmpty {
            try await ctx.bot.drafts.set(try key(ctx), draft)
            try await ctx.reply(picker())
            return
        }
        try await ctx.deferReply()
        let url = try await PanelPublisher(ctx: ctx).publish(draft)
        try await ctx.reply(NoticeView.done("Posted.", url: url))
    }

    static func rolesPicked(_ ctx: InteractionContext, _ data: Interaction.MessageComponent) async throws {
        try ctx.require(.manageRoles)
        guard var draft = try await ctx.bot.drafts.get(try key(ctx), as: PanelDraft.self) else { throw UserError("Expired.") }
        draft.setRoles(data.values ?? [], names: names(data.resolved))
        try await ctx.deferUpdate()
        do {
            let url = try await PanelPublisher(ctx: ctx).publish(draft)
            try await ctx.bot.drafts.delete(try key(ctx))
            try await ctx.update(NoticeView.done("Posted.", url: url))
        } catch let error as UserError {
            try await ctx.update(picker(notice: error.message))
        }
    }

    private static func picker(notice: String? = nil) -> UIMessage {
        [UI.container([
            UI.text(notice.map { "**\($0)**" } ?? "Pick roles."),
            UI.row([UI.roleSelect(CustomID("rr", "cr"), placeholder: "Roles", min: 1, max: PanelDraft.maxRoles)]),
        ])]
    }

    private static func key(_ ctx: InteractionContext) throws -> String {
        "rr:create:\(try ctx.guildId().rawValue):\(ctx.userId.rawValue)"
    }

    static func names(_ resolved: Interaction.ApplicationCommand.ResolvedData?) -> [String: String] {
        Dictionary((resolved?.roles ?? [:]).map { ($0.key.rawValue, $0.value.name) }, uniquingKeysWith: { first, _ in first })
    }
}

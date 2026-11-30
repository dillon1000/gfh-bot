import DiscordBM

enum BuilderActions {
    static func handle(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.MessageComponent) async throws {
        try ctx.require(.manageRoles)
        let session = BuilderSession(ctx: ctx)
        var draft = try await session.load()
        switch id[0] {
        case "roles":
            draft.setRoles(data.values ?? [], names: CreatePanelCommand.names(data.resolved))
        case "chan":
            draft.channelId = data.values?.first
        case "excl":
            draft.exclusive.toggle()
        case "text":
            return try await ctx.modal(CustomID("rr", "b", ["text"]), title: "Text", [
                UI.input("Title", "title", value: draft.title.isEmpty ? nil : draft.title, maxLength: 100),
                UI.input("Description", "body", long: true, value: draft.body, required: false, maxLength: 1000),
            ])
        case "role":
            guard let roleId = data.values?.first, let role = draft.roles.first(where: { $0.id == roleId }) else { return }
            return try await ctx.modal(CustomID("rr", "b", ["style", roleId]), title: String(role.name.prefix(45)), [
                UI.input("Label", "label", value: role.label, placeholder: role.name, required: false, maxLength: 100),
                UI.input("Emoji", "emoji", value: role.emoji, required: false, maxLength: 64),
            ])
        case "prev":
            return try await ctx.reply(PanelView.message(PanelContent(draft: draft), panelId: "preview", disabled: true))
        case "pub":
            return try await publish(ctx, session, draft)
        case "drop":
            try await session.clear()
            return try await ctx.update(NoticeView.text("Discarded."))
        default:
            return
        }
        try await session.save(draft)
        try await ctx.update(BuilderView.message(draft))
    }

    private static func publish(_ ctx: InteractionContext, _ session: BuilderSession, _ draft: PanelDraft) async throws {
        try await ctx.deferUpdate()
        do {
            let url = try await PanelPublisher(ctx: ctx).publish(draft)
            try await session.clear()
            try await ctx.update(NoticeView.done(draft.panelId == nil ? "Posted." : "Saved.", url: url))
        } catch let error as UserError {
            try await ctx.update(BuilderView.message(draft, notice: error.message))
        }
    }
}

import Foundation

import DiscordBM

enum BuilderModals {
    static func handle(_ ctx: InteractionContext, _ id: CustomID, _ data: Interaction.ModalSubmit) async throws {
        try ctx.require(.manageRoles)
        let session = BuilderSession(ctx: ctx)
        var draft = try await session.load()
        var notice: String?
        switch id[0] {
        case "text":
            draft.title = data.value("title") ?? draft.title
            draft.body = data.value("body")
        case "style":
            guard let roleId = id[1] else { return }
            let emoji = data.value("emoji")?.trimmingCharacters(in: .whitespaces)
            if let emoji, !EmojiCheck.isValid(emoji) {
                notice = "Bad emoji."
                draft.style(roleId, label: data.value("label"), emoji: draft.roles.first { $0.id == roleId }?.emoji)
            } else {
                draft.style(roleId, label: data.value("label"), emoji: emoji)
            }
        default:
            return
        }
        try await session.save(draft)
        try await ctx.update(BuilderView.message(draft, notice: notice))
    }
}

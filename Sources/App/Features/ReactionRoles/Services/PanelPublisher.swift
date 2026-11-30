import DiscordBM
import Fluent
import Foundation

struct PanelPublisher {
    let ctx: InteractionContext

    func publish(_ draft: PanelDraft) async throws -> String {
        if let missing = draft.missing { throw UserError(missing) }
        let guild = try ctx.guildId()
        let names = try await checkRoles(draft.roles.map(\.id), guild: guild)
        var resolved = draft
        for index in resolved.roles.indices {
            resolved.roles[index].name = names[resolved.roles[index].id] ?? resolved.roles[index].name
        }
        let (panel, previous) = try await save(resolved, guild: guild.rawValue)
        let message = try await post(panel, previous: previous)
        return ctx.bot.jumpURL(guild: guild.rawValue, channel: panel.channelId, message: message)
    }

    private func checkRoles(_ ids: [String], guild: GuildSnowflake) async throws -> [String: String] {
        if let perms = ctx.interaction.app_permissions, !perms.contains(.administrator), !perms.contains(.manageRoles) {
            throw UserError("I need Manage Roles.")
        }
        let roles = try await ctx.client.listGuildRoles(id: guild).decode()
        let me = try await ctx.client.getGuildMember(guildId: guild, userId: UserSnowflake(ctx.interaction.application_id.rawValue)).decode()
        let blocked = RoleAccess.blocked(
            ids,
            roles: roles.map { RoleFacts(id: $0.id.rawValue, position: $0.position, managed: $0.managed) },
            botRoles: me.roles.map(\.rawValue),
            guildId: guild.rawValue
        )
        if !blocked.isEmpty {
            throw UserError("Can't assign \(blocked.map { "<@&\($0)>" }.joined(separator: " ")). Move my role above them.")
        }
        return Dictionary(roles.map { ($0.id.rawValue, $0.name) }, uniquingKeysWith: { first, _ in first })
    }

    private func save(_ draft: PanelDraft, guild: String) async throws -> (RolePanel, (channel: String, message: String)?) {
        let existing: RolePanel? = if let id = draft.panelId { try await PanelStore.find(id.uuidString, guild: guild, on: ctx.db) } else { nil }
        let previous = existing.flatMap { panel in panel.messageId.map { (channel: panel.channelId, message: $0) } }
        let creator = ctx.userId.rawValue
        let panel = try await ctx.db.transaction { db -> RolePanel in
            let panel = existing ?? RolePanel(guildId: guild, channelId: "", title: "", body: nil, exclusive: false, createdBy: creator)
            panel.channelId = draft.channelId ?? ""
            panel.title = draft.title
            panel.body = draft.body
            panel.exclusive = draft.exclusive
            try await panel.save(on: db)
            let id = try panel.requireID()
            try await RolePanelOption.query(on: db).filter(\.$panel.$id == id).delete()
            for (index, role) in draft.roles.enumerated() {
                try await RolePanelOption(panelId: id, roleId: role.id, label: String((role.label ?? role.name).prefix(100)), emoji: role.emoji, position: index).create(on: db)
            }
            return panel
        }
        return (try await PanelStore.find(panel.id?.uuidString, guild: guild, on: ctx.db), previous)
    }

    private func post(_ panel: RolePanel, previous: (channel: String, message: String)?) async throws -> String {
        let view = PanelView.message(PanelContent(panel: panel), panelId: try panel.requireID().uuidString)
        if let previous, previous.channel == panel.channelId,
           (try? await ctx.bot.edit(ChannelSnowflake(previous.channel), MessageSnowflake(previous.message), view)) != nil {
            return previous.message
        }
        let sent: DiscordChannel.Message
        do {
            sent = try await ctx.bot.send(ChannelSnowflake(panel.channelId), view)
        } catch {
            if previous == nil { try? await PanelStore.delete(panel, on: ctx.db) }
            throw UserError("Can't post in <#\(panel.channelId)>.")
        }
        if let previous {
            _ = try? await ctx.client.deleteMessage(channelId: ChannelSnowflake(previous.channel), messageId: MessageSnowflake(previous.message))
        }
        panel.messageId = sent.id.rawValue
        try await panel.save(on: ctx.db)
        return sent.id.rawValue
    }
}

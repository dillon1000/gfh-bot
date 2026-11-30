import DiscordBM

struct RoleApplier {
    let ctx: InteractionContext

    func apply(_ panel: RolePanel, selected: [String]) async throws -> (summary: String, after: Set<String>) {
        let content = PanelContent(panel: panel)
        let change = RoleChange.compute(
            panel: content.items.map(\.roleId),
            current: Set(ctx.roles.map(\.rawValue)),
            selected: selected,
            exclusive: panel.exclusive
        )
        let guild = try ctx.guildId()
        for role in change.remove {
            try check(await ctx.client.deleteGuildMemberRole(guildId: guild, userId: ctx.userId, roleId: RoleSnowflake(role), reason: "Role panel"))
        }
        for role in change.add {
            try check(await ctx.client.addGuildMemberRole(guildId: guild, userId: ctx.userId, roleId: RoleSnowflake(role), reason: "Role panel"))
        }
        return (change.summary(labels: content.labels), change.after)
    }

    func current(_ panel: RolePanel) -> Set<String> {
        Set(ctx.roles.map(\.rawValue)).intersection(panel.sortedOptions.map(\.roleId))
    }

    private func check(_ response: DiscordHTTPResponse) throws {
        switch response.status.code {
        case 200..<300: return
        case 403: throw UserError("Can't manage that role. Ask an admin to check my role order.")
        case 404: throw UserError("Role no longer exists.")
        default: try response.guardSuccess()
        }
    }
}

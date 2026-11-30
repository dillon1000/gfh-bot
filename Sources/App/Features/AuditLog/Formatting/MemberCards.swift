import DiscordBM

extension AuditFormatter {
    func memberCard(_ event: Gateway.Event) async -> AuditCard? {
        switch event.data {
        case let .guildMemberAdd(member):
            await cache.setMember(guild: guildId, user: member.user.id.rawValue, state(member))
            return AuditCard("Joined", [identity(member.user), "Created \(AuditText.time(AuditText.created(member.user.id.rawValue)))"], tone: .added)
        case let .guildMemberRemove(payload):
            return AuditCard("Left", [identity(payload.user)], tone: .removed)
        case let .guildMemberUpdate(member):
            return await updated(member)
        case let .guildBanAdd(ban):
            return AuditCard("Banned", [identity(ban.user)], tone: .removed)
        case let .guildBanRemove(ban):
            return AuditCard("Unbanned", [identity(ban.user)], tone: .added)
        default:
            return nil
        }
    }

    func seed(_ guild: Gateway.GuildCreate) async {
        for member in guild.members {
            guard let user = member.user else { continue }
            let value = AuditCache.Member(nick: member.nick, roles: member.roles.map(\.rawValue), timeoutUntil: member.communication_disabled_until?.date)
            await cache.setMember(guild: guildId, user: user.id.rawValue, value)
        }
    }

    private func updated(_ member: Gateway.GuildMemberAdd) async -> AuditCard? {
        let userId = member.user.id.rawValue
        let new = state(member)
        let old = await cache.member(guild: guildId, user: userId)
        guard old != new else { return nil }
        await cache.setMember(guild: guildId, user: userId, new)
        let lines = MemberChanges.lines(old: old, new: new)
        guard !lines.isEmpty else { return nil }
        return AuditCard("Member updated", [identity(member.user)] + lines)
    }

    private func state(_ member: Gateway.GuildMemberAdd) -> AuditCache.Member {
        AuditCache.Member(nick: member.nick, roles: member.roles.map(\.rawValue), timeoutUntil: member.communication_disabled_until?.date)
    }

    private func identity(_ user: DiscordUser) -> String {
        "\(AuditText.user(user.id.rawValue)) · \(user.username)"
    }
}

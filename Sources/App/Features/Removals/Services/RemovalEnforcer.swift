import DiscordBM

struct RemovalEnforcer: Sendable {
    let bot: Bot

    func remove(_ request: RemovalRequest) async throws {
        let guild = GuildSnowflake(request.guildId)
        let reason = "Removal vote passed"
        let invites = try await bot.client.listGuildInvites(guildId: guild).decode()
        for code in RemovalInvites.codes(invites.map { ($0.code, $0.inviter?.id.rawValue) }, createdBy: request.targetId) {
            try await bot.client.revokeInvite(code: code, reason: reason).guardSuccess()
        }
        try await bot.client.banUserFromGuild(guildId: guild, userId: UserSnowflake(request.targetId), reason: reason, payload: .init()).guardSuccess()
    }
}

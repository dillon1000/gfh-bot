import DiscordBM
import Fluent
import Foundation

struct RemovalService: Sendable {
    let bot: Bot

    var db: any Database { bot.db }

    func settings(guildId: String) async throws -> RemovalSettings {
        guard let settings = try await RemovalSettings.query(on: db).filter(\.$guildId == guildId).first() else {
            throw UserError("Not configured. Ask an admin to run /remove configure.")
        }
        return settings
    }

    func configure(guildId: String, roleId: String, channelId: String) async throws {
        let settings = try await RemovalSettings.query(on: db).filter(\.$guildId == guildId).first()
            ?? RemovalSettings(guildId: guildId, memberRoleId: roleId, announceChannelId: channelId)
        settings.memberRoleId = roleId
        settings.announceChannelId = channelId
        try await settings.save(on: db)
    }

    func active(guildId: String, targetId: String) async throws -> RemovalRequest? {
        try await RemovalRequest.query(on: db)
            .filter(\.$guildId == guildId)
            .filter(\.$targetId == targetId)
            .filter(\.$status ~~ RemovalStatus.active)
            .first()
    }

    func latest(guildId: String, targetId: String) async throws -> RemovalRequest? {
        try await RemovalRequest.query(on: db)
            .filter(\.$guildId == guildId)
            .filter(\.$targetId == targetId)
            .sort(\.$createdAt, .descending)
            .first()
    }

    func supporters(_ request: RemovalRequest) async throws -> [String] {
        try await RemovalSupport.query(on: db).filter(\.$request.$id == request.requireID()).sort(\.$createdAt).all().map(\.userId)
    }

    func request(
        settings: RemovalSettings, targetId: String, targetName: String, requesterId: String, voteChannelId: String, now: Date = Date()
    ) async throws -> RemovalRequest {
        let request = RemovalRequest(
            guildId: settings.guildId, targetId: targetId, targetName: targetName, requesterId: requesterId,
            voteChannelId: voteChannelId, announceChannelId: settings.announceChannelId, now: now
        )
        try await db.transaction { db in
            let existing = try await RemovalRequest.query(on: db)
                .filter(\.$guildId == settings.guildId)
                .filter(\.$targetId == targetId)
                .filter(\.$status ~~ RemovalStatus.active)
                .count()
            guard existing == 0 else { throw UserError("Already has an active request.") }
            try await request.create(on: db)
            try await RemovalSupport(requestId: request.requireID(), userId: requesterId).create(on: db)
        }
        let message = try await bot.send(ChannelSnowflake(request.announceChannelId), RemovalView.request(request, supporters: [requesterId], pollURL: nil))
        request.announceMessageId = message.id.rawValue
        try await request.save(on: db)
        return request
    }

    func second(_ request: RemovalRequest, userId: String, now: Date = Date()) async throws {
        guard RemovalRules.canSecond(request.timeline, now: now) else { throw UserError("Not collecting support.") }
        let requestId = try request.requireID()
        let supporters = try await supporters(request)
        guard !supporters.contains(userId) else { throw UserError("Already supported.") }
        try await RemovalSupport(requestId: requestId, userId: userId).create(on: db)
        request.timeline = RemovalRules.afterSupport(request.timeline, supporters: supporters.count + 1, now: now)
        try await request.save(on: db)
        try await refresh(request)
    }

    func pollURL(_ request: RemovalRequest) async throws -> String? {
        guard let pollId = request.pollId, let poll = try await Poll.find(pollId, on: db) else { return nil }
        return PollService(bot: bot).url(poll)
    }

    func refresh(_ request: RemovalRequest) async throws {
        guard let messageId = request.announceMessageId else { return }
        let view = RemovalView.request(request, supporters: try await supporters(request), pollURL: try await pollURL(request))
        try await bot.edit(ChannelSnowflake(request.announceChannelId), MessageSnowflake(messageId), view)
    }
}

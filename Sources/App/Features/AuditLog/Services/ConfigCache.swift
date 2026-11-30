import Fluent
import Foundation

actor ConfigCache {
    static let shared = ConfigCache()

    private struct Entry {
        let channels: LogChannels?
        let fetchedAt: Date
    }

    private let ttl: TimeInterval = 60
    private var entries: [String: Entry] = [:]

    func channels(guildId: String, db: any Database) async throws -> LogChannels? {
        if let entry = entries[guildId], Date().timeIntervalSince(entry.fetchedAt) < ttl {
            return entry.channels
        }
        let config = try await AuditLogConfig.query(on: db).filter(\.$guildId == guildId).first()
        entries[guildId] = Entry(channels: config?.channels, fetchedAt: Date())
        return config?.channels
    }

    func set(guildId: String, _ channels: LogChannels?) {
        entries[guildId] = Entry(channels: channels, fetchedAt: Date())
    }
}

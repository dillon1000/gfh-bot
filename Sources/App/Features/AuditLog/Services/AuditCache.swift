import Foundation
@preconcurrency import Redis

struct AuditCache: Sendable {
    let redis: any RedisClient

    struct Message: Codable, Sendable, Equatable {
        var authorId: String?
        var content: String
    }

    struct Member: Codable, Sendable, Equatable {
        var nick: String?
        var roles: [String]
        var timeoutUntil: Date?
    }

    func message(_ id: String) async -> Message? {
        await get("audit:msg:\(id)")
    }

    func setMessage(_ id: String, _ value: Message) async {
        await set("audit:msg:\(id)", value, ttl: 3 * 86400)
    }

    func member(guild: String, user: String) async -> Member? {
        await get("audit:member:\(guild):\(user)")
    }

    func setMember(guild: String, user: String, _ value: Member) async {
        await set("audit:member:\(guild):\(user)", value, ttl: 30 * 86400)
    }

    func voiceChannel(guild: String, user: String) async -> String? {
        await get("audit:voice:\(guild):\(user)")
    }

    func setVoiceChannel(guild: String, user: String, _ channel: String?) async {
        let key = "audit:voice:\(guild):\(user)"
        guard let channel else {
            _ = try? await redis.delete(RedisKey(key)).get()
            return
        }
        await set(key, channel, ttl: 86400)
    }

    private func get<T: Decodable>(_ key: String) async -> T? {
        guard let data = try? await redis.get(RedisKey(key)).get().data else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func set<T: Encodable>(_ key: String, _ value: T, ttl: Int) async {
        guard let data = try? JSONEncoder().encode(value) else { return }
        _ = try? await redis.setex(RedisKey(key), to: String(decoding: data, as: UTF8.self), expirationInSeconds: ttl).get()
    }
}

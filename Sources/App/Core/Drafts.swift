import Foundation
@preconcurrency import Redis

struct Drafts: Sendable {
    let redis: any RedisClient
    let ttl: Int64 = 3600

    func get<T: Decodable>(_ key: String, as type: T.Type = T.self) async throws -> T? {
        guard let data = try await redis.get(RedisKey("draft:\(key)")).get().data else { return nil }
        return try JSONDecoder().decode(T.self, from: data)
    }

    func set<T: Encodable>(_ key: String, _ value: T) async throws {
        let data = try JSONEncoder().encode(value)
        _ = try await redis.setex(RedisKey("draft:\(key)"), to: String(decoding: data, as: UTF8.self), expirationInSeconds: Int(ttl)).get()
    }

    func delete(_ key: String) async throws {
        _ = try await redis.delete(RedisKey("draft:\(key)")).get()
    }
}

extension Bot {
    var drafts: Drafts { Drafts(redis: redis) }
}

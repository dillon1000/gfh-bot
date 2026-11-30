import Foundation
@preconcurrency import Redis

struct MarketLocks: Sendable {
    let redis: any RedisClient
    let attempts = 50
    let pause: Duration = .milliseconds(100)

    static func market(_ id: UUID) -> String { "m:\(id.uuidString)" }
    static func wallet(guild: String, user: String) -> String { "w:\(guild):\(user)" }

    func with<T>(_ keys: [String], _ body: () async throws -> T) async throws -> T {
        var held: [RedisKey] = []
        do {
            for key in Set(keys).sorted() {
                let redisKey = RedisKey("lock:market:\(key)")
                try await acquire(redisKey)
                held.append(redisKey)
            }
            let result = try await body()
            await release(held)
            return result
        } catch {
            await release(held)
            throw error
        }
    }

    private func acquire(_ key: RedisKey) async throws {
        for _ in 0..<attempts {
            let result = try await redis.set(key, to: "1", onCondition: .keyDoesNotExist, expiration: .seconds(15)).get()
            if result == .ok { return }
            try await Task.sleep(for: pause)
        }
        throw UserError("Busy. Retry.")
    }

    private func release(_ keys: [RedisKey]) async {
        for key in keys { _ = try? await redis.delete(key).get() }
    }
}

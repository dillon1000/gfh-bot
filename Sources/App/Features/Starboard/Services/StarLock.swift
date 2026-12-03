import Foundation
@preconcurrency import Redis

struct StarLock: Sendable {
    let bot: Bot

    func run(_ message: String, _ body: () async throws -> Void) async throws {
        let key = RedisKey("lock:star:\(message)")
        for _ in 0..<700 {
            let result = try? await bot.redis.set(key, to: "1", onCondition: .keyDoesNotExist, expiration: .seconds(60)).get()
            guard result == .ok else {
                try await Task.sleep(for: .milliseconds(100))
                continue
            }
            do {
                try await body()
                _ = try? await bot.redis.delete(key).get()
                return
            } catch {
                _ = try? await bot.redis.delete(key).get()
                throw error
            }
        }
        bot.logger.warning("Starboard lock timeout for \(message)")
    }
}

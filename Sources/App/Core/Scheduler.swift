import Foundation
@preconcurrency import Redis

struct Scheduler: Sendable {
    let bot: Bot
    let interval: Duration = .seconds(20)

    func start() {
        Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: interval)
                guard await acquire() else { continue }
                for feature in bot.features {
                    do {
                        try await feature.tick(bot)
                    } catch {
                        bot.logger.report(error: error)
                    }
                }
            }
        }
    }

    private func acquire() async -> Bool {
        let key = RedisKey("lock:tick")
        let result = try? await bot.redis.set(key, to: "1", onCondition: .keyDoesNotExist, expiration: .seconds(15)).get()
        return result == .ok
    }
}

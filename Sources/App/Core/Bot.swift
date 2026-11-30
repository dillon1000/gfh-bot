import DiscordBM
import Fluent
import Redis
import Vapor

final class Bot: Sendable {
    let app: Application
    let features: [any Feature]
    let gateway: BotGatewayManager
    var client: any DiscordClient { gateway.client }
    var db: any Database { app.db }
    var redis: any RedisClient { app.redis }
    var logger: Logger { app.logger }

    init(app: Application, features: [any Feature]) async {
        self.app = app
        self.features = features
        gateway = await BotGatewayManager(
            eventLoopGroup: app.eventLoopGroup,
            httpClient: app.http.client.shared,
            token: Environment.get("DISCORD_TOKEN") ?? "",
            presence: .init(activities: [], status: .online, afk: false),
            intents: Gateway.Intent.allCases
        )
    }

    func feature(forPrefix prefix: String) -> (any Feature)? {
        features.first { $0.prefix == prefix }
    }

    func feature(forCommand name: String) -> (any Feature)? {
        features.first { $0.commands.contains { $0.name == name } }
    }
}

extension Bot: LifecycleHandler {
    func didBootAsync(_ application: Application) async throws {
        await CommandRegistrar.register(self)
        let router = EventRouter(bot: self)
        Task { await gateway.connect() }
        Task {
            for await event in await gateway.events {
                for feature in features { feature.observe(event, self) }
                Task { await router.route(event) }
            }
        }
        Scheduler(bot: self).start()
    }

    func shutdownAsync(_ application: Application) async {
        await gateway.disconnect()
    }
}

extension Application {
    private struct BotKey: StorageKey { typealias Value = Bot }

    var bot: Bot {
        get { storage[BotKey.self]! }
        set { storage[BotKey.self] = newValue }
    }
}

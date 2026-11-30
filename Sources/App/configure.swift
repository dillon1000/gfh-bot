import DiscordBM
import Fluent
import FluentPostgresDriver
import Redis
import Vapor

public func configure(_ app: Application) async throws {
    var postgres = try SQLPostgresConfiguration(url: Environment.require("DATABASE_URL"))
    if Environment.get("DATABASE_TLS") != "require" { postgres.coreConfiguration.tls = .disable }
    app.databases.use(.postgres(configuration: postgres), as: .psql)
    app.redis.configuration = try RedisConfiguration(url: Environment.require("REDIS_URL"))

    let bot = await Bot(app: app, features: Features.all)
    app.bot = bot
    for feature in bot.features { app.migrations.add(feature.migrations) }
    try await app.autoMigrate()

    app.lifecycle.use(bot)
    app.get("health") { _ in "ok" }
}

extension Environment {
    static func require(_ key: String) throws -> String {
        guard let value = get(key), !value.isEmpty else { throw Abort(.internalServerError, reason: "Missing \(key)") }
        return value
    }
}

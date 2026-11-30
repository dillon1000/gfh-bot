import DiscordBM
import Vapor

enum CommandRegistrar {
    static func register(_ bot: Bot) async {
        do {
            let commands = bot.features.flatMap(\.commands)
            if let guild = Environment.get("DEV_GUILD_ID") {
                try await bot.client.bulkSetGuildApplicationCommands(guildId: GuildSnowflake(guild), payload: commands).guardSuccess()
            } else {
                let existing = try await bot.client.listApplicationCommands().decode()
                try await bot.client.bulkSetApplicationCommands(payload: commands + existing.compactMap(entryPoint)).guardSuccess()
            }
            bot.logger.info("Registered \(commands.count) commands")
        } catch {
            bot.logger.report(error: error)
        }
    }

    private static func entryPoint(_ command: ApplicationCommand) -> Payloads.ApplicationCommandCreate? {
        guard command.type == .primaryEntryPoint else { return nil }
        return .init(
            name: command.name,
            description: command.description,
            type: .primaryEntryPoint,
            integration_types: command.integration_types,
            contexts: command.contexts,
            handler: command.handler
        )
    }
}

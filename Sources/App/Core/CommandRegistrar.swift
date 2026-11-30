import DiscordBM
import Vapor

enum CommandRegistrar {
    static func register(_ bot: Bot) async {
        let commands = bot.features.flatMap(\.commands)
        let devGuild = Environment.get("DEV_GUILD_ID")
        do {
            let existing = try await bot.client.listApplicationCommands().decode()
            let global = devGuild == nil ? commands : []
            try await bot.client.bulkSetApplicationCommands(payload: global + existing.compactMap(entryPoint)).guardSuccess()
            for guild in try await bot.client.listOwnGuilds(limit: 200).decode() {
                let scoped = guild.id.rawValue == devGuild ? commands : []
                try await bot.client.bulkSetGuildApplicationCommands(guildId: guild.id, payload: scoped).guardSuccess()
            }
            bot.logger.notice("Registered \(commands.count) commands")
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

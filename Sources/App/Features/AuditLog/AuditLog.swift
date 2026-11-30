import DiscordBM
import Fluent
import Vapor

struct AuditLog: Feature {
    let prefix = "audit"

    var commands: [Payloads.ApplicationCommandCreate] { [AuditLogCommand.definition] }

    var migrations: [any Migration] { [CreateAuditEvent(), CreateAuditLogConfig()] }

    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try ctx.require(.manageGuild)
        switch data.path.first {
        case "setup": try await AuditSetupCommand.run(ctx, data)
        case "disable": try await AuditDisableCommand.run(ctx)
        default: return
        }
    }

    func event(_ event: Gateway.Event, _ bot: Bot) async throws {
        try await AuditPipeline(bot: bot).handle(event)
    }

    func tick(_ bot: Bot) async throws {
        guard let days = RetentionPolicy.days(Environment.get("AUDIT_RETENTION_DAYS")) else { return }
        try await AuditEvent.query(on: bot.db)
            .filter(\.$receivedAt < RetentionPolicy.cutoff(days: days))
            .delete()
    }
}

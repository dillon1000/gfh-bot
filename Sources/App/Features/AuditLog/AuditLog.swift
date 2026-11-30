import DiscordBM
import Fluent

struct AuditLog: Feature {
    let prefix = "audit"

    var commands: [Payloads.ApplicationCommandCreate] { [AuditLogCommand.definition] }

    var migrations: [any Migration] { [CreateAuditEvent(), CreateAuditLogConfig(), CreateAuditColumn()] }

    func command(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        try ctx.require(.manageGuild)
        switch data.path.first {
        case "setup": try await AuditSetupCommand.run(ctx, data)
        case "disable": try await AuditDisableCommand.run(ctx)
        default: return
        }
    }

    func observe(_ event: Gateway.Event, _ bot: Bot) {
        AuditIngest.shared.push(event, bot: bot)
    }
}

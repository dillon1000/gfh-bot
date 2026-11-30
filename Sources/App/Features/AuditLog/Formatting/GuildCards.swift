import DiscordBM

enum GuildCards {
    static func card(_ event: Gateway.Event) -> AuditCard? {
        switch event.data {
        case let .guildRoleCreate(payload):
            AuditCard("Role created", [role(payload.role)], tone: .added)
        case let .guildRoleUpdate(payload):
            AuditCard("Role updated", [role(payload.role)])
        case let .guildRoleDelete(payload):
            AuditCard("Role deleted", ["`\(payload.role_id.rawValue)`"], tone: .removed)
        case let .channelCreate(channel):
            AuditCard("Channel created", [self.channel(channel)], tone: .added)
        case let .channelUpdate(channel):
            AuditCard("Channel updated", [self.channel(channel)])
        case let .channelDelete(channel):
            AuditCard("Channel deleted", ["#\(channel.name ?? channel.id.rawValue)"], tone: .removed)
        case let .channelPinsUpdate(payload):
            AuditCard("Pins updated", [AuditText.channel(payload.channel_id.rawValue)], tone: .info)
        case let .threadCreate(thread):
            AuditCard("Thread created", [self.channel(thread)], tone: .added)
        case let .threadUpdate(thread):
            AuditCard("Thread updated", [self.channel(thread)])
        case let .threadDelete(thread):
            AuditCard("Thread deleted", ["`\(thread.id.rawValue)`"], tone: .removed)
        case let .guildEmojisUpdate(payload):
            AuditCard("Emojis updated", ["\(payload.emojis.count) total"])
        case let .guildStickersUpdate(payload):
            AuditCard("Stickers updated", ["\(payload.stickers.count) total"])
        case let .inviteCreate(invite):
            AuditCard("Invite created", [
                "`\(invite.code)` · \(AuditText.channel(invite.channel_id.rawValue))",
                invite.inviter.map { "By \(AuditText.user($0.id.rawValue))" },
                "Uses \(invite.max_uses == 0 ? "∞" : String(invite.max_uses)) · \(invite.max_age == 0 ? "Never expires" : "Expires in \(invite.max_age / 3600)h")",
            ], tone: .added)
        case let .inviteDelete(invite):
            AuditCard("Invite deleted", ["`\(invite.code)` · \(AuditText.channel(invite.channel_id.rawValue))"], tone: .removed)
        case let .webhooksUpdate(payload):
            AuditCard("Webhooks updated", [AuditText.channel(payload.channel_id.rawValue)])
        case let .integrationCreate(integration):
            AuditCard("Integration added", [integration.name], tone: .added)
        case let .integrationUpdate(integration):
            AuditCard("Integration updated", [integration.name])
        case let .integrationDelete(payload):
            AuditCard("Integration removed", ["`\(payload.id.rawValue)`"], tone: .removed)
        case .guildIntegrationsUpdate:
            AuditCard("Integrations updated")
        case let .guildUpdate(guild):
            AuditCard("Server updated", [guild.name])
        default:
            ScheduleCards.card(event)
        }
    }

    private static func role(_ role: Role) -> String {
        "\(AuditText.role(role.id.rawValue)) · \(role.name)"
    }

    private static func channel(_ channel: DiscordChannel) -> String {
        "\(AuditText.channel(channel.id.rawValue)) · \(channel.name ?? "")"
    }
}

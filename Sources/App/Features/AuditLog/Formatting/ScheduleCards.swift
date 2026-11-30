import DiscordBM

enum ScheduleCards {
    static func card(_ event: Gateway.Event) -> AuditCard? {
        switch event.data {
        case let .guildScheduledEventCreate(item):
            AuditCard("Event created", [item.name], tone: .added)
        case let .guildScheduledEventUpdate(item):
            AuditCard("Event updated", [item.name])
        case let .guildScheduledEventDelete(item):
            AuditCard("Event deleted", [item.name], tone: .removed)
        case let .stageInstanceCreate(stage):
            AuditCard("Stage started", [AuditText.channel(stage.channel_id.rawValue), stage.topic], tone: .added)
        case let .stageInstanceUpdate(stage):
            AuditCard("Stage updated", [AuditText.channel(stage.channel_id.rawValue), stage.topic])
        case let .stageInstanceDelete(stage):
            AuditCard("Stage ended", [AuditText.channel(stage.channel_id.rawValue)], tone: .removed)
        case let .autoModerationRuleCreate(rule):
            AuditCard("AutoMod rule created", [rule.name], tone: .added)
        case let .autoModerationRuleUpdate(rule):
            AuditCard("AutoMod rule updated", [rule.name])
        case let .autoModerationRuleDelete(rule):
            AuditCard("AutoMod rule deleted", [rule.name], tone: .removed)
        case let .autoModerationActionExecution(action):
            AuditCard("AutoMod", [
                "\(AuditText.user(action.user_id.rawValue)) in \(AuditText.channel(action.channel_id?.rawValue))",
                action.matched_keyword.map { "Match: `\($0)`" },
                action.content.flatMap { $0.isEmpty ? nil : AuditText.quote($0) },
            ], tone: .removed)
        case let .guildSoundboardSoundCreate(sound):
            AuditCard("Sound added", [sound.name], tone: .added)
        case let .guildSoundboardSoundUpdate(sound):
            AuditCard("Sound updated", [sound.name])
        case let .guildSoundboardSoundDelete(payload):
            AuditCard("Sound removed", ["`\(payload.sound_id.rawValue)`"], tone: .removed)
        default:
            nil
        }
    }
}

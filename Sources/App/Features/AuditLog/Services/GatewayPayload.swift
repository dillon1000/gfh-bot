import DiscordBM

extension Gateway.Event {
    var auditName: String {
        type ?? "OP_\(opcode.rawValue)"
    }

    var auditPayload: (any Encodable)? {
        switch data {
        case .none: nil
        case let .heartbeat(value): ["last_sequence_number": value]
        case let .identify(value): value
        case let .hello(value): value
        case let .ready(value): value
        case let .resume(value): value
        case let .invalidSession(value): ["can_resume": value]
        case let .rateLimited(value): value
        case let .channelCreate(value), let .channelUpdate(value), let .channelDelete(value),
             let .threadCreate(value), let .threadUpdate(value): value
        case let .channelPinsUpdate(value): value
        case let .channelInfo(value): value
        case let .threadDelete(value): value
        case let .threadSyncList(value): value
        case let .threadMemberUpdate(value): value
        case let .threadMembersUpdate(value): value
        case let .entitlementCreate(value), let .entitlementUpdate(value), let .entitlementDelete(value): value
        case let .guildCreate(value): value
        case let .guildUpdate(value): value
        case let .guildDelete(value): value
        case let .guildBanAdd(value), let .guildBanRemove(value): value
        case let .guildEmojisUpdate(value): value
        case let .guildStickersUpdate(value): value
        case let .guildIntegrationsUpdate(value): value
        case let .guildMemberAdd(value), let .guildMemberUpdate(value): value
        case let .guildMemberRemove(value): value
        case let .guildMembersChunk(value): value
        case let .requestGuildMembers(value): value
        case let .requestSoundboardSounds(value): value
        case let .requestChannelInfo(value): value
        case let .guildRoleCreate(value), let .guildRoleUpdate(value): value
        case let .guildRoleDelete(value): value
        case let .guildScheduledEventCreate(value), let .guildScheduledEventUpdate(value), let .guildScheduledEventDelete(value): value
        case let .guildScheduledEventUserAdd(value), let .guildScheduledEventUserRemove(value): value
        case let .guildSoundboardSoundCreate(value), let .guildSoundboardSoundUpdate(value): value
        case let .guildSoundboardSoundDelete(value): value
        case let .guildSoundboardSoundsUpdate(value), let .soundboardSounds(value): value
        case let .guildAuditLogEntryCreate(value): value
        case let .integrationCreate(value), let .integrationUpdate(value): value
        case let .integrationDelete(value): value
        case let .interactionCreate(value): value
        case let .subscriptionCreate(value), let .subscriptionUpdate(value), let .subscriptionDelete(value): value
        case let .inviteCreate(value): value
        case let .inviteDelete(value): value
        case let .messageCreate(value): value
        case let .messageUpdate(value): value
        case let .messageDelete(value): value
        case let .messageDeleteBulk(value): value
        case let .messageReactionAdd(value): value
        case let .messageReactionRemove(value): value
        case let .messageReactionRemoveAll(value): value
        case let .messageReactionRemoveEmoji(value): value
        case let .presenceUpdate(value): value
        case let .requestPresenceUpdate(value): value
        case let .stageInstanceCreate(value), let .stageInstanceDelete(value), let .stageInstanceUpdate(value): value
        case let .typingStart(value): value
        case let .userUpdate(value): value
        case let .voiceStateUpdate(value): value
        case let .voiceChannelEffectSend(value): value
        case let .voiceChannelStatusUpdate(value): value
        case let .voiceChannelStartTimeUpdate(value): value
        case let .requestVoiceStateUpdate(value): value
        case let .voiceServerUpdate(value): value
        case let .webhooksUpdate(value): value
        case let .applicationCommandPermissionsUpdate(value): value
        case let .autoModerationRuleCreate(value), let .autoModerationRuleUpdate(value), let .autoModerationRuleDelete(value): value
        case let .autoModerationActionExecution(value): value
        case let .messagePollVoteAdd(value), let .messagePollVoteRemove(value): value
        @unknown default: nil
        }
    }
}

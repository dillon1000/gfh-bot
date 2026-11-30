import DiscordBM

enum AuditBucket: String, Sendable, Equatable {
    case main
    case noisy

    static let noisyEvents: Set<String> = [
        "TYPING_START", "PRESENCE_UPDATE",
        "VOICE_STATE_UPDATE", "VOICE_SERVER_UPDATE", "VOICE_CHANNEL_EFFECT_SEND",
        "VOICE_CHANNEL_STATUS_UPDATE", "VOICE_CHANNEL_START_TIME_UPDATE",
        "MESSAGE_REACTION_ADD", "MESSAGE_REACTION_REMOVE", "MESSAGE_REACTION_REMOVE_ALL", "MESSAGE_REACTION_REMOVE_EMOJI",
        "MESSAGE_POLL_VOTE_ADD", "MESSAGE_POLL_VOTE_REMOVE",
        "GUILD_SCHEDULED_EVENT_USER_ADD", "GUILD_SCHEDULED_EVENT_USER_REMOVE",
        "THREAD_MEMBER_UPDATE", "THREAD_MEMBERS_UPDATE", "THREAD_LIST_SYNC",
        "GUILD_MEMBERS_CHUNK", "CHANNEL_INFO", "GUILD_CREATE", "READY", "RESUMED",
    ]

    init(name: String) {
        self = name.hasPrefix("OP_") || Self.noisyEvents.contains(name) ? .noisy : .main
    }

    var accent: DiscordColor {
        switch self {
        case .main: DiscordColor(value: 0x5865F2)!
        case .noisy: DiscordColor(value: 0xF0B232)!
        }
    }
}

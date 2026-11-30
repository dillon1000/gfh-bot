import DiscordBM

extension AuditFormatter {
    func noisyLine(_ event: Gateway.Event) async -> DigestLine? {
        switch event.data {
        case let .typingStart(typing):
            let user = typing.user_id.rawValue, channel = typing.channel_id.rawValue
            return DigestLine(key: "typing:\(user):\(channel)", text: "\(AuditText.user(user)) typing in \(AuditText.channel(channel))")
        case let .presenceUpdate(presence):
            let user = presence.user.id.rawValue
            return DigestLine(key: "presence:\(user)", text: "\(AuditText.user(user)) \(presence.status.rawValue)", replace: true)
        case let .voiceStateUpdate(state):
            return await voice(state)
        case let .voiceChannelEffectSend(effect):
            let user = effect.user_id.rawValue
            return DigestLine(key: "effect:\(user)", text: "\(AuditText.user(user)) effect in \(AuditText.channel(effect.channel_id.rawValue))")
        case let .voiceChannelStatusUpdate(status):
            let channel = status.id.rawValue
            return DigestLine(key: "vcstatus:\(channel)", text: "\(AuditText.channel(channel)) status: \(status.status ?? "cleared")", replace: true)
        case let .messageReactionAdd(reaction):
            return react(reaction.user_id.rawValue, reaction.emoji, reaction.channel_id.rawValue, reaction.message_id.rawValue, "reacted")
        case let .messageReactionRemove(reaction):
            return react(reaction.user_id.rawValue, reaction.emoji, reaction.channel_id.rawValue, reaction.message_id.rawValue, "unreacted")
        case let .messageReactionRemoveAll(payload):
            return DigestLine(key: "reactclear:\(payload.message_id.rawValue)", text: "Reactions cleared in \(AuditText.channel(payload.channel_id.rawValue))")
        case let .messageReactionRemoveEmoji(payload):
            return DigestLine(key: "reactclear:\(payload.message_id.rawValue):\(payload.emoji.mention)", text: "\(payload.emoji.mention) cleared in \(AuditText.channel(payload.channel_id.rawValue))")
        case let .messagePollVoteAdd(vote):
            return DigestLine(key: "vote:\(vote.user_id.rawValue):\(vote.message_id.rawValue)", text: "\(AuditText.user(vote.user_id.rawValue)) voted in \(AuditText.channel(vote.channel_id.rawValue))")
        case let .messagePollVoteRemove(vote):
            return DigestLine(key: "unvote:\(vote.user_id.rawValue):\(vote.message_id.rawValue)", text: "\(AuditText.user(vote.user_id.rawValue)) unvoted in \(AuditText.channel(vote.channel_id.rawValue))")
        case let .guildScheduledEventUserAdd(payload):
            return DigestLine(key: "eventuser:\(payload.user_id.rawValue)", text: "\(AuditText.user(payload.user_id.rawValue)) interested in event")
        case let .guildScheduledEventUserRemove(payload):
            return DigestLine(key: "eventuser-:\(payload.user_id.rawValue)", text: "\(AuditText.user(payload.user_id.rawValue)) uninterested in event")
        case let .threadMembersUpdate(payload):
            return DigestLine(key: "threadmembers:\(payload.id.rawValue)", text: "\(AuditText.channel(payload.id.rawValue)) members: \(payload.member_count)", replace: true)
        default:
            return nil
        }
    }

    private func react(_ user: String, _ emoji: Emoji, _ channel: String, _ message: String, _ verb: String) -> DigestLine {
        DigestLine(key: "\(verb):\(user):\(message):\(emoji.mention)", text: "\(AuditText.user(user)) \(verb) \(emoji.mention) in \(AuditText.channel(channel))")
    }

    private func voice(_ state: VoiceState) async -> DigestLine? {
        let user = state.user_id.rawValue
        let new = state.channel_id?.rawValue
        let old = await cache.voiceChannel(guild: guildId, user: user)
        await cache.setVoiceChannel(guild: guildId, user: user, new)
        let text = VoiceChange.describe(old: old, new: new, muted: state.self_mute || state.mute, deafened: state.self_deaf || state.deaf)
        return DigestLine(key: "voice:\(user):\(text)", text: "\(AuditText.user(user)) \(text)")
    }
}

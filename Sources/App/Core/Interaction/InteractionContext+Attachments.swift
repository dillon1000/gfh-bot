import DiscordBM

extension InteractionContext {
    func reply(_ message: UIMessage, files: [RawFile], ephemeral: Bool = true) async throws {
        let flags: IntBitField<DiscordChannel.Message.Flag> = ephemeral ? [.isComponentsV2, .ephemeral] : [.isComponentsV2]
        let attachments = Bot.attachments(files)
        switch state.withLockedValue({ $0 }) {
        case .fresh:
            try await client.createInteractionResponse(
                id: interaction.id,
                token: interaction.token,
                payload: .channelMessageWithSource(.init(allowedMentions: .none, flags: flags, components: message, attachments: attachments, files: files))
            ).guardSuccess()
        case .deferred:
            try await client.updateOriginalInteractionResponse(
                token: interaction.token,
                payload: .init(flags: [.isComponentsV2], allowed_mentions: .none, components: message, files: files, attachments: attachments)
            ).guardSuccess()
        case .replied:
            try await client.createFollowupMessage(
                token: interaction.token,
                payload: .init(allowed_mentions: .none, components: message, files: files, attachments: attachments, flags: flags)
            ).guardSuccess()
            return
        }
        state.withLockedValue { $0 = .replied }
    }
}

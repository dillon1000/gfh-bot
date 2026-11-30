import DiscordBM

extension InteractionContext {
    func replyFile(_ message: UIMessage, file: RawFile) async throws {
        try await client.createInteractionResponse(
            id: interaction.id,
            token: interaction.token,
            payload: .channelMessageWithSource(.init(
                flags: [.isComponentsV2, .ephemeral],
                components: message,
                attachments: [.init(index: 0, filename: file.filename)],
                files: [file]
            ))
        ).guardSuccess()
    }

    var isManager: Bool { has(.manageGuild) }
}

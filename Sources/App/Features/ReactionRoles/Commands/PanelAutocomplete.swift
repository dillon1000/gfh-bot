import DiscordBM

enum PanelAutocomplete {
    static func run(_ ctx: InteractionContext, _ data: Interaction.ApplicationCommand) async throws {
        guard ctx.has(.manageRoles), let guild = ctx.interaction.guild_id else { return try await ctx.autocomplete([]) }
        let query = data.focused.flatMap { option -> String? in
            if case let .string(s) = option.value { return s }
            return nil
        }?.lowercased() ?? ""
        let panels = try await PanelStore.all(guild: guild.rawValue, on: ctx.db)
        try await ctx.autocomplete(
            panels
                .filter { query.isEmpty || $0.title.lowercased().contains(query) }
                .compactMap { panel in
                    panel.id.map { .init(name: String(panel.title.prefix(100)), value: .string($0.uuidString)) }
                }
        )
    }
}

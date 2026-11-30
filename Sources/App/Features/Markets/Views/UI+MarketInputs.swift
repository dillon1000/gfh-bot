import DiscordBM

extension UI {
    static func selectInput(_ label: String, _ id: String, _ options: [Interaction.ActionRow.StringSelectMenu.Option]) -> Interaction.ActionRow {
        .init(components: [.label(.init(label: label, component: .stringSelect(.init(custom_id: id, options: options, min_values: 1, max_values: 1))))])
    }
}

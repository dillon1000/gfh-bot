import DiscordBM

enum ReactionRoleCommands {
    static let panels = Payloads.ApplicationCommandCreate(
        name: "reaction-roles",
        description: "Self-assign role panels",
        options: [
            .init(type: .subCommand, name: "create", description: "Post a panel", options: [
                .init(type: .string, name: "title", description: "Title", required: true, max_length: 100),
                .init(type: .channel, name: "channel", description: "Channel", channel_types: [.guildText, .guildAnnouncement]),
                .init(type: .string, name: "description", description: "Description", max_length: 1000),
                .init(type: .boolean, name: "exclusive", description: "One role at a time"),
            ] + (1...5).map { .init(type: .role, name: "role\($0)", description: "Role") }),
            .init(type: .subCommand, name: "list", description: "List panels"),
            .init(type: .subCommand, name: "delete", description: "Delete a panel", options: [
                .init(type: .string, name: "panel", description: "Panel", required: true, autocomplete: true),
            ]),
        ],
        default_member_permissions: [.manageRoles],
        contexts: [.guild]
    )

    static let builder = Payloads.ApplicationCommandCreate(
        name: "reaction-role-builder",
        description: "Build or edit a role panel",
        options: [
            .init(type: .string, name: "panel", description: "Edit existing", autocomplete: true),
        ],
        default_member_permissions: [.manageRoles],
        contexts: [.guild]
    )
}

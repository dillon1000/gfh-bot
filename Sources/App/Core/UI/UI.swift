import DiscordBM

typealias UIMessage = [Interaction.ActionRow]
typealias UIComponent = Interaction.ActionRow.Component

enum UI {
    static let accent = DiscordColor(value: 0x5865F2)!
    static let success = DiscordColor(value: 0x57F287)!
    static let danger = DiscordColor(value: 0xED4245)!
    static let warning = DiscordColor(value: 0xFEE75C)!

    static func container(_ children: [UIComponent], accent: DiscordColor? = nil) -> Interaction.ActionRow {
        .init(components: [.container(.init(components: children, accent_color: accent))])
    }

    static func text(_ content: String) -> UIComponent {
        .textDisplay(.init(content: content))
    }

    static func separator(large: Bool = false) -> UIComponent {
        .separator(.init(divider: true, spacing: large ? .large : .small))
    }

    static func row(_ components: [UIComponent]) -> UIComponent {
        .actionRow(.init(components: components))
    }

    static func section(_ content: String, accessory: UIComponent) -> UIComponent {
        .section(.init(components: [.textDisplay(.init(content: content))], accessory: accessory))
    }

    static func button(
        _ label: String?,
        _ id: CustomID,
        style: Interaction.ActionRow.Button.NonLinkStyle = .secondary,
        emoji: Emoji? = nil,
        disabled: Bool = false
    ) -> UIComponent {
        switch (label, emoji) {
        case let (label?, emoji?): .button(.init(style: style, label: label, emoji: emoji, custom_id: id.raw, disabled: disabled))
        case let (nil, emoji?): .button(.init(style: style, emoji: emoji, custom_id: id.raw, disabled: disabled))
        default: .button(.init(style: style, label: label ?? "-", custom_id: id.raw, disabled: disabled))
        }
    }

    static func link(_ label: String, _ url: String) -> UIComponent {
        .button(.init(label: label, url: url))
    }

    static func select(
        _ id: CustomID,
        _ options: [Interaction.ActionRow.StringSelectMenu.Option],
        placeholder: String? = nil,
        min: Int = 1,
        max: Int = 1,
        disabled: Bool = false
    ) -> UIComponent {
        .stringSelect(.init(custom_id: id.raw, options: options, placeholder: placeholder, min_values: min, max_values: max, disabled: disabled))
    }

    static func option(_ label: String, _ value: String, description: String? = nil, emoji: Emoji? = nil, selected: Bool = false) -> Interaction.ActionRow.StringSelectMenu.Option {
        .init(label: label, value: value, description: description, emoji: emoji, default: selected)
    }

    static func roleSelect(_ id: CustomID, placeholder: String? = nil, min: Int = 0, max: Int = 25, selected: [RoleSnowflake] = []) -> UIComponent {
        .roleSelect(.init(custom_id: id.raw, placeholder: placeholder, default_values: selected.map { .init(id: $0) }, min_values: min, max_values: max))
    }

    static func channelSelect(_ id: CustomID, types: [DiscordChannel.Kind], placeholder: String? = nil, min: Int = 0, max: Int = 1, selected: [ChannelSnowflake] = []) -> UIComponent {
        .channelSelect(.init(custom_id: id.raw, channel_types: types, placeholder: placeholder, default_values: selected.map { .init(id: $0) }, min_values: min, max_values: max))
    }

    static func input(_ label: String, _ id: String, long: Bool = false, value: String? = nil, placeholder: String? = nil, required: Bool = true, maxLength: Int? = nil) -> Interaction.ActionRow {
        .init(components: [.label(.init(label: label, component: .textInput(.init(custom_id: id, style: long ? .paragraph : .short, max_length: maxLength, required: required, value: value, placeholder: placeholder))))])
    }
}

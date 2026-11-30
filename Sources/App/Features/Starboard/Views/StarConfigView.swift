import DiscordBM

enum StarConfigView {
    static func render(_ config: StarConfig, starred: Int? = nil, editable: Bool = false) -> UIMessage {
        let emojis = config.emojis.isEmpty ? "Any" : config.emojis.joined(separator: " ")
        var lines = [
            "### Starboard",
            "Status: \(config.enabled ? "On" : "Off")",
            "Channel: <#\(config.channelId)>",
            "Threshold: \(config.threshold)",
            "Emojis: \(emojis)",
            "Ignored: \(config.ignored.isEmpty ? "None" : config.ignored.map { "<#\($0)>" }.joined(separator: " "))",
        ]
        if let starred { lines.append("Starred: \(starred)") }
        var children: [UIComponent] = [UI.text(lines.joined(separator: "\n"))]
        if editable {
            children.append(UI.separator())
            children.append(UI.row([
                UI.channelSelect(
                    CustomID("star", "ignore"),
                    types: [.guildText, .guildAnnouncement, .guildForum, .guildVoice],
                    placeholder: "Ignore",
                    max: 25,
                    selected: config.ignored.map { ChannelSnowflake($0) }
                ),
            ]))
        }
        return [UI.container(children, accent: config.enabled ? StarCard.gold : UI.danger)]
    }
}

enum NoticeView {
    static func done(_ text: String, url: String) -> UIMessage {
        [UI.container([UI.section(text, accessory: UI.link("Open", url))], accent: UI.success)]
    }

    static func text(_ text: String) -> UIMessage {
        [UI.container([UI.text(text)])]
    }
}

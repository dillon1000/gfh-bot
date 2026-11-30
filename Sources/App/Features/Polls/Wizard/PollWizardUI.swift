import DiscordBM

enum PollWizardUI {
    static func id(_ action: String, _ args: String...) -> CustomID { CustomID("poll", "w", [action] + args) }

    static func toggle(_ title: String, _ hint: String, _ action: String, _ on: Bool) -> UIComponent {
        UI.section("**\(title)**\n-# \(hint)", accessory: UI.button(on ? "On" : "Off", id(action), style: on ? .success : .secondary))
    }

    static func edit(_ content: String, _ action: String) -> UIComponent {
        UI.section(content, accessory: UI.button("Edit", id(action), style: .primary))
    }

    static func label(_ text: String) -> UIComponent { UI.text("-# \(text)") }
}

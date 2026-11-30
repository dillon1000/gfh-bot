import DiscordBM

enum PollTypePage {
    static func body(_ draft: PollDraft) -> [UIComponent] {
        PollMode.allCases.map { mode in
            let current = draft.typed && draft.config.mode == mode
            return UI.section(
                "**\(title(mode))**\n-# \(hint(mode))",
                accessory: UI.button("Pick", PollWizardUI.id("type", mode.rawValue), style: current ? .success : .primary)
            )
        }
    }

    private static func title(_ mode: PollMode) -> String {
        switch mode {
        case .single: "Single choice"
        case .multi: "Multiple choice"
        case .freeform: "Freeform"
        }
    }

    private static func hint(_ mode: PollMode) -> String {
        switch mode {
        case .single: "Voters pick one."
        case .multi: "Voters pick any."
        case .freeform: "Voters write an answer."
        }
    }
}

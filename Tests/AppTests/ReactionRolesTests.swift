@testable import App
import Testing

@Suite struct RoleChangeTests {
    let panel = ["r", "g", "b"]

    @Test func addsAndRemovesToMatchSelection() {
        let change = RoleChange.compute(panel: panel, current: ["r", "x"], selected: ["g", "b"], exclusive: false)
        #expect(change.add == ["g", "b"])
        #expect(change.remove == ["r"])
        #expect(change.after == ["g", "b"])
    }

    @Test func ignoresRolesOutsidePanel() {
        let change = RoleChange.compute(panel: panel, current: ["x"], selected: ["x", "y", "r"], exclusive: false)
        #expect(change.add == ["r"])
        #expect(change.remove.isEmpty)
    }

    @Test func clearRemovesOnlyPanelRoles() {
        let change = RoleChange.compute(panel: panel, current: ["r", "b", "x"], selected: [], exclusive: false)
        #expect(change.add.isEmpty)
        #expect(change.remove == ["r", "b"])
    }

    @Test func exclusiveSwaps() {
        let change = RoleChange.compute(panel: panel, current: ["r"], selected: ["b", "g"], exclusive: true)
        #expect(change.add == ["b"])
        #expect(change.remove == ["r"])
    }

    @Test func summary() {
        let change = RoleChange.compute(panel: panel, current: ["b"], selected: ["r"], exclusive: false)
        #expect(change.summary(labels: ["r": "Red", "b": "Blue"]) == "+Red \u{2212}Blue")
        let none = RoleChange.compute(panel: panel, current: ["r"], selected: ["r"], exclusive: false)
        #expect(none.summary(labels: [:]) == "No change.")
    }
}

@Suite struct RoleAccessTests {
    let roles = [
        RoleFacts(id: "g", position: 0, managed: false),
        RoleFacts(id: "low", position: 1, managed: false),
        RoleFacts(id: "bot", position: 5, managed: true),
        RoleFacts(id: "same", position: 5, managed: false),
        RoleFacts(id: "high", position: 9, managed: false),
        RoleFacts(id: "boost", position: 2, managed: true),
    ]

    @Test func blocksAboveOrEqualManagedEveryoneAndUnknown() {
        let blocked = RoleAccess.blocked(["low", "same", "high", "boost", "g", "gone"], roles: roles, botRoles: ["bot"], guildId: "g")
        #expect(blocked == ["same", "high", "boost", "g", "gone"])
    }

    @Test func noBotRolesBlocksEverything() {
        #expect(RoleAccess.blocked(["low"], roles: roles, botRoles: [], guildId: "g") == ["low"])
    }
}

@Suite struct PanelDraftTests {
    @Test func setRolesKeepsStylesAndDedupes() {
        var draft = PanelDraft()
        draft.setRoles(["a", "b"], names: ["a": "A", "b": "B"])
        draft.style("a", label: "Alpha", emoji: "🔥")
        draft.setRoles(["b", "a", "a", "c"], names: ["c": "C"])
        #expect(draft.roles.map(\.id) == ["b", "a", "c"])
        #expect(draft.roles[1].label == "Alpha")
        #expect(draft.roles[1].emoji == "🔥")
        #expect(draft.roles[2].name == "C")
    }

    @Test func capsRoles() {
        var draft = PanelDraft()
        draft.setRoles((0..<40).map(String.init), names: [:])
        #expect(draft.roles.count == PanelDraft.maxRoles)
    }

    @Test func missing() {
        var draft = PanelDraft()
        #expect(draft.missing == "Set a title.")
        draft.title = "Colors"
        #expect(draft.missing == "Pick roles.")
        draft.setRoles(["a"], names: [:])
        #expect(draft.missing == "Pick a channel.")
        draft.channelId = "1"
        #expect(draft.missing == nil)
    }

    @Test func contentUsesLabelThenName() {
        var draft = PanelDraft()
        draft.setRoles(["a", "b"], names: ["a": "A", "b": "B"])
        draft.style("b", label: "Bee", emoji: nil)
        #expect(PanelContent(draft: draft).items.map(\.label) == ["A", "Bee"])
        #expect(PanelContent(draft: draft).title == "Untitled")
    }
}

@Suite struct EmojiCheckTests {
    @Test func valid() {
        #expect(EmojiCheck.isValid("🔥"))
        #expect(EmojiCheck.isValid("❤️"))
        #expect(EmojiCheck.isValid("👍🏽"))
        #expect(EmojiCheck.isValid("<:pog:123>"))
        #expect(EmojiCheck.isValid("<a:spin:456>"))
    }

    @Test func invalid() {
        #expect(!EmojiCheck.isValid("a"))
        #expect(!EmojiCheck.isValid("1"))
        #expect(!EmojiCheck.isValid("#"))
        #expect(!EmojiCheck.isValid("🔥🔥"))
        #expect(!EmojiCheck.isValid("<:pog:abc>"))
        #expect(!EmojiCheck.isValid("<x:pog:1>"))
    }
}

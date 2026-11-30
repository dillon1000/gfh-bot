import Fluent
import Foundation

final class RolePanelOption: Model, @unchecked Sendable {
    static let schema = "role_panel_options"

    @ID(key: .id) var id: UUID?
    @Parent(key: "panel_id") var panel: RolePanel
    @Field(key: "role_id") var roleId: String
    @Field(key: "label") var label: String
    @OptionalField(key: "emoji") var emoji: String?
    @Field(key: "position") var position: Int

    init() {}

    init(panelId: UUID, roleId: String, label: String, emoji: String?, position: Int) {
        self.$panel.id = panelId
        self.roleId = roleId
        self.label = label
        self.emoji = emoji
        self.position = position
    }
}

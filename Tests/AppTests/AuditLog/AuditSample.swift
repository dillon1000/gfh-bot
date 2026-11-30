@testable import App
import Foundation

enum AuditSample {
    static let reaction = #"{"burst":false,"channel_id":"1220111111601524746","emoji":{"id":null,"name":"❤️"},"guild_id":"1195421459502334032","member":{"avatar":null,"banner":null,"communication_disabled_until":null,"deaf":false,"flags":0,"joined_at":"2024-07-19T17:26:29.643000+00:00","mute":false,"nick":null,"pending":false,"premium_since":null,"roles":["1195423309899251713"],"user":{"avatar":"ae5e3d5f89361159fdc693c52f9561b6","bot":false,"discriminator":"0","global_name":"Jack","id":"1216788577363558481","public_flags":0,"username":"jacksotheracct"}},"message_author_id":"438525838091354112","message_id":"1576756328062255299","type":0,"user_id":"1216788577363558481"}"#

    static func object(_ json: String) -> [String: JSONValue] {
        guard case let .object(dict) = try? JSONDecoder().decode(JSONValue.self, from: Data(json.utf8)) else { return [:] }
        return dict
    }
}

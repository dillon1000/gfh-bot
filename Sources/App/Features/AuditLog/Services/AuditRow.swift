import Foundation

struct AuditRow: Sendable {
    let id = UUID()
    let name: String
    let meta: EventMeta
    let payload: [String: JSONValue]
    let receivedAt: Date
}

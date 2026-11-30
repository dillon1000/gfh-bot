import Fluent
import Foundation

final class RemovalSupport: Model, @unchecked Sendable {
    static let schema = "removal_supports"

    @ID(key: .id) var id: UUID?
    @Parent(key: "request_id") var request: RemovalRequest
    @Field(key: "user_id") var userId: String
    @Timestamp(key: "created_at", on: .create) var createdAt: Date?

    init() {}

    init(requestId: UUID, userId: String) {
        $request.id = requestId
        self.userId = userId
    }
}

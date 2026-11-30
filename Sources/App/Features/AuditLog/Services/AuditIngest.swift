import DiscordBM
import Foundation
import NIOConcurrencyHelpers

final class AuditIngest: Sendable {
    static let shared = AuditIngest()

    private let stream: AsyncStream<(Gateway.Event, Date)>
    private let continuation: AsyncStream<(Gateway.Event, Date)>.Continuation
    private let started = NIOLockedValueBox(false)

    private init() {
        (stream, continuation) = AsyncStream.makeStream()
    }

    func push(_ event: Gateway.Event, bot: Bot) {
        continuation.yield((event, Date()))
        let first = started.withLockedValue { started in
            defer { started = true }
            return !started
        }
        guard first else { return }
        Task { [stream] in
            let pipeline = AuditPipeline(bot: bot)
            for await (event, receivedAt) in stream {
                await pipeline.handle(event, receivedAt: receivedAt)
            }
        }
    }
}

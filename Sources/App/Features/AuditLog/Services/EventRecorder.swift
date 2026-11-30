import Fluent
import Foundation
import Logging

actor EventRecorder {
    static let shared = EventRecorder()

    private let interval: Duration = .seconds(2)
    private let chunkSize = 500
    private let capacity = 20_000
    private var buffer: [AuditEvent] = []
    private var database: (any Database)?
    private var logger: Logger?
    private var loop: Task<Void, Never>?

    func record(_ event: AuditEvent, db: any Database, logger: Logger) {
        database = db
        self.logger = logger
        if buffer.count >= capacity { buffer.removeFirst(buffer.count - capacity + 1) }
        buffer.append(event)
        if loop == nil {
            loop = Task { [interval] in
                while !Task.isCancelled {
                    try? await Task.sleep(for: interval)
                    await self.flush()
                }
            }
        }
    }

    func flush() async {
        guard let database, !buffer.isEmpty else { return }
        let batch = buffer
        buffer.removeAll(keepingCapacity: true)
        for start in stride(from: 0, to: batch.count, by: chunkSize) {
            let chunk = Array(batch[start ..< min(start + chunkSize, batch.count)])
            do {
                try await chunk.create(on: database)
            } catch {
                logger?.report(error: error)
            }
        }
    }
}

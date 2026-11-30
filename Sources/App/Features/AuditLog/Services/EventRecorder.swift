import Fluent
import Foundation
import Logging

actor EventRecorder {
    static let shared = EventRecorder()

    private let interval: Duration = .seconds(2)
    private let capacity = 50_000
    private var buffer: [AuditRow] = []
    private var dropped = 0
    private var database: (any Database)?
    private var logger: Logger?
    private var loop: Task<Void, Never>?

    func record(_ row: AuditRow, db: any Database, logger: Logger) {
        database = db
        self.logger = logger
        if buffer.count >= capacity {
            buffer.removeFirst()
            dropped += 1
        }
        buffer.append(row)
        guard loop == nil else { return }
        loop = Task { [interval] in
            while !Task.isCancelled {
                try? await Task.sleep(for: interval)
                await self.flush()
            }
        }
    }

    func flush() async {
        guard let database, let logger, !buffer.isEmpty else { return }
        if dropped > 0 {
            logger.warning("Audit buffer full; dropped \(dropped) oldest rows")
            dropped = 0
        }
        let batch = buffer
        buffer.removeAll(keepingCapacity: true)
        await AuditRowWriter.write(batch, on: database, logger: logger)
    }
}

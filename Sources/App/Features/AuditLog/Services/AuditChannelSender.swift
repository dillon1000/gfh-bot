import DiscordBM
import Foundation

actor AuditChannelSender {
    static let maxAttempts = 5
    static let backlogSteps = [100, 1_000, 10_000, 100_000]

    private let channel: ChannelSnowflake
    private let bot: Bot
    private var queue: [AuditPost] = []
    private var head = 0
    private var draining = false
    private var warnedStep = 0

    init(channel: String, bot: Bot) {
        self.channel = ChannelSnowflake(channel)
        self.bot = bot
    }

    func enqueue(_ post: AuditPost) {
        queue.append(post)
        let pending = queue.count - head
        if warnedStep < Self.backlogSteps.count, pending >= Self.backlogSteps[warnedStep] {
            bot.logger.warning("Audit backlog for \(channel.rawValue): \(pending) messages")
            warnedStep += 1
        }
        guard !draining else { return }
        draining = true
        Task { await drain() }
    }

    private func drain() async {
        while let post = next() {
            await deliver(post)
        }
        draining = false
    }

    private func next() -> AuditPost? {
        guard head < queue.count else {
            queue.removeAll(keepingCapacity: true)
            head = 0
            warnedStep = 0
            return nil
        }
        let post = queue[head]
        head += 1
        if head >= 1_024 {
            queue.removeFirst(head)
            head = 0
        }
        return post
    }

    private func deliver(_ post: AuditPost) async {
        for attempt in 1 ... Self.maxAttempts {
            do {
                try await bot.send(channel, post.message, files: post.files)
                return
            } catch {
                guard attempt < Self.maxAttempts, Self.isTransient(error) else {
                    bot.logger.warning("Audit post \(post.title) to \(channel.rawValue) failed after \(attempt) tries: \(error)")
                    return
                }
                try? await Task.sleep(for: .seconds(1 << (attempt - 1)))
            }
        }
    }

    static func isTransient(_ error: any Error) -> Bool {
        switch error {
        case DiscordHTTPError.rateLimited: true
        case let DiscordHTTPError.badStatusCode(response): response.status.code == 429 || response.status.code >= 500
        case let DiscordHTTPErrorResponse.badStatusCode(response): response.status.code == 429 || response.status.code >= 500
        case is DiscordHTTPError, is DiscordHTTPErrorResponse: false
        default: true
        }
    }
}

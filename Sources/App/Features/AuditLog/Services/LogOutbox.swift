import DiscordBM
import Foundation

actor LogOutbox {
    static let shared = LogOutbox()

    private let tick: Duration = .seconds(2)
    private let digestEvery = 5
    private let maxMessagesPerFlush = 3
    private let maxQueued = 200
    private var cards: [String: [AuditCard]] = [:]
    private var digests: [String: Digest] = [:]
    private var ticks = 0
    private var bot: Bot?
    private var loop: Task<Void, Never>?

    func post(_ card: AuditCard, to channel: String, bot: Bot) {
        start(bot)
        var queue = cards[channel, default: []]
        if queue.count >= maxQueued { queue.removeFirst() }
        queue.append(card)
        cards[channel] = queue
    }

    func post(_ line: DigestLine, to channel: String, bot: Bot) {
        start(bot)
        digests[channel, default: Digest()].add(key: line.key, text: line.text, replace: line.replace)
    }

    private func start(_ bot: Bot) {
        self.bot = bot
        guard loop == nil else { return }
        loop = Task { [tick] in
            while !Task.isCancelled {
                try? await Task.sleep(for: tick)
                await self.flush()
            }
        }
    }

    private func flush() async {
        guard let bot else { return }
        ticks += 1
        for (channel, queue) in cards where !queue.isEmpty {
            let batches = CardBatcher.batches(queue).prefix(maxMessagesPerFlush)
            cards[channel] = Array(queue.dropFirst(batches.reduce(0) { $0 + $1.count }))
            for batch in batches {
                await send(bot, channel, batch.map(\.ui))
            }
        }
        guard ticks % digestEvery == 0 else { return }
        let pending = digests.filter { !$0.value.isEmpty }
        digests.removeAll()
        for (channel, digest) in pending {
            await send(bot, channel, DigestView.message(digest))
        }
    }

    private func send(_ bot: Bot, _ channel: String, _ message: UIMessage) async {
        do {
            try await bot.send(ChannelSnowflake(channel), message)
        } catch {
            bot.logger.warning("Audit log send failed: \(error)")
        }
    }
}

struct DigestLine: Sendable, Equatable {
    var key: String
    var text: String
    var replace: Bool = false
}

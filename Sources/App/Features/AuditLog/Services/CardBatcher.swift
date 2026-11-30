enum CardBatcher {
    static func batches(_ cards: [AuditCard], maxCards: Int = 8, maxChars: Int = 3800) -> [[AuditCard]] {
        var result: [[AuditCard]] = []
        var current: [AuditCard] = []
        var chars = 0
        for card in cards {
            let size = card.text.count
            if !current.isEmpty, current.count >= maxCards || chars + size > maxChars {
                result.append(current)
                current = []
                chars = 0
            }
            current.append(card)
            chars += size
        }
        if !current.isEmpty { result.append(current) }
        return result
    }
}

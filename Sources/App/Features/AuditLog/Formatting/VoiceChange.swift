enum VoiceChange {
    static func describe(old: String?, new: String?, muted: Bool, deafened: Bool) -> String {
        switch (old, new) {
        case let (nil, new?): "joined \(AuditText.channel(new))"
        case let (old?, nil): "left \(AuditText.channel(old))"
        case let (old?, new?) where old != new: "moved \(AuditText.channel(old)) → \(AuditText.channel(new))"
        case (nil, nil): "left voice"
        default: deafened ? "deafened" : muted ? "muted" : "unmuted"
        }
    }
}

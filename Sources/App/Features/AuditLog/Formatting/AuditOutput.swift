enum AuditOutput: Sendable, Equatable {
    case card(AuditCard)
    case line(DigestLine)
}

@testable import App
import Foundation
import Testing

@Suite struct PollExportTests {
    let choices = [PollChoice(label: "Yes"), PollChoice(label: "No")]
    let rows = [
        ExportRow(userId: "111", choices: [0], other: nil, text: nil, updatedAt: Date(timeIntervalSince1970: 0)),
        ExportRow(userId: "222", choices: [], other: "Say \"hi\", ok", text: nil, updatedAt: Date(timeIntervalSince1970: 60)),
    ]

    @Test func escaping() {
        #expect(PollCSV.escape("plain") == "plain")
        #expect(PollCSV.escape("a,b") == "\"a,b\"")
        #expect(PollCSV.escape("say \"x\"") == "\"say \"\"x\"\"\"")
        #expect(PollCSV.escape("=SUM(A1)") == "'=SUM(A1)")
    }

    @Test func publicExportHasVoters() {
        let csv = PollCSV.export(choices: choices, anonymous: false, rows: rows)
        let lines = csv.split(separator: "\n")
        #expect(lines[0] == "user_id,choices,other,text,updated_at")
        #expect(lines[1] == "111,Yes,,,1970-01-01T00:00:00Z")
        #expect(lines[2] == "222,,\"Say \"\"hi\"\", ok\",,1970-01-01T00:01:00Z")
    }

    @Test func anonymousExportHidesVoters() {
        let csv = PollCSV.export(choices: choices, anonymous: true, rows: rows)
        #expect(csv.hasPrefix("choices,other,text\n"))
        #expect(!csv.contains("111"))
        #expect(!csv.contains("222"))
        #expect(!csv.contains("1970"))
    }

    @Test func auditAnonymizes() {
        let entries = [
            AuditEntry(userId: "111", choices: [0], at: Date(timeIntervalSince1970: 1)),
            AuditEntry(userId: "222", choices: [1], at: Date(timeIntervalSince1970: 2)),
            AuditEntry(userId: "111", choices: [1], at: Date(timeIntervalSince1970: 3)),
        ]
        let anonymous = PollAuditLog.lines(entries, choices: choices, anonymous: true)
        #expect(anonymous == ["Voter 1 voted → Yes", "Voter 2 voted → No", "Voter 1 changed → No"])
        let named = PollAuditLog.lines(entries, choices: choices, anonymous: false)
        #expect(named[2] == "<t:3:f> <@111> changed → No")
    }
}

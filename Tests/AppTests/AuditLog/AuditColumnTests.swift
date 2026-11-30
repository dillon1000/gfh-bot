@testable import App
import Fluent
import Testing

@Test func flattenerProducesOneFieldPerLeaf() {
    let fields = AuditFlattener.fields(AuditSample.object(AuditSample.reaction))
    let byKey = Dictionary(uniqueKeysWithValues: fields.map { ($0.key, $0.value) })
    #expect(byKey["emoji.name"] == "❤️")
    #expect(byKey["emoji.id"] == .some(nil))
    #expect(byKey["member.user.id"] == "1216788577363558481")
    #expect(byKey["member.roles"] == #"["1195423309899251713"]"#)
    #expect(byKey["type"] == "0")
    #expect(byKey["burst"] == "false")
    #expect(byKey["member"] == nil)
    #expect(fields.count == 27)
}

@Test func columnNamesFollowPaths() {
    #expect(AuditColumnName.make(["emoji", "name"]) == "f_emoji__name")
    #expect(AuditColumnName.make(["member", "user", "id"]) == "f_member__user__id")
    #expect(AuditColumnName.make(["type"]) == "f_type")
}

@Test func unsafeOrLongNamesGetHashedDeterministically() {
    let odd = AuditColumnName.make(["Emoji-Name"])
    #expect(odd.hasPrefix("f_emoji_name_"))
    #expect(odd.count == "f_emoji_name_".count + 8)
    #expect(odd != AuditColumnName.make(["emoji_name"]))
    #expect(AuditColumnName.make(["a_", "b"]) != AuditColumnName.make(["a", "_b"]))
    let path = Array(repeating: "very_long_segment", count: 8)
    let long = AuditColumnName.make(path)
    #expect(long.utf8.count == AuditColumnName.maxBytes)
    #expect(long == AuditColumnName.make(path))
    #expect(long != AuditColumnName.make(path + ["x"]))
    #expect(long.allSatisfy { $0.isASCII && ($0.isLowercase || $0.isNumber || $0 == "_") })
    #expect(AuditColumnName.hash("") == "811c9dc5")
}

@Test func writerChunksByBindCount() {
    let wide: [FieldKey: DatabaseQuery.Value] = Dictionary(uniqueKeysWithValues: (0 ..< 300).map { (FieldKey.string("c\($0)"), DatabaseQuery.Value.null) })
    let chunks = AuditRowWriter.chunks(Array(repeating: wide, count: 250))
    #expect(chunks.map(\.count) == [100, 100, 50])
    let narrow: [FieldKey: DatabaseQuery.Value] = ["a": .null]
    #expect(AuditRowWriter.chunks(Array(repeating: narrow, count: 1200)).map(\.count) == [500, 500, 200])
}

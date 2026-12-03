import Foundation

struct PreviewMedia: Codable, Sendable, Equatable {
    var url: String
    var video: Bool = false
    var alt: String?
}

struct PreviewQuote: Codable, Sendable, Equatable {
    var name: String
    var handle: String?
    var text: String
}

struct LinkPreview: Codable, Sendable, Equatable {
    enum Kind: String, Codable, Sendable { case post, article }

    var kind: Kind
    var site: String
    var url: String
    var title: String?
    var name: String?
    var handle: String?
    var avatar: String?
    var verified = false
    var text = ""
    var media: [PreviewMedia] = []
    var quote: PreviewQuote?
    var stats: [String] = []
    var date: Date?
    var snapshot: String?

    static let maxMedia = 20

    mutating func cap() {
        media = Array(media.prefix(Self.maxMedia))
        text = PreviewText.clean(text)
    }
}

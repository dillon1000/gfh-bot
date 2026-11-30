struct MediaFile: Sendable {
    let url: String
    let contentType: String?
    let filename: String
}

enum MediaPick {
    static let extensions: Set<String> = ["png", "jpg", "jpeg", "gif", "webp"]

    static func image(_ files: [MediaFile], embeds: [String] = []) -> String? {
        files.first(where: isImage)?.url ?? embeds.first
    }

    static func isImage(_ file: MediaFile) -> Bool {
        if let type = file.contentType { return type.hasPrefix("image/") }
        guard let ext = file.filename.split(separator: ".").last, file.filename.contains(".") else { return false }
        return extensions.contains(ext.lowercased())
    }

    static func clip(_ text: String, max: Int = 1800) -> String {
        text.count <= max ? text : String(text.prefix(max - 1)) + "…"
    }
}

import Foundation
import Logging

enum PostCardImage {
    static let filename = "post.png"

    static func render(_ preview: LinkPreview, http: PreviewHTTP, logger: Logger) async -> Data? {
        var avatar: String?
        if let url = preview.avatar, let data = await http.data(url, accept: "image/*", timeout: 5), let mime = mime(data) {
            avatar = "data:\(mime);base64,\(data.base64EncodedString())"
        }
        do {
            return try await ChartRasterizer.png(PostCardSVG.render(preview, avatar: avatar))
        } catch {
            logger.warning("Post card render failed: \(error)")
            return nil
        }
    }

    static func mime(_ data: Data) -> String? {
        let bytes = [UInt8](data.prefix(4))
        if bytes.starts(with: [0xFF, 0xD8]) { return "image/jpeg" }
        if bytes.starts(with: [0x89, 0x50, 0x4E, 0x47]) { return "image/png" }
        if bytes.starts(with: [0x47, 0x49, 0x46]) { return "image/gif" }
        return nil
    }
}

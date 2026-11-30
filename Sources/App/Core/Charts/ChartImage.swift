import DiscordBM
import Foundation
import Logging
import NIOCore
import NIOFoundationCompat

struct ChartImage: Sendable {
    let filename: String
    let png: Data
    let alt: String

    var file: RawFile { RawFile(data: ByteBuffer(data: png), filename: filename) }
    var component: UIComponent { UI.image(filename, alt: alt) }

    static func render(_ svg: String, filename: String, alt: String, logger: Logger) async -> ChartImage? {
        do {
            return ChartImage(filename: filename, png: try await ChartRasterizer.png(svg), alt: alt)
        } catch {
            logger.warning("Chart render failed: \(error)")
            return nil
        }
    }
}

extension UI {
    static func image(_ attachment: String, alt: String? = nil) -> UIComponent {
        .mediaGallery(.init(items: [.init(media: .init(url: .attachment(name: attachment)), description: alt)]))
    }
}

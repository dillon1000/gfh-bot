import DiscordBM
import Foundation
import NIOCore
import NIOFoundationCompat

enum StarPreviewView {
    static let textFile = "post.txt"

    static func render(_ preview: LinkPreview, png: Data?) -> (components: [UIComponent], files: [RawFile]) {
        preview.kind == .article ? (article(preview), []) : post(preview, png: png)
    }

    static func post(_ preview: LinkPreview, png: Data?) -> (components: [UIComponent], files: [RawFile]) {
        var children: [UIComponent] = []
        var files: [RawFile] = []
        if let snapshot = preview.snapshot {
            children.append(gallery([PreviewMedia(url: snapshot)]))
        } else if let png {
            files.append(RawFile(data: ByteBuffer(data: png), filename: PostCardImage.filename))
            children.append(UI.image(PostCardImage.filename, alt: "\(preview.name ?? preview.site) on \(preview.site)"))
        } else {
            let author = [preview.name.map { "**\($0)**" }, preview.handle.map { "@\($0)" }].compactMap { $0 }.joined(separator: " ")
            children.append(UI.text([author, MediaPick.clip(preview.text, max: 1500)].filter { !$0.isEmpty }.joined(separator: "\n")))
        }
        for start in stride(from: 0, to: preview.media.count, by: 10) {
            children.append(gallery(Array(preview.media[start..<min(start + 10, preview.media.count)])))
        }
        if png != nil, PostCardLayout.bodyLines(preview).truncated {
            files.append(RawFile(data: ByteBuffer(string: preview.text), filename: textFile))
            children.append(.file(.init(file: .init(url: .attachment(name: textFile)))))
        }
        return (children, files)
    }

    static func article(_ preview: LinkPreview) -> [UIComponent] {
        let meta = [preview.site, preview.name].compactMap { $0 }.joined(separator: " · ")
        var lines = ["-# \(meta)"]
        if let title = preview.title {
            let label = title.replacingOccurrences(of: "[", with: "(").replacingOccurrences(of: "]", with: ")")
            lines.append("### [\(MediaPick.clip(label, max: 200))](\(preview.url))")
        }
        if !preview.text.isEmpty { lines.append(MediaPick.clip(preview.text, max: 400)) }
        var children = [UI.text(lines.joined(separator: "\n"))]
        if !preview.media.isEmpty { children.append(gallery(Array(preview.media.prefix(1)))) }
        return children
    }

    static func gallery(_ media: [PreviewMedia]) -> UIComponent {
        .mediaGallery(.init(items: media.map { item in
            .init(media: .init(url: .exact(item.url)), description: item.alt.map { MediaPick.clip($0, max: 1000) })
        }))
    }
}

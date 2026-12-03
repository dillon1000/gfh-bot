import Foundation

enum PostCardSVG {
    static let link = "#4f9cf9"

    static func render(_ preview: LinkPreview, avatar: String?) -> String {
        let layout = PostCardLayout.self
        let width = layout.width, pad = layout.padding
        let body = layout.bodyLines(preview)
        let quote = preview.quote.map { quoteLines($0) }
        var height = pad + 80 + 28
        height += Double(body.lines.count) * layout.lineHeight
        if let quote { height += 28 + 60 + Double(quote.count) * 34 + 28 }
        if body.truncated { height += 40 }
        height += 30 + 60 + pad - 20

        var canvas = SVGCanvas(width: width, height: height)
        canvas.rect(ChartFrame(x: 0, y: 0, width: width, height: height), fill: ChartTheme.card, radius: 28)

        let avatarSize: Double = 80
        let center = ChartPoint(x: pad + avatarSize / 2, y: pad + avatarSize / 2)
        if let avatar {
            canvas.add("<clipPath id=\"a\"><circle cx=\"\(SVGCanvas.number(center.x))\" cy=\"\(SVGCanvas.number(center.y))\" r=\"\(SVGCanvas.number(avatarSize / 2))\"/></clipPath>")
            canvas.add("<image href=\"\(avatar)\" x=\"\(SVGCanvas.number(pad))\" y=\"\(SVGCanvas.number(pad))\" width=\"\(SVGCanvas.number(avatarSize))\" height=\"\(SVGCanvas.number(avatarSize))\" clip-path=\"url(#a)\" preserveAspectRatio=\"xMidYMid slice\"/>")
        } else {
            canvas.circle(center, radius: avatarSize / 2, fill: ChartTheme.track)
            let initial = String((preview.name ?? preview.handle ?? preview.site).prefix(1)).uppercased()
            canvas.text(initial, at: ChartPoint(x: center.x, y: center.y + 12), size: 34, fill: ChartTheme.muted, weight: 700, anchor: .middle)
        }

        let textX = pad + avatarSize + 22
        let siteWidth = PostCardLayout.measure(Substring(preview.site), size: 22) + 10
        let name = ChartText.fit(preview.name ?? preview.handle ?? preview.site, width: width - textX - pad - siteWidth - 50, size: 30, bold: true)
        canvas.text(name, at: ChartPoint(x: textX, y: pad + 34), size: 30, weight: 700)
        if preview.verified {
            let x = textX + PostCardLayout.measure(Substring(name), size: 30) * 1.08 + 18
            canvas.circle(ChartPoint(x: x, y: pad + 24), radius: 12, fill: link)
            canvas.path("M\(SVGCanvas.number(x - 5.5)) \(SVGCanvas.number(pad + 24)) l4 4 l7 -8", stroke: ChartTheme.text, width: 2.6)
        }
        if let handle = preview.handle {
            canvas.text("@" + handle, at: ChartPoint(x: textX, y: pad + 70), size: 23, fill: ChartTheme.muted)
        }
        canvas.text(preview.site, at: ChartPoint(x: width - pad, y: pad + 34), size: 22, fill: ChartTheme.faint, weight: 600, anchor: .end)

        var y = pad + avatarSize + 28 + layout.textSize
        for line in body.lines {
            canvas.text(spans(line), at: ChartPoint(x: pad, y: y), size: layout.textSize)
            y += layout.lineHeight
        }
        if body.truncated {
            canvas.text("Full text attached", at: ChartPoint(x: pad, y: y + 4), size: 22, fill: link, weight: 600)
            y += 40
        }

        if let quote, let source = preview.quote {
            let top = y - layout.textSize + 24
            let boxHeight = 60 + Double(quote.count) * 34 + 10
            canvas.rect(ChartFrame(x: pad, y: top, width: width - 2 * pad, height: boxHeight), fill: ChartTheme.background, radius: 18, stroke: ChartTheme.border)
            let label = [source.name, source.handle.map { "@" + $0 }].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "  ")
            canvas.text(ChartText.fit(label, width: width - 2 * pad - 48, size: 22, bold: true), at: ChartPoint(x: pad + 24, y: top + 40), size: 22, weight: 700)
            var quoteY = top + 78
            for line in quote {
                canvas.text(spans(line), at: ChartPoint(x: pad + 24, y: quoteY), size: 23)
                quoteY += 34
            }
            y = top + boxHeight + 28 + layout.textSize
        }

        let footer = height - pad + 6
        canvas.line(ChartPoint(x: pad, y: footer - 44), ChartPoint(x: width - pad, y: footer - 44), stroke: ChartTheme.border)
        let date = preview.date.map(Self.date) ?? ""
        let dateWidth = PostCardLayout.measure(Substring(date), size: 21) + 30
        canvas.text(ChartText.fit(preview.stats.joined(separator: " · "), width: width - 2 * pad - dateWidth, size: 21), at: ChartPoint(x: pad, y: footer), size: 21, fill: ChartTheme.muted)
        canvas.text(date, at: ChartPoint(x: width - pad, y: footer), size: 21, fill: ChartTheme.faint, anchor: .end)
        return canvas.render()
    }

    static func quoteLines(_ quote: PreviewQuote) -> [String] {
        let width = PostCardLayout.width - 2 * PostCardLayout.padding - 48
        let lines = PostCardLayout.wrap(quote.text, width: width, size: 23)
        return PostCardLayout.clipped(lines.isEmpty ? [""] : lines, max: PostCardLayout.quoteLines).lines
    }

    static func spans(_ line: String) -> [ChartSpan] {
        var spans: [ChartSpan] = []
        for (index, word) in line.split(separator: " ", omittingEmptySubsequences: false).enumerated() {
            let text = (index == 0 ? "" : " ") + word
            let highlighted = word.hasPrefix("@") || word.hasPrefix("#") || word.hasPrefix("$") && word.count > 1 && word.dropFirst().first?.isLetter == true || word.hasPrefix("http")
            let fill = highlighted ? link : ChartTheme.text
            if let last = spans.last, last.fill == fill {
                spans[spans.count - 1].text += text
            } else {
                spans.append(ChartSpan(text: text, fill: fill))
            }
        }
        return spans
    }

    static func date(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "MMM d, yyyy · h:mm a 'UTC'"
        return formatter.string(from: date)
    }
}

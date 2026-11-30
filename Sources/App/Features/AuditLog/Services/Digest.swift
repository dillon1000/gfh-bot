struct Digest: Sendable, Equatable {
    struct Line: Sendable, Equatable {
        var key: String
        var text: String
        var count: Int
    }

    private(set) var lines: [Line] = []

    var isEmpty: Bool { lines.isEmpty }

    mutating func add(key: String, text: String, replace: Bool = false) {
        if let index = lines.firstIndex(where: { $0.key == key }) {
            lines[index].count += 1
            if replace { lines[index].text = text }
        } else {
            lines.append(Line(key: key, text: text, count: 1))
        }
    }

    func render(maxChars: Int) -> String {
        var output: [String] = []
        var used = 0
        for (index, line) in lines.enumerated() {
            let text = line.count > 1 ? "\(line.text) ×\(line.count)" : line.text
            if used + text.count + 1 > maxChars - 16 {
                output.append("+\(lines.count - index) more")
                break
            }
            output.append(text)
            used += text.count + 1
        }
        return output.joined(separator: "\n")
    }
}

import Foundation

struct LyricLine: Identifiable, Equatable {
    let id: Int
    let time: Double
    let text: String
}

enum LrcParser {
    static func parse(_ raw: String) -> [LyricLine] {
        var lines: [LyricLine] = []
        let tagRegex = try? NSRegularExpression(pattern: "\\[(\\d{1,2}):(\\d{1,2}(?:\\.\\d{1,3})?)\\]")
        let plainLines = raw.components(separatedBy: .newlines)
        var index = 0

        for plain in plainLines {
            let trimmed = plain.trimmingCharacters(in: .whitespaces)
            guard let regex = tagRegex, !trimmed.isEmpty else { continue }
            let range = NSRange(trimmed.startIndex..., in: trimmed)
            let matches = regex.matches(in: trimmed, range: range)
            guard !matches.isEmpty else { continue }

            var text = trimmed
            for m in matches.reversed() {
                text = (text as NSString).replacingCharacters(in: m.range, with: "")
            }
            text = text.trimmingCharacters(in: .whitespaces)

            for m in matches {
                let mm = m.range(at: 1)
                let ss = m.range(at: 2)
                let minStr = (trimmed as NSString).substring(with: mm)
                let secStr = (trimmed as NSString).substring(with: ss)
                if let min = Double(minStr), let sec = Double(secStr) {
                    lines.append(LyricLine(id: index, time: min * 60 + sec, text: text))
                    index += 1
                }
            }
        }
        return lines.sorted(by: { $0.time < $1.time })
    }
}

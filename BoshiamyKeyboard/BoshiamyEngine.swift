import Foundation

/// 嘸蝦米查表引擎。
/// 字根表 boshiamy.txt 來自 fcitx5-table-extra（資料檔為 public domain）。
/// 格式：前幾行是表頭（鍵碼=…／碼長=5／[数据]），之後每行「code 字」。
final class BoshiamyEngine {
    static let shared = BoshiamyEngine()

    private struct Entry {
        let code: String
        let word: String
        let order: Int
    }

    /// 全部條目，依 code 排序（同 code 保持原表順序），方便用二分搜尋找前綴區間。
    private var entries: [Entry] = []
    /// 完全符合的碼 -> 候選字（原表順序、去重）。
    private var exact: [String: [String]] = [:]

    private init() {
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "boshiamy", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            return
        }
        var order = 0
        for line in text.split(separator: "\n", omittingEmptySubsequences: true) {
            // 每行格式「code 字」，表頭行沒有空白分隔的碼與字，會被略過。
            guard let spaceIndex = line.firstIndex(of: " ") else { continue }
            let code = String(line[line.startIndex..<spaceIndex])
            let word = String(line[line.index(after: spaceIndex)...])
                .trimmingCharacters(in: .whitespaces)
            guard !code.isEmpty, !word.isEmpty,
                  code.allSatisfy({ $0.isLetter || ",.'[]".contains($0) }) else { continue }
            entries.append(Entry(code: code, word: word, order: order))
            order += 1
            if exact[code]?.contains(word) != true {
                exact[code, default: []].append(word)
            }
        }
        entries.sort {
            if $0.code != $1.code { return $0.code < $1.code }
            return $0.order < $1.order
        }
    }

    /// 這個碼有沒有完全符合的字。
    func hasExact(_ code: String) -> Bool {
        return exact[code.lowercased()]?.isEmpty == false
    }

    /// 候選字：完全符合的優先，其次以目前碼為開頭的（短碼優先、同長度照原表順序），去重保序。
    func candidates(for code: String, limit: Int = 80) -> [String] {
        let key = code.lowercased()
        guard !key.isEmpty else { return [] }
        var result: [String] = []
        var seen = Set<String>()
        for word in exact[key] ?? [] {
            if seen.insert(word).inserted { result.append(word) }
        }
        // 二分搜尋找出所有以 key 為開頭的條目區間。
        var lo = 0
        var hi = entries.count
        while lo < hi {
            let mid = (lo + hi) / 2
            if entries[mid].code < key { lo = mid + 1 } else { hi = mid }
        }
        var prefixed: [Entry] = []
        var i = lo
        while i < entries.count, entries[i].code.hasPrefix(key) {
            if entries[i].code.count > key.count {
                prefixed.append(entries[i])
            }
            i += 1
        }
        prefixed.sort {
            if $0.code.count != $1.code.count { return $0.code.count < $1.code.count }
            return $0.order < $1.order
        }
        for entry in prefixed {
            if result.count >= limit { break }
            if seen.insert(entry.word).inserted { result.append(entry.word) }
        }
        return result
    }
}

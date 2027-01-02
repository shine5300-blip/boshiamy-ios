import SwiftUI
import UIKit

/// 外接實體鍵盤打字模式。
/// iOS 不允許第三方鍵盤搭配實體鍵盤，所以在 App 內攔截實體鍵盤按鍵，
/// 用同一份無蝦米字根表組字選字，打完用分享直接送到其他 App（不用複製）。
final class HardwareTypingModel: ObservableObject {
    @Published var text: String = ""
    @Published var composition: String = ""
    @Published var candidates: [String] = []

    private let engine = AppBoshiamyEngine.shared
    weak var textView: UITextView?
    var onEnterSend: (() -> Void)?

    private func refreshCandidates() {
        candidates = composition.isEmpty ? [] : engine.candidates(for: composition)
    }

    func commit(_ word: String) {
        guard let tv = textView else { return }
        let range = tv.selectedRange
        if let start = tv.position(from: tv.beginningOfDocument, offset: range.location),
           let end = tv.position(from: start, offset: range.length),
           let textRange = tv.textRange(from: start, to: end) {
            tv.replace(textRange, withText: word)
        } else {
            tv.insertText(word)
        }
        text = tv.text ?? ""
        composition = ""
        refreshCandidates()
    }

    /// 處理一個按鍵輸入。回傳 true 表示已攔截（不要讓系統再插入）。
    func handle(replacement: String) -> Bool {
        // 刪除鍵
        if replacement.isEmpty {
            if !composition.isEmpty {
                composition.removeLast()
                refreshCandidates()
                return true
            }
            return false
        }
        // Enter
        if replacement == "\n" {
            if !composition.isEmpty, let first = candidates.first {
                commit(first)
            } else if !composition.isEmpty {
                commit(composition)
            }
            onEnterSend?()
            return true
        }
        // 空白鍵選第一候選
        if replacement == " " {
            if let first = candidates.first {
                commit(first)
                return true
            }
            return composition.isEmpty ? false : true
        }
        guard replacement.count == 1, let ch = replacement.first else {
            return false // 貼上等多字輸入直接放行
        }
        // 數字鍵選字
        if ch.isNumber, !composition.isEmpty,
           let n = ch.wholeNumberValue, n >= 1, n <= candidates.count {
            commit(candidates[n - 1])
            return true
        }
        // 組字字元
        let lower = Character(ch.lowercased())
        if lower.isLetter || ",.'[]".contains(lower) {
            if composition.count >= 4, engine.hasExact(composition),
               let first = candidates.first {
                commit(first)
            }
            if composition.count >= 5 {
                commit(candidates.first ?? composition)
            }
            composition.append(lower)
            refreshCandidates()
            return true
        }
        // 其他標點：先上第一候選，再插入全形標點
        let punct: [Character: String] = [
            "?": "？", "!": "！", ":": "：", ";": "；",
            "(": "（", ")": "）", "~": "～"
        ]
        if let full = punct[ch] {
            if let first = candidates.first { commit(first) }
            commit(full)
            return true
        }
        return false
    }

    func clearAll() {
        text = ""
        composition = ""
        candidates = []
        textView?.text = ""
        textView?.becomeFirstResponder()
    }
}

/// App 內查表引擎，字根表讀鍵盤 extension 裡的那一份，不重複打包。
final class AppBoshiamyEngine {
    static let shared = AppBoshiamyEngine()

    private struct Entry {
        let code: String
        let word: String
        let order: Int
    }

    private var entries: [Entry] = []
    private var exact: [String: [String]] = [:]

    private init() { load() }

    private func load() {
        var url = Bundle.main.url(forResource: "boshiamy", withExtension: "txt")
        if url == nil {
            let appex = Bundle.main.bundleURL
                .appendingPathComponent("PlugIns/BoshiamyKeyboard.appex/boshiamy.txt")
            if FileManager.default.fileExists(atPath: appex.path) { url = appex }
        }
        guard let fileURL = url,
              let text = try? String(contentsOf: fileURL, encoding: .utf8) else { return }
        var order = 0
        for line in text.split(separator: "\n", omittingEmptySubsequences: true) {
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

    func hasExact(_ code: String) -> Bool {
        return exact[code.lowercased()]?.isEmpty == false
    }

    func candidates(for code: String, limit: Int = 30) -> [String] {
        let key = code.lowercased()
        guard !key.isEmpty else { return [] }
        var result: [String] = []
        var seen = Set<String>()
        for word in exact[key] ?? [] {
            if seen.insert(word).inserted { result.append(word) }
        }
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

/// 攔截實體鍵盤按鍵的文字框。
struct HardwareTextView: UIViewRepresentable {
    @ObservedObject var model: HardwareTypingModel

    func makeCoordinator() -> Coordinator { Coordinator(model: model) }

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.font = .systemFont(ofSize: 22)
        tv.delegate = context.coordinator
        tv.autocorrectionType = .no
        tv.autocapitalizationType = .none
        tv.smartQuotesType = .no
        tv.smartDashesType = .no
        tv.backgroundColor = .secondarySystemBackground
        tv.layer.cornerRadius = 12
        tv.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        model.textView = tv
        DispatchQueue.main.async { tv.becomeFirstResponder() }
        return tv
    }

    func updateUIView(_ tv: UITextView, context: Context) {
        if tv.text != model.text, !tv.isFirstResponder {
            tv.text = model.text
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        let model: HardwareTypingModel
        init(model: HardwareTypingModel) { self.model = model }

        func textView(_ textView: UITextView,
                      shouldChangeTextIn range: NSRange,
                      replacementText text: String) -> Bool {
            model.textView = textView
            if model.handle(replacement: text) {
                return false
            }
            return true
        }

        func textViewDidChange(_ textView: UITextView) {
            model.text = textView.text ?? ""
        }
    }
}

/// 分享文字到其他 App（LINE 等），不用複製貼上。
struct ShareSheet: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var model = HardwareTypingModel()
    @State private var showShare = false
    @Environment(\.openURL) private var openURL

    private func preparedText() -> String {
        if let first = model.candidates.first { model.commit(first) }
        return model.text
    }
    private func openEncoded(_ base: String) {
        let encoded = preparedText().addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
        if let url = URL(string: base + encoded) { openURL(url) }
    }

    var body: some View {
        GeometryReader { geo in
            let compact = geo.size.width < 520
            VStack(alignment: .leading, spacing: compact ? 8 : 12) {
                HStack {
                    Text("無蝦米")
                        .font(compact ? .title2.bold() : .largeTitle.bold())
                    Spacer()
                    Button("清空") { model.clearAll() }
                        .disabled(model.text.isEmpty && model.composition.isEmpty)
                    Button("複製全部") {
                        if let first = model.candidates.first { model.commit(first) }
                        UIPasteboard.general.string = model.text
                        model.clearAll()
                    }
                    .disabled(model.text.isEmpty && model.candidates.isEmpty)
                    .keyboardShortcut(.return, modifiers: [.command, .shift])
                    Button("分享") {
                        if let first = model.candidates.first { model.commit(first) }
                        showShare = true
                    }
                    .disabled(model.text.isEmpty && model.candidates.isEmpty)
                    Button {
                        if let first = model.candidates.first { model.commit(first) }
                        let encoded = model.text.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
                        if let url = URL(string: "https://line.me/R/share?text=\(encoded)") {
                            openURL(url)
                        }
                    } label: {
                        Label("送到 LINE", systemImage: "paperplane.fill")
                            .font(.headline)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(model.text.isEmpty && model.candidates.isEmpty)
                    .keyboardShortcut(.return, modifiers: .command)
                }

                HStack(spacing: 8) {
                    Button("Gemini") {
                        UIPasteboard.general.string = preparedText()
                        if let url = URL(string: "googleapp://robin") { openURL(url) }
                    }
                    .keyboardShortcut("1", modifiers: .command)
                    Button("LINE") { openEncoded("https://line.me/R/share?text=") }
                        .keyboardShortcut("2", modifiers: .command)
                    Button("Messages") { openEncoded("sms:&body=") }
                        .keyboardShortcut("3", modifiers: .command)
                    Button("Chrome") { openEncoded("googlechrome://www.google.com/search?q=") }
                        .keyboardShortcut("4", modifiers: .command)
                    Spacer()
                    Text("⌘1 Gemini（貼上）⌘2 LINE ⌘3 Messages ⌘4 Chrome")
                        .font(.footnote).foregroundColor(.secondary)
                }
                .buttonStyle(.bordered)
                .disabled(model.text.isEmpty && model.candidates.isEmpty)

                if !compact {
                    Text("外接鍵盤直接打：打字根組字，空白鍵選第一個字，數字鍵選字，Enter 換行，⌘+Enter 直接送到 LINE；分割畫面時按 ⇧+⌘+Enter 複製全部，點旁邊 App 的輸入框按 ⌘+V 貼上。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 8) {
                    Text(model.composition.isEmpty ? "組字區" : model.composition)
                        .font(.title3.monospaced().bold())
                        .foregroundColor(model.composition.isEmpty ? .secondary : .orange)
                        .frame(minWidth: 90, alignment: .leading)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Array(model.candidates.enumerated()), id: \.offset) { index, word in
                                Button {
                                    model.commit(word)
                                } label: {
                                    Text(index < 9 ? "\(index + 1) \(word)" : word)
                                        .font(.title3)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color(.systemBackground))
                                        .cornerRadius(8)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(8)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)

                HardwareTextView(model: model)
                    .frame(maxHeight: .infinity)

                if !compact {
                    Text("螢幕觸控鍵盤：在其他 App 按地球圖示切換到 Boshiamy 就能直接打。啟用方式：設定 → 一般 → 鍵盤 → 鍵盤 → 新增鍵盤 → Boshiamy，不用開啟完整取用。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .padding(compact ? 10 : 16)
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(text: model.text)
        }
    }
}

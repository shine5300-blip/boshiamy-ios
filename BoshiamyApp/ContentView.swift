import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var model = HardwareTypingModel()
    @Environment(\.openURL) private var openURL

    private func preparedText() -> String {
        if let first = model.candidates.first { model.commit(first) }
        return model.text
    }
    private func openEncoded(_ base: String) {
        let encoded = preparedText().addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
        if let url = URL(string: base + encoded) { openURL(url) }
    }
    private func copyAndOpen(_ urlString: String, fallback: String? = nil) {
        UIPasteboard.general.string = preparedText()
        guard let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url, options: [:]) { success in
            if !success, let fallback, let fb = URL(string: fallback) {
                UIApplication.shared.open(fb)
            }
        }
    }

    private var topButton: some View { EmptyView() }

    var body: some View {
        GeometryReader { geo in
            let compact = geo.size.width < 520
            VStack(alignment: .leading, spacing: compact ? 8 : 12) {
                HStack(spacing: 8) {
                    Text("無蝦米")
                        .font(compact ? .title2.bold() : .largeTitle.bold())
                    Spacer()
                    Button("清空") { model.clearAll() }
                        .frame(width: 86, height: 46)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                        .disabled(model.text.isEmpty && model.composition.isEmpty)
                    Button("複製全部") {
                        UIPasteboard.general.string = preparedText()
                        model.clearAll()
                    }
                    .frame(width: 86, height: 46)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                    .disabled(model.text.isEmpty && model.candidates.isEmpty)
                    .keyboardShortcut(.return, modifiers: [.command, .shift])
                    Button {
                        openEncoded("https://line.me/R/share?text=")
                    } label: {
                        Label("傳送", systemImage: "paperplane.fill")
                            .font(.headline)
                            .frame(width: 86, height: 46)
                    }
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(model.text.isEmpty && model.candidates.isEmpty)
                    .keyboardShortcut(.return, modifiers: .command)
                }
                .buttonStyle(.plain)

                HStack(spacing: 12) {
                    // Gemini (Google app)
                    Button {
                        copyAndOpen("googleapp://robin", fallback: "https://gemini.google.com/app")
                    } label: {
                        Image(systemName: "sparkle")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(Color(red: 0.28, green: 0.59, blue: 0.89))
                            .frame(width: 46, height: 46)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.separator)))
                    }
                    .keyboardShortcut("1", modifiers: .command)
                    // LINE
                    Button {
                        openEncoded("https://line.me/R/share?text=")
                    } label: {
                        Text("LINE")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundColor(.white)
                            .frame(width: 46, height: 46)
                            .background(Color(red: 0.02, green: 0.78, blue: 0.33))
                            .cornerRadius(12)
                    }
                    .keyboardShortcut("2", modifiers: .command)
                    // Messenger
                    Button {
                        copyAndOpen("fb-messenger://", fallback: "https://www.messenger.com/")
                    } label: {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 46, height: 46)
                            .background(LinearGradient(colors: [Color(red: 0, green: 0.78, blue: 1), Color(red: 0.63, green: 0.2, blue: 1), Color(red: 1, green: 0.32, blue: 0.5)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .cornerRadius(12)
                    }
                    .keyboardShortcut("3", modifiers: .command)
                    // Chrome
                    Button {
                        openEncoded("googlechrome://www.google.com/search?q=")
                    } label: {
                        ZStack {
                            Circle().fill(Color(red: 0.98, green: 0.74, blue: 0.02))
                            Circle().fill(Color(red: 0.26, green: 0.52, blue: 0.96))
                                .frame(width: 20, height: 20)
                                .overlay(Circle().stroke(Color.white, lineWidth: 3))
                        }
                        .frame(width: 44, height: 44)
                        .frame(width: 46, height: 46)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.separator)))
                    }
                    .keyboardShortcut("4", modifiers: .command)
                    // Muse
                    Button {
                        copyAndOpen("https://muse.ai")
                    } label: {
                        Text("m")
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .italic()
                            .foregroundColor(Color(red: 0.1, green: 0.35, blue: 0.95))
                            .frame(width: 46, height: 46)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.separator)))
                    }
                    .keyboardShortcut("5", modifiers: .command)
                    Spacer()
                }
                .buttonStyle(.plain)
                .disabled(model.text.isEmpty && model.candidates.isEmpty)

                if !compact {
                    Text("外接鍵盤直接打：打字根組字，空白鍵選第一個字，數字鍵選字，Enter 換行，⌘+Enter 傳送；分割畫面時按 ⇧+⌘+Enter 複製全部，點旁邊 App 的輸入框按 ⌘+V 貼上。")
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
    }
}

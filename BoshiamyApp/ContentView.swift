import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var model = HardwareTypingModel()
    @StateObject private var gemini = GeminiChatModel()
    @State private var showGemini = false
    @State private var keyInput = ""
    @State private var keySaved = false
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


    private func shareOrOpen(_ urlString: String, fallback: String) {
        let text = preparedText()
        UIPasteboard.general.string = text
        if text.isEmpty {
            copyAndOpen(urlString, fallback: fallback)
            return
        }
        let vc = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            copyAndOpen(urlString, fallback: fallback); return
        }
        var top = root
        while let presented = top.presentedViewController { top = presented }
        if let pop = vc.popoverPresentationController {
            pop.sourceView = top.view
            pop.sourceRect = CGRect(x: top.view.bounds.midX, y: 120, width: 1, height: 1)
            pop.permittedArrowDirections = []
        }
        top.present(vc, animated: true)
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
                        let q = preparedText(); showGemini = true; if gemini.hasKey && !q.isEmpty { gemini.ask(q); model.clearAll() }
                    } label: {
                        Image(uiImage: IconImages.gemini)
                            .resizable()
                            .frame(width: 46, height: 46)
                    }
                    .keyboardShortcut("1", modifiers: .command)
                    // LINE
                    Button {
                        openEncoded("https://line.me/R/share?text=")
                    } label: {
                        Image(uiImage: IconImages.line)
                            .resizable()
                            .frame(width: 46, height: 46)
                    }
                    .keyboardShortcut("2", modifiers: .command)
                    // Messenger
                    Button {
                        copyAndOpen("fb-messenger://", fallback: "https://www.messenger.com/")
                    } label: {
                        Image(uiImage: IconImages.messenger)
                            .resizable()
                            .frame(width: 46, height: 46)
                    }
                    .keyboardShortcut("3", modifiers: .command)
                    // Chrome
                    Button {
                        openEncoded("googlechrome://www.google.com/search?q=")
                    } label: {
                        Image(uiImage: IconImages.chrome)
                            .resizable()
                            .frame(width: 46, height: 46)
                    }
                    .keyboardShortcut("4", modifiers: .command)
                    // Muse
                    Button {
                        copyAndOpen("https://muse.ai")
                    } label: {
                        Image(uiImage: IconImages.muse)
                            .resizable()
                            .frame(width: 46, height: 46)
                    }
                    .keyboardShortcut("5", modifiers: .command)
                    Spacer()
                }
                .buttonStyle(.plain)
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
        .sheet(isPresented: $showGemini) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Gemini").font(.title2.bold())
                    Spacer()
                    Button("關閉") { showGemini = false }
                }
                if true {
                    Text("貼上妳的 Gemini 金鑰（免費），按儲存。貼錯可以再貼新的換掉。")
                        .font(.footnote).foregroundColor(.secondary)
                    SecureField("貼上 Gemini 金鑰", text: $keyInput)
                        .textFieldStyle(.roundedBorder)
                    Button(keySaved ? "已儲存 ✓" : "儲存金鑰") { gemini.saveKey(keyInput); keySaved = true }
                        .buttonStyle(.borderedProminent)
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(gemini.turns) { turn in
                            Text(turn.text)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: turn.role == "user" ? .trailing : .leading)
                                .background(turn.role == "user" ? Color.accentColor.opacity(0.15) : Color(.secondarySystemBackground))
                                .cornerRadius(12)
                        }
                        if gemini.loading { ProgressView("Gemini 思考中…") }
                        if let err = gemini.errorText {
                            Text(err).font(.footnote).foregroundColor(.red)
                        }
                    }
                }
                Text("要繼續問：關閉這個畫面，在無蝦米打字，再按 Gemini 圖示，就會接著問。")
                    .font(.footnote).foregroundColor(.secondary)
            }
            .padding(16)
        }
    }
}

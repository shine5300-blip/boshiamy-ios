import SwiftUI

struct ContentView: View {
    @StateObject private var model = HardwareTypingModel()
    @State private var showShare = false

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
                    Button {
                        if let first = model.candidates.first { model.commit(first) }
                        showShare = true
                    } label: {
                        Label("分享送出", systemImage: "square.and.arrow.up")
                            .font(.headline)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(model.text.isEmpty && model.candidates.isEmpty)
                    .keyboardShortcut(.return, modifiers: .command)
                }

                if !compact {
                    Text("外接鍵盤直接打：打字根組字，空白鍵選第一個字，數字鍵選字，Enter 換行，⌘+Enter 分享送出。把這個 App 拉成浮動小窗，就能在任何 App 上面打。")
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

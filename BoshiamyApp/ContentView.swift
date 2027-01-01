import SwiftUI

struct ContentView: View {
    @State private var trialText: String = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("無蝦米鍵盤")
                            .font(.largeTitle.bold())
                        Text("免費、離線、不需要「完整取用」權限。打的字不會傳出去。")
                            .foregroundColor(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("先啟用鍵盤（只要做一次）")
                            .font(.headline)
                        stepRow(1, "打開 iPhone / iPad 的「設定」")
                        stepRow(2, "點「一般」→「鍵盤」→「鍵盤」")
                        stepRow(3, "點「新增鍵盤…」，選「無蝦米」")
                        stepRow(4, "回到任何可以打字的地方，長按地球圖示，選「無蝦米」")
                        Text("注意：不需要開啟「允許完整取用」，保持關閉就好。")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("在這裡試打（只是測試用）")
                            .font(.headline)
                        Text("這個框框只是讓妳測試鍵盤有沒有裝好。平常不用打開這個 App，直接在 LINE、訊息、備忘錄等任何 App 的輸入框裡，按地球圖示切換到無蝦米，選字就直接進輸入框，跟原生輸入法一樣，不用複製貼上。\n點下面的框框試試看：打 ix 是「我」，aaf 是「錢」，空白鍵選第一個字。")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                        TextEditor(text: $trialText)
                            .frame(minHeight: 120)
                            .padding(8)
                            .background(Color(.systemBackground))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(.separator), lineWidth: 1)
                            )
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("打字小提醒")
                            .font(.headline)
                        Text("• , . ' 在字母鍵最下面一排，[ ] 在最下面一排，點了會進組字。")
                        Text("• 「符」是符號頁，有數字和，。、？！等標點。")
                        Text("• 「英」切換英文，英文模式按 ⇧ 切大小寫。")
                        Text("• 組字中按 Enter，會把打的碼原樣上字；沒組字時 Enter 是換行。")
                    }
                    .font(.subheadline)
                }
                .padding()
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func stepRow(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.footnote.bold())
                .frame(width: 22, height: 22)
                .background(Color.orange.opacity(0.85))
                .foregroundColor(.white)
                .clipShape(Circle())
            Text(text)
                .font(.subheadline)
            Spacer()
        }
    }
}

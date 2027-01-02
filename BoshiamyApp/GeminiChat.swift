import Foundation
import Combine

struct GeminiTurn: Identifiable {
    let id = UUID()
    let role: String // user / model
    let text: String
}

@MainActor
final class GeminiChatModel: ObservableObject {
    @Published var turns: [GeminiTurn] = []
    @Published var loading = false
    @Published var errorText: String? = nil
    @Published var apiKey: String = UserDefaults.standard.string(forKey: "geminiApiKey") ?? ""

    var hasKey: Bool { !apiKey.trimmingCharacters(in: .whitespaces).isEmpty }

    func saveKey(_ key: String) {
        apiKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        UserDefaults.standard.set(apiKey, forKey: "geminiApiKey")
    }

    func ask(_ question: String) {
        let q = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, hasKey, !loading else { return }
        turns.append(GeminiTurn(role: "user", text: q))
        loading = true
        errorText = nil
        let history = turns
        let key = apiKey
        Task {
            do {
                let answer = try await Self.request(key: key, history: history)
                turns.append(GeminiTurn(role: "model", text: answer))
            } catch {
                errorText = "Gemini 回覆失敗：\(error.localizedDescription)"
            }
            loading = false
        }
    }

    private static func request(key: String, history: [GeminiTurn]) async throws -> String {
        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        let contents: [[String: Any]] = history.map { turn in
            ["role": turn.role, "parts": [["text": turn.text]]]
        }
        req.httpBody = try JSONSerialization.data(withJSONObject: ["contents": contents])
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw NSError(domain: "Gemini", code: (response as? HTTPURLResponse)?.statusCode ?? 0,
                          userInfo: [NSLocalizedDescriptionKey: String(body.prefix(200))])
        }
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let candidates = json?["candidates"] as? [[String: Any]]
        let content = candidates?.first?["content"] as? [String: Any]
        let parts = content?["parts"] as? [[String: Any]]
        let text = parts?.compactMap { $0["text"] as? String }.joined() ?? ""
        return text.isEmpty ? "（Gemini 沒有回覆文字）" : text
    }
}

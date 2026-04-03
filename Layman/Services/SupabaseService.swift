import Foundation
import Combine

class SupabaseService: ObservableObject {
    @Published var isLoading = false
    @Published var error: Error?
    
    private let baseUrl = Config.supabaseUrl
    private let apiKey = Config.supabaseKey
    
    func saveArticle(article: Article, userId: String) async -> Bool {
        guard !baseUrl.isEmpty && !apiKey.isEmpty else { return false }
        
        let urlString = "\(baseUrl)/rest/v1/saved_articles"
        guard let url = URL(string: urlString) else { return false }
        
        let body: [String: Any] = [
            "user_id": userId,
            "article_id": article.id,
            "title": article.title,
            "image_url": article.imageUrl ?? "",
            "source_url": article.sourceUrl,
            "category": article.category,
            "saved_at": ISO8601DateFormatter().string(from: Date())
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue(apiKey, forHTTPHeaderField: "apikey")
        request.addValue("return=minimal", forHTTPHeaderField: "Prefer")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                return true
            }
        } catch {
            print("Supabase Error: \(error)")
        }
        
        return false
    }
}

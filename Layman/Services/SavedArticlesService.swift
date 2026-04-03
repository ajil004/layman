import Foundation
import Combine

class SavedArticlesService: ObservableObject {
    @Published var savedArticles: [Article] = []
    private let supabaseService = SupabaseService()
    
    static let shared = SavedArticlesService()
    
    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        loadFromDisk(userId: nil)
    }
    
    private func storageKey(for userId: String?) -> String {
        "saved_articles_" + (userId?.isEmpty == false ? userId! : "local")
    }
    
    private func loadFromDisk(userId: String?) {
        let key = storageKey(for: userId)
        guard let data = defaults.data(forKey: key) else {
            savedArticles = []
            return
        }
        do {
            savedArticles = try decoder.decode([Article].self, from: data)
        } catch {
            print("Failed to decode saved articles: \(error)")
            savedArticles = []
        }
    }
    
    private func persistToDisk(userId: String?) {
        let key = storageKey(for: userId)
        do {
            let data = try encoder.encode(savedArticles)
            defaults.set(data, forKey: key)
        } catch {
            print("Failed to encode saved articles: \(error)")
        }
    }
    
    func isSaved(_ article: Article) -> Bool {
        savedArticles.contains(where: { $0.id == article.id })
    }
    
    func toggleSave(_ article: Article, userId: String?) {
        if let index = savedArticles.firstIndex(where: { $0.id == article.id }) {
            savedArticles.remove(at: index)
            persistToDisk(userId: userId)
            // Optional: delete from Supabase if you implement it later
        } else {
            savedArticles.append(article)
            persistToDisk(userId: userId)
            
            if let userId = userId {
                Task {
                    let success = await supabaseService.saveArticle(article: article, userId: userId)
                    if !success {
                        print("Failed to save to Supabase")
                    }
                }
            }
        }
    }
    
    func fetchSavedArticles(userId: String?) async {
        // Load from local persistence so saved posts persist across launches.
        await MainActor.run {
            self.loadFromDisk(userId: userId)
        }
    }
}

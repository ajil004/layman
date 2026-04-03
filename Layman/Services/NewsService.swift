import Foundation
import Combine
@MainActor
class NewsService: ObservableObject {
    @Published var articles: [Article] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    static let shared = NewsService()
    
    private let apiKey = Config.newsDataApiKey
    private let baseUrl = "https://newsdata.io/api/1/latest"
    
    private init() {}
    
    func fetchLatestNews() async {
        if apiKey.isEmpty {
            loadMockArticles()
            return
        }
        
        self.isLoading = true
        
        let urlString = "\(baseUrl)?apikey=\(apiKey)&q=business%20tech%20startups&language=en"
        guard let url = URL(string: urlString) else { 
            loadMockArticles()
            return 
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(NewsResponse.self, from: data)
            
            if response.results.isEmpty {
                self.loadMockArticles()
            } else {
                self.articles = response.results.map { result in
                    Article(
                        id: result.article_id,
                        title: result.title,
                        description: result.description ?? "No description available.",
                        content: result.content ?? result.description ?? "",
                        imageUrl: result.image_url,
                        sourceUrl: result.link,
                        author: result.creator?.joined(separator: ", "),
                        publishedAt: self.parseDate(result.pubDate),
                        category: result.category?.first ?? "General"
                    )
                }
            }
            self.isLoading = false
        } catch {
            print("News fetch error: \(error)")
            loadMockArticles()
        }
    }
    
    private func loadMockArticles() {
        self.isLoading = true
        // Provide some realistic mock data as fallback
        let mockArticles = [
            Article(
                id: "1",
                title: "This AI startup just raised $40M to build faster chips for ChatGPT",
                description: "Inside the race to build hardware that can keep up with the explosive growth of AI models like GPT-4.",
                content: "A Silicon Valley startup named 'FastSilicon' has secured $40 million in Series B funding to accelerate development of its custom AI inference chips. The company claims its hardware can run large language models 10x more efficiently than current industry standards.",
                imageUrl: "https://images.unsplash.com/photo-1677442136019-21780ecad995?auto=format&fit=crop&q=80&w=800",
                sourceUrl: "https://example.com/ai-chips",
                author: "Tech Insider",
                publishedAt: Date(),
                category: "Tech"
            ),
            Article(
                id: "2",
                title: "Inside Y Combinator: Where Big Tech Gets Its Start",
                description: "How the world's most famous startup accelerator continues to dominate the industry.",
                content: "Y Combinator has launched some of the biggest names in tech, from Airbnb to Stripe. Today, it's shifting its focus heavily towards AI-driven startups as it enters its latest batch.",
                imageUrl: "https://images.unsplash.com/photo-1559136555-9303baea8ebd?auto=format&fit=crop&q=80&w=800",
                sourceUrl: "https://example.com/yc-story",
                author: "Startup News",
                publishedAt: Date().addingTimeInterval(-3600),
                category: "Startups"
            ),
            Article(
                id: "3",
                title: "Apple's First Foldable iPhone is Rumored to Come Out in 2026",
                description: "Supply chain leaks suggest Apple is finally ready to join the foldable smartphone market.",
                content: "Rumors from the supply chain in East Asia indicate that Apple has finalized a design for a flip-style foldable iPhone. While the project has been in R&D for years, sources say 2026 is the current target year for release.",
                imageUrl: "https://images.unsplash.com/photo-1510557880182-3d4d3cba3f9e?auto=format&fit=crop&q=80&w=800",
                sourceUrl: "https://example.com/foldable-iphone",
                author: "Gadget Daily",
                publishedAt: Date().addingTimeInterval(-7200),
                category: "Tech"
            ),
            Article(
                id: "4",
                title: "Joby Aviation Partners With Delta and Uber to Create Air Taxis",
                description: "The dream of flying cars is getting closer as regulatory hurdles begin to clear.",
                content: "Joby Aviation is working with major transportation partners to build an aerial ride-sharing network. Delta Air Lines will integrate Joby flights into its booking system for airport transfers.",
                imageUrl: "https://images.unsplash.com/photo-1524850011238-e3d235c7d4c9?auto=format&fit=crop&q=80&w=800",
                sourceUrl: "https://example.com/air-taxis",
                author: "Future Move",
                publishedAt: Date().addingTimeInterval(-10800),
                category: "Business"
            ),
            Article(
                id: "5",
                title: "Former OpenAI CTO Launches Thinking Machines Lab",
                description: "A new research lab aims to bridge the gap between human reasoning and AI.",
                content: "Mira Murati has announced the launch of 'Thinking Machines', a lab focused on developing safe and highly capable reasoning models that can assist in complex scientific discovery.",
                imageUrl: "https://images.unsplash.com/photo-1507146426996-ef05306b995a?auto=format&fit=crop&q=80&w=800",
                sourceUrl: "https://example.com/openai-cto",
                author: "AI Trends",
                publishedAt: Date().addingTimeInterval(-14400),
                category: "Tech"
            )
        ]
        self.articles = mockArticles
        self.isLoading = false
    }
    
    private func parseDate(_ dateString: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.date(from: dateString) ?? Date()
    }
}

struct NewsResponse: Codable {
    let status: String
    let totalResults: Int
    let results: [NewsResult]
}

struct NewsResult: Codable {
    let article_id: String
    let title: String
    let link: String
    let creator: [String]?
    let description: String?
    let content: String?
    let pubDate: String
    let image_url: String?
    let category: [String]?
}

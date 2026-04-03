import Foundation

struct Article: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let content: String
    let imageUrl: String?
    let sourceUrl: String
    let author: String?
    let publishedAt: Date
    let category: String
    
    static func == (lhs: Article, rhs: Article) -> Bool {
        lhs.id == rhs.id
    }
    
    var summaryCards: [String] {
        // Split content into 3 cards, 2 sentences each
        // For now, mocking with substrings or dummy text
        [
            "\(description) This is the first part of the summary in layman's terms.",
            "The second part explains the core impact and why it matters to you.",
            "Finally, here's what to watch for in the future as things develop."
        ]
    }
}

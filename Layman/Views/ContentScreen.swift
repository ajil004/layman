import SwiftUI
internal import Auth

struct ContentScreen: View {
    let article: Article
    @State private var currentCard = 0
    @StateObject private var savedService = SavedArticlesService.shared
    @State private var showChat = false
    @State private var showSafari = false
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // Header Bar
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textDark)
                }
                
                Spacer()
                
                HStack(spacing: 20) {
                    Button(action: { showSafari = true }) {
                        Image(systemName: "link")
                            .font(.system(size: 20, weight: .bold))
                    }
                    
                    Button(action: { 
                        savedService.toggleSave(article, userId: authManager.user?.id.uuidString)
                    }) {
                        Image(systemName: savedService.isSaved(article) ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(savedService.isSaved(article) ? Theme.primaryOrange : Theme.textDark)
                    }
                    
                    Button(action: { /* Share */ }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 20, weight: .bold))
                    }
                }
                .foregroundStyle(Theme.textDark)
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    // Headline
                    Text(article.title)
                        .font(Theme.Fonts.headlineFont(size: 20))
                        .foregroundStyle(Theme.textDark)
                        .lineLimit(2)
                        .padding(.horizontal)
                        .padding(.top, 30)
                    
                    // Photo
                    AsyncImage(url: URL(string: article.imageUrl ?? "")) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle().fill(Color.gray.opacity(0.2))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 250)
                    .clipped()
                    .cornerRadius(20)
                    .padding(.horizontal)
                    
                    // Summary Cards
                    TabView(selection: $currentCard) {
                        ForEach(0..<3) { index in
                            VStack(alignment: .leading, spacing: 15) {
                                Text(article.summaryCards[index])
                                    .font(Theme.Fonts.bodyFont(size: 18))
                                    .foregroundStyle(Theme.textDark)
                                    .lineLimit(6)
                                    .multilineTextAlignment(.leading)
                                
                                Spacer()
                            }
                            .padding(30)
                            .frame(maxWidth: .infinity)
                            .frame(height: 240)
                            .background(Theme.cardBackground)
                            .cornerRadius(24)
                            .padding(.horizontal)
                            .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .frame(height: 240)
                    
                    // Page Indicator
                    HStack(spacing: 8) {
                        Spacer()
                        ForEach(0..<3) { index in
                            Circle()
                                .fill(currentCard == index ? Theme.primaryOrange : Color.gray.opacity(0.3))
                                .frame(width: 8, height: 8)
                        }
                        Spacer()
                    }
                    
                    // Space so content isn't hidden by the fixed bottom button + tab bar.
                    Spacer(minLength: 140)
                }
            }
            
            // Ask Layman Button
            Button(action: { showChat.toggle() }) {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Ask Layman")
                        .font(Theme.Fonts.headlineFont(size: 18))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(Theme.primaryOrange)
                .foregroundStyle(.white)
                .cornerRadius(30)
                .padding(.horizontal, 30)
                // Keep above the custom tab bar in `MainScreen`.
                .padding(.bottom, 110)
            }
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .sheet(isPresented: $showChat) {
            ChatScreen(article: article)
        }
        .sheet(isPresented: $showSafari) {
            if let url = URL(string: article.sourceUrl) {
                SafariView(url: url)
                    .ignoresSafeArea()
            } else {
                Text("Invalid URL")
                    .font(Theme.Fonts.bodyFont(size: 16))
                    .foregroundStyle(Theme.textLight)
                    .padding()
            }
        }
    }
}

#Preview {
    ContentScreen(article: Article(
        id: "1",
        title: "This AI startup just raised $40M to build faster chips for ChatGPT",
        description: "Inside the race to build hardware that can keep up with the explosive growth of AI models like GPT-4.",
        content: "Detailed content here...",
        imageUrl: "https://picsum.photos/seed/ai/400/300",
        sourceUrl: "https://example.com",
        author: "John Doe",
        publishedAt: Date(),
        category: "Tech"
    ))
}

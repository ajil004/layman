import SwiftUI

struct HomeScreen: View {
    @StateObject private var newsService = NewsService.shared
    @State private var searchText = ""
    @State private var showSearch = false
    @State private var showAll = false
    private var isSearching: Bool {
        showSearch && !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var filteredArticles: [Article] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return newsService.articles }
        return newsService.articles.filter { article in
            article.title.lowercased().contains(query) ||
            article.description.lowercased().contains(query) ||
            article.category.lowercased().contains(query)
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.cardBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header Bar
                    HStack {
                        Text("Layman")
                            .font(Theme.Fonts.logoFont(size: 28))
                            .foregroundStyle(Theme.textDark)
                        
                        Spacer()
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
                                showSearch.toggle()
                                if !showSearch { searchText = "" }
                            }
                        }) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Theme.textDark)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 10)
                    
                    if showSearch {
                        HStack(spacing: 12) {
                            HStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundStyle(Theme.textLight)
                                
                                TextField("Search articles...", text: $searchText)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                
                                if !searchText.isEmpty {
                                    Button(action: { searchText = "" }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(Theme.textLight.opacity(0.6))
                                    }
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .cornerRadius(14)
                            .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 6)
                            
                            Button("Cancel") {
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
                                    showSearch = false
                                    searchText = ""
                                }
                            }
                            .font(Theme.Fonts.bodyFont(size: 14))
                            .foregroundStyle(Theme.primaryOrange)
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 12)
                    }
                    
                    if newsService.isLoading && newsService.articles.isEmpty {
                        Spacer()
                        ProgressView()
                            .tint(Theme.primaryOrange)
                            .scaleEffect(1.5)
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 30) {
                                if isSearching {
                                    VStack(alignment: .leading, spacing: 16) {
                                        Text("Results")
                                            .font(Theme.Fonts.headlineFont(size: 22))
                                            .foregroundStyle(Theme.textDark)
                                            .padding(.horizontal, 24)
                                        
                                        if filteredArticles.isEmpty {
                                            VStack(spacing: 10) {
                                                Text("No matches found")
                                                    .font(Theme.Fonts.headlineFont(size: 16))
                                                    .foregroundStyle(Theme.textLight)
                                                Text("Try a different keyword.")
                                                    .font(Theme.Fonts.bodyFont(size: 14))
                                                    .foregroundStyle(Theme.textLight)
                                            }
                                            .frame(maxWidth: .infinity)
                                            .padding(.top, 40)
                                        } else {
                                            VStack(spacing: 16) {
                                                ForEach(filteredArticles) { article in
                                                    NavigationLink(destination: ContentScreen(article: article)) {
                                                        ArticleRow(article: article)
                                                    }
                                                }
                                            }
                                            .padding(.horizontal, 24)
                                        }
                                    }
                                    .padding(.top, 10)
                                    .padding(.bottom, 100)
                                } else {
                                // Featured Articles Section
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Featured")
                                        .font(Theme.Fonts.headlineFont(size: 22))
                                        .foregroundStyle(Theme.textDark)
                                        .padding(.horizontal, 24)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 16) {
                                            ForEach(newsService.articles.prefix(5)) { article in
                                                NavigationLink(destination: ContentScreen(article: article)) {
                                                    FeaturedCard(article: article)
                                                }
                                            }
                                        }
                                        .padding(.horizontal, 24)
                                    }
                                }
                                .padding(.top, 10)
                                
                                // Today's Picks Section
                                VStack(alignment: .leading, spacing: 16) {
                                    HStack(alignment: .lastTextBaseline) {
                                        Text("Today's Picks")
                                            .font(Theme.Fonts.headlineFont(size: 22))
                                            .foregroundStyle(Theme.textDark)
                                        
                                        Spacer()
                                        
                                        Button(showAll ? "Show Less" : "View All") {
                                            withAnimation {
                                                showAll.toggle()
                                            }
                                        }
                                        .font(Theme.Fonts.bodyFont(size: 14))
                                        .foregroundStyle(Theme.primaryOrange)
                                    }
                                    .padding(.horizontal, 24)
                                    
                                    VStack(spacing: 16) {
//                                        ForEach(newsService.articles.dropFirst(5)) { article in
                                        ForEach(showAll ? newsService.articles : Array(newsService.articles.dropFirst(5).prefix(5))) { article in
                                            NavigationLink(destination: ContentScreen(article: article)) {
                                                ArticleRow(article: article)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 24)
                                }
                                .padding(.bottom, 100) // Space for tab bar
                                }
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct FeaturedCard: View {
    let article: Article
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: URL(string: article.imageUrl ?? "")) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle().fill(Color.gray.opacity(0.2))
            }
            .frame(width: 320, height: 200)
            .clipped()
            .cornerRadius(20)
            
            // Gradient Overlay
            LinearGradient(
                gradient: Gradient(colors: [.clear, .black.opacity(0.8)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: 320, height: 200)
            .cornerRadius(20)
            
            Text(article.title)
                .font(Theme.Fonts.headlineFont(size: 18))
                .foregroundStyle(.white)
                .padding()
                .lineLimit(2)
        }
        .frame(width: 320, height: 200)
    }
}

struct ArticleRow: View {
    let article: Article
    
    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: URL(string: article.imageUrl ?? "")) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                ZStack {
                    Color.gray.opacity(0.1)
                    Image(systemName: "photo")
                        .foregroundStyle(Color.gray.opacity(0.3))
                }
            }
            .frame(width: 80, height: 80)
            .clipped()
            .cornerRadius(16)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(article.title)
                    .font(Theme.Fonts.headlineFont(size: 16))
                    .foregroundStyle(Theme.textDark)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                HStack {
                    Text(article.category)
                        .font(Theme.Fonts.bodyFont(size: 12))
                        .foregroundStyle(Theme.primaryOrange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Theme.primaryOrange.opacity(0.1))
                        .cornerRadius(6)
                    
                    Text("• 5 min read")
                        .font(Theme.Fonts.bodyFont(size: 12))
                        .foregroundStyle(Theme.textLight)
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    HomeScreen()
}

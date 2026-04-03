import SwiftUI
internal import Auth

struct SavedScreen: View {
    @StateObject private var savedService = SavedArticlesService.shared
    @State private var searchText = ""
    @State private var showSearch = false
    @EnvironmentObject var authManager: AuthManager
    
    private var isSearching: Bool {
        showSearch && !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var filteredArticles: [Article] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return savedService.savedArticles }
        return savedService.savedArticles.filter { article in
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
                    // Header
                    HStack {
                        Text("Saved")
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
                    .padding(.bottom, 20)
                    
                    if showSearch {
                        HStack(spacing: 12) {
                            HStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundStyle(Theme.textLight)
                                
                                TextField("Search saved...", text: $searchText)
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
                    
                    if savedService.savedArticles.isEmpty {
                        VStack(spacing: 20) {
                            Spacer()
                            Image(systemName: "bookmark.slash")
                                .font(.system(size: 60))
                                .foregroundStyle(Theme.textLight.opacity(0.3))
                            
                            Text("No saved articles yet")
                                .font(Theme.Fonts.headlineFont(size: 18))
                                .foregroundStyle(Theme.textLight)
                            
                            Text("Articles you bookmark will appear here.")
                                .font(Theme.Fonts.bodyFont(size: 14))
                                .foregroundStyle(Theme.textLight)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                            Spacer()
                        }
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 16) {
                                ForEach(isSearching ? filteredArticles : savedService.savedArticles) { article in
                                    NavigationLink(destination: ContentScreen(article: article)) {
                                        ArticleRow(article: article)
                                    }
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.bottom, 100) // Space for tab bar
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .task {
                await savedService.fetchSavedArticles(userId: authManager.user?.id.uuidString)
            }
        }
    }
}

#Preview {
    SavedScreen()
}

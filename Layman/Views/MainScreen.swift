import SwiftUI

struct MainScreen: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                if selectedTab == 0 {
                    HomeScreen()
                } else if selectedTab == 1 {
                    SavedScreen()
                } else {
                    ProfileScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Tab Bar
            HStack {
                TabButton(icon: "house.fill", label: "Home", isSelected: selectedTab == 0) {
                    selectedTab = 0
                }
                
                Spacer()
                
                TabButton(icon: "bookmark.fill", label: "Saved", isSelected: selectedTab == 1) {
                    selectedTab = 1
                }
                
                Spacer()
                
                TabButton(icon: "person.fill", label: "Profile", isSelected: selectedTab == 2) {
                    selectedTab = 2
                }
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 15)
            .background(
                Capsule()
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
            )
            .padding(.horizontal, 30)
            .padding(.bottom, 8)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .task {
            await NewsService.shared.fetchLatestNews()
        }
    }
}

struct TabButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .bold : .medium))
                Text(label)
                    .font(Theme.Fonts.bodyFont(size: 10))
            }
            .foregroundStyle(isSelected ? Theme.primaryOrange : Theme.textDark.opacity(0.6))
            .frame(width: 50)
        }
    }
}

#Preview {
    MainScreen()
        .environmentObject(AuthManager())
}

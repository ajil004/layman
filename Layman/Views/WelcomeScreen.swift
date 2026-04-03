import SwiftUI

struct WelcomeScreen: View {
    @State private var offset: CGFloat = 0
    @State private var isSwiping = false
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        ZStack {
            // Background Gradient
            Theme.peachBackground
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Logo
                Text("Layman")
                    .font(Theme.Fonts.logoFont(size: 48))
                    .foregroundStyle(Theme.textDark)
                
                // Slogan
                (Text("Business, tech & startups ")
                    .foregroundStyle(Theme.textDark) +
                 Text("made simple")
                    .foregroundStyle(Theme.primaryOrange))
                    .font(Theme.Fonts.headlineFont(size: 24))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                // Swipe to get started
                ZStack {
                    Capsule()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 300, height: 60)
                    
                    Text("Swipe to get started")
                        .font(Theme.Fonts.bodyFont(size: 16))
                        .foregroundStyle(Theme.textDark)
                    
                    HStack {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 50, height: 50)
                            
                            Image(systemName: "chevron.right.2")
                                .foregroundStyle(Theme.primaryOrange)
                                .font(.system(size: 20, weight: .bold))
                        }
                        .offset(x: offset)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    if value.translation.width > 0 && value.translation.width < 240 {
                                        offset = value.translation.width
                                    }
                                }
                                .onEnded { value in
                                    if value.translation.width > 150 {
                                        withAnimation(.spring()) {
                                            offset = 240
                                            authManager.navigateToAuth()
                                        }
                                    } else {
                                        withAnimation(.spring()) {
                                            offset = 0
                                        }
                                    }
                                }
                        )
                        Spacer()
                    }
                    .padding(.horizontal, 5)
                }
                .frame(width: 300)
                .padding(.bottom, 50)
            }
        }
    }
}

#Preview {
    WelcomeScreen()
        .environmentObject(AuthManager())
}

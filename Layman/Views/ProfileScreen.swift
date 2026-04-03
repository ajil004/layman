import SwiftUI
internal import Auth

struct ProfileScreen: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showSignOutConfirm = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.cardBackground.ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Text("Profile")
                            .font(Theme.Fonts.logoFont(size: 28))
                            .foregroundStyle(Theme.textDark)
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // User Info Card
                    VStack(spacing: 15) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(Theme.primaryOrange)
                        
                        VStack(spacing: 5) {
                            Text(authManager.user?.userMetadata["full_name"] as? String ?? "Layman User")
                                .font(Theme.Fonts.headlineFont(size: 20))
                                .foregroundStyle(Theme.textDark)
                            
                            Text(authManager.user?.email ?? "Not logged in")
                                .font(Theme.Fonts.bodyFont(size: 14))
                                .foregroundStyle(Theme.textLight)
                        }
                    }
                    .padding(.vertical, 30)
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .cornerRadius(24)
                    .padding(.horizontal, 24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
                    
                    // Settings List
                    VStack(spacing: 0) {
                        ProfileRow(icon: "questionmark.circle", title: "Help & Support")
                        Divider().padding(.horizontal, 24)
                        ProfileRow(icon: "doc.text", title: "Terms of Service")
                    }
                    .background(Color.white)
                    .cornerRadius(24)
                    .padding(.horizontal, 24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
                    
                    // Sign Out Button
                    Button(action: { showSignOutConfirm = true }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Sign Out")
                                .font(Theme.Fonts.headlineFont(size: 18))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(Color.red.opacity(0.05))
                        .foregroundStyle(.red)
                        .cornerRadius(20)
                        .padding(.horizontal, 24)
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
            .alert("Sign out?", isPresented: $showSignOutConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Sign Out", role: .destructive) {
                    authManager.signOut()
                }
            } message: {
                Text("You’ll need to log in again to access your account.")
            }
        }
    }
}

struct ProfileRow: View {
    let icon: String
    let title: String
    var isToggle: Bool = false
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(Theme.textDark)
                .frame(width: 30)
            
            Text(title)
                .font(Theme.Fonts.bodyFont(size: 16))
                .foregroundStyle(Theme.textDark)
            
            Spacer()
            
            if isToggle {
                Toggle("", isOn: $isOn)
                    .tint(Theme.primaryOrange)
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textLight.opacity(0.3))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
    }
}

extension ProfileRow {
    // Convenience init for non-toggle rows
    init(icon: String, title: String) {
        self.icon = icon
        self.title = title
        self.isToggle = false
        self._isOn = .constant(false)
    }
}

#Preview {
    ProfileScreen()
        .environmentObject(AuthManager())
}

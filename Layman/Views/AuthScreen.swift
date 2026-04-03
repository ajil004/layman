import SwiftUI

struct AuthScreen: View {
    @State private var email = ""
    @State private var password = ""
    @State private var isLogin = true
    @State private var isLoading = false
    @State private var errorMessage = ""
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        ZStack {
            Theme.peachBackground
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Header
                VStack(spacing: 10) {
                    Text(isLogin ? "Welcome Back" : "Create Account")
                        .font(Theme.Fonts.headlineFont(size: 32))
                        .foregroundStyle(Theme.textDark)
                    
                    Text(isLogin ? "Sign in to continue" : "Join the Layman community")
                        .font(Theme.Fonts.bodyFont(size: 16))
                        .foregroundStyle(Theme.textLight)
                }
                .padding(.top, 60)
                
                // Form
                VStack(spacing: 20) {
                    TextField("Email", text: $email)
                        .padding()
                        .background(Theme.cardBackground)
                        .cornerRadius(12)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    
                    SecureField("Password", text: $password)
                        .padding()
                        .background(Theme.cardBackground)
                        .cornerRadius(12)
                    
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                    
                    Button(action: handleAuth) {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text(isLogin ? "Login" : "Sign Up")
                                .font(Theme.Fonts.headlineFont(size: 18))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 55)
                    .background(Theme.primaryOrange)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 30)
                
                // Toggle Login/Signup
                Button(action: { withAnimation { isLogin.toggle() } }) {
                    HStack {
                        Text(isLogin ? "Don't have an account?" : "Already have an account?")
                            .font(Theme.Fonts.bodyFont(size: 14))
                            .foregroundStyle(Theme.textLight)
                        
                        Text(isLogin ? "Sign Up" : "Login")
                            .font(Theme.Fonts.headlineFont(size: 14))
                            .foregroundStyle(Theme.primaryOrange)
                    }
                }
                
                Spacer()
            }
        }
    }
    
    func handleAuth() {
        isLoading = true
        errorMessage = ""
        
        Task {
            let outcome: AuthOutcome = isLogin
                ? await authManager.signIn(email: email, password: password)
                : await authManager.signUp(email: email, password: password)

            await MainActor.run {
                isLoading = false
                switch outcome {
                case .success:
                    errorMessage = ""
                case .needsEmailConfirmation:
                    errorMessage = "Account created. Check your email to confirm, then log in."
                    isLogin = true
                case .failure(let message):
                    errorMessage = message
                }
            }
        }
    }
}

#Preview {
    AuthScreen()
        .environmentObject(AuthManager())
}

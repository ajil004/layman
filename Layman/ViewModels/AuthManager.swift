import SwiftUI
import Combine
import Supabase

enum NavigationState {
    case welcome
    case auth
    case main
}

enum AuthOutcome: Equatable {
    case success
    case needsEmailConfirmation
    case failure(message: String)
}

@MainActor
class AuthManager: ObservableObject {
    @Published var state: NavigationState = .welcome
    @Published var user: User?
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    
    private let supabase: SupabaseClient?
    
    init() {
        let urlString = Config.supabaseUrl
        let key = Config.supabaseKey
        if let url = URL(string: urlString), !key.isEmpty {
            self.supabase = SupabaseClient(supabaseURL: url, supabaseKey: key)
        } else {
            self.supabase = nil
        }
        
        Task {
            guard let supabase else { return }
            for await state in await supabase.auth.authStateChanges {
                if let user = state.session?.user {
                    self.user = user
                    self.state = .main
                } else {
                    self.user = nil
                    if self.state == .main {
                        self.state = .welcome
                    }
                }
            }
        }
    }
    
    func navigateToAuth() {
        withAnimation {
            state = .auth
        }
    }
    
    func signUp(email: String, password: String) async -> AuthOutcome {
        guard let supabase else {
            return .failure(message: "Supabase is not configured. Set SUPABASE_ANON_KEY (and optionally SUPABASE_URL).")
        }
        do {
            let response = try await supabase.auth.signUp(
                email: email,
                password: password,
                redirectTo: URL(string: "layman://auth-callback")
            )
            // If email confirmation is enabled, Supabase may return a user but no session.
            if response.session == nil {
                return .needsEmailConfirmation
            }
            return .success
        } catch {
            let raw = String(describing: error)
            print("Sign up error: \(raw)")
            
            let lower = raw.lowercased()
            if lower.contains("user already registered") || lower.contains("already registered") || lower.contains("email already") {
                return .failure(message: "This email is already registered. Please log in instead.")
            }
            if lower.contains("signup is disabled") || lower.contains("signups not allowed") {
                return .failure(message: "Sign ups are disabled for this Supabase project.")
            }
            if lower.contains("rate limit") || lower.contains("too many requests") {
                return .failure(message: "Too many attempts. Please wait a bit and try again.")
            }
            
            // Fall back to showing the underlying error string (better than a generic message during dev).
            return .failure(message: raw)
        }
    }
    
    func signIn(email: String, password: String) async -> AuthOutcome {
        guard let supabase else {
            return .failure(message: "Supabase is not configured. Set SUPABASE_ANON_KEY (and optionally SUPABASE_URL).")
        }
        do {
            _ = try await supabase.auth.signIn(email: email, password: password)
            return .success
        } catch {
            let raw = String(describing: error)
            print("Sign in error: \(raw)")
            
            let lower = raw.lowercased()
            if lower.contains("email not confirmed") || lower.contains("email_not_confirmed") {
                return .failure(message: "Email not confirmed yet. Please confirm from your inbox and try again.")
            }
            
            return .failure(message: "Invalid email or password. Please try again.")
        }
    }
    
    func signOut() {
        Task {
            try? await supabase?.auth.signOut()
            withAnimation {
                state = .welcome
            }
        }
    }
    
    /// Handles links from Supabase emails (confirm signup, magic link, reset password, OAuth).
    func handleDeepLink(_ url: URL) {
        supabase?.auth.handle(url)
    }
}

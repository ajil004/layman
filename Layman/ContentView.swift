//
//  ContentView.swift
//  Layman
//
//  Created by AJIL A on 01/04/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authManager = AuthManager()
    
    var body: some View {
        Group {
            switch authManager.state {
            case .welcome:
                WelcomeScreen()
            case .auth:
                AuthScreen()
            case .main:
                MainScreen()
            }
        }
        .environmentObject(authManager)
       
        .transition(.opacity)
//        .onOpenURL { url in
//            authManager.handleDeepLink(url)
        }
    }
//}

#Preview {
    ContentView()
}

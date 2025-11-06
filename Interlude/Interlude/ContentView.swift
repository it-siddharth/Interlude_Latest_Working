//
//  ContentView.swift
//  Interlude
//
//  Created by Siddharth on 04/11/25.
//

//
//  ContentView.swift
//  Interlude
//
//  Created on 2025-11-03
//  Main entry presenting MeshGradientView full screen
//

import SwiftUI

struct ContentView: View {
    @State private var onboardingManager = OnboardingManager.shared
    @State private var firebaseManager = FirebaseManager.shared
    @State private var showOnboarding = false
    
    var body: some View {
        HomeView()
            .ignoresSafeArea()
            .fullScreenCover(isPresented: $showOnboarding) {
                OnboardingView()
            }
            .onAppear {
                print("📱 ContentView appeared")
                print("📝 Onboarding completed: \(onboardingManager.hasCompletedOnboarding)")
                print("📝 Username: '\(onboardingManager.username)'")
                print("🔐 Firebase authenticated: \(firebaseManager.isAuthenticated)")
                
                // Show onboarding if not completed
                if !onboardingManager.hasCompletedOnboarding {
                    print("🎬 Showing onboarding")
                    showOnboarding = true
                } else {
                    print("✅ Onboarding already completed")
                    // Already onboarded - authenticate with Firebase
                    if !firebaseManager.isAuthenticated {
                        let username = onboardingManager.username.isEmpty ? "Anonymous" : onboardingManager.username
                        print("🔑 Attempting Firebase auth with username: '\(username)'")
                        firebaseManager.authenticateAnonymously(username: username) { result in
                            switch result {
                            case .success(let userId):
                                print("✅ Firebase authenticated on launch: \(userId)")
                            case .failure(let error):
                                print("❌ Firebase authentication failed: \(error.localizedDescription)")
                            }
                        }
                    } else {
                        print("ℹ️ Already authenticated, skipping")
                    }
                }
            }
    }
}

#Preview {
    ContentView()
}

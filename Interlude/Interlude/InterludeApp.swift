//
//  InterludeApp.swift
//  Interlude
//
//  Created by Siddharth on 04/11/25.
//

import SwiftUI
import FirebaseCore

@main
struct InterludeApp: App {
    
    init() {
        // Configure Firebase
        FirebaseApp.configure()
        print("🔥 Firebase configured")
        
        // Authenticate immediately if onboarding was completed
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let onboardingManager = OnboardingManager.shared
            let firebaseManager = FirebaseManager.shared
            
            print("🔍 Checking authentication status...")
            print("  - Onboarding completed: \(onboardingManager.hasCompletedOnboarding)")
            print("  - Firebase authenticated: \(firebaseManager.isAuthenticated)")
            print("  - Username: '\(onboardingManager.username)'")
            
            if onboardingManager.hasCompletedOnboarding && !firebaseManager.isAuthenticated {
                let username = onboardingManager.username.isEmpty ? "Anonymous" : onboardingManager.username
                print("🔑 Authenticating with username: '\(username)'")
                
                firebaseManager.authenticateAnonymously(username: username) { result in
                    switch result {
                    case .success(let userId):
                        print("✅ Firebase authenticated in App init: \(userId)")
                    case .failure(let error):
                        print("❌ Firebase authentication failed in App init: \(error.localizedDescription)")
                    }
                }
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

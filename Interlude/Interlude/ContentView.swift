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
    @State private var hasCompletedOnboarding = OnboardingManager.shared.hasCompletedOnboarding
    
    var body: some View {
        ZStack {
            if hasCompletedOnboarding {
                HomeView()
                    .ignoresSafeArea()
                    .transition(.opacity)
            } else {
                OnboardingView()
                    .transition(.opacity)
                    .onDisappear {
                        hasCompletedOnboarding = OnboardingManager.shared.hasCompletedOnboarding
                    }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OnboardingCompleted"))) { _ in
            withAnimation(.easeInOut(duration: 0.6)) {
                hasCompletedOnboarding = true
            }
        }
        #if DEBUG
        // Handle onboarding reset for testing Fix 4 (fresh install flow)
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OnboardingReset"))) { _ in
            withAnimation(.easeInOut(duration: 0.6)) {
                hasCompletedOnboarding = false
            }
        }
        #endif
    }
}

#Preview {
    ContentView()
}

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
    @State private var showOnboarding = false
    
    var body: some View {
        HomeView()
            .ignoresSafeArea()
            .fullScreenCover(isPresented: $showOnboarding) {
                OnboardingView()
            }
            // MARK: - Onboarding disabled during development
            // Uncomment below to enable onboarding on first launch
            // .onAppear {
            //     if !onboardingManager.hasCompletedOnboarding {
            //         showOnboarding = true
            //     }
            // }
    }
}

#Preview {
    ContentView()
}

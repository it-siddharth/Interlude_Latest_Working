//
//  InfoSheetView.swift
//  Interlude
//
//  Info sheet displaying app information and actions
//

import SwiftUI
import StoreKit
import FirebaseAuth

struct InfoSheetView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    @Bindable var colorTheme: ColorThemeManager
    
    // App Store ID - Update this once the app is live on the App Store
    private let appStoreId = "6740544106"
    
    #if DEBUG
    @State private var showSettings = false
    @State private var showResetConfirmation = false
    @State private var showPlayground = false
    
    // For SettingsView bindings (dev only)
    @Binding var speed: CGFloat
    @Binding var intensity: CGFloat
    @Binding var scale: CGFloat
    @Binding var softness: CGFloat
    @Binding var noiseIntensity: CGFloat
    @Binding var enableTrails: Bool
    @Binding var trailSize: CGFloat
    @Binding var trailBlur: CGFloat
    @Binding var trailColorMode: Int
    @Binding var trailBaseColor: Color
    @Binding var trailSecondaryColor: Color
    #endif
    
    var body: some View {
        ZStack {
            // Background
            Color.white
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    Spacer()
                        .frame(height: 24) // Top padding
                    
                    // Sunburst icon at top
                    Image("sunburst")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.black)
                        .padding(.top, 10)
                    
                    // Header
                    Text("-WHAT IS THIS APP-")
                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                        .foregroundColor(.black)
                        .tracking(0)
                    
                    // Main heading
                    Text("We've forgotten what it means to be present without being seen. This is a reminder.")
                        .font(Font.custom("NanumMyeongjoBold", size: 28))
                        .tracking(-1.68) // -6% letter spacing
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                    
                    // Body paragraph
                    Text("This app is a personal exploration in creating digital spaces that don't demand anything from you. No profile to build. No content to create. No identity to maintain.\n\nInterlude creates a space where strangers can sense each other, intersect for a moment, and then let go. You draw light that disappears. Someone else does too. When your paths touch, you feel it. A vibration.\n\nNothing is captured. Nothing accumulates.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                        .tracking(-0.5)
                        .foregroundColor(.black.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                        .lineSpacing(4)
                    
                    // Decorative flourishes
                    HStack(spacing: 12) {
                        Image("left decor")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80)
                            .foregroundColor(.black)
                        
                        Image("right decor")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80)
                            .foregroundColor(.black)
                    }
                    
                    // Action buttons
                    VStack(spacing: 16) {
                        // Suggestion button (opens email)
                        Button(action: {
                            if let url = URL(string: "mailto:mail@itsiddharth.com") {
                                openURL(url)
                            }
                        }) {
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.black.opacity(0.9))
                                
                                HStack {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("HAVE A SUGGESTION?")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                            .foregroundColor(.white)
                                            .multilineTextAlignment(.leading)
                                        
                                        Text("I WOULD LOVE TO KNOW WHAT YOU\nTHINK ABOUT THIS PROJECT OR\nIF YOU ENCOUNTER ANY BUGS.")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 11))
                                            .foregroundColor(.white.opacity(0.8))
                                            .lineSpacing(2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 28)
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        // Like the app button (App Store rating)
                        Button(action: {
                            requestAppStoreReview()
                        }) {
                            HStack(spacing: 16) {
                                // Star icon with gray circular background
                                ZStack {
                                    Circle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: 56, height: 56)
                                    
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(.black)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("LIKE THE APP?")
                                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                        .foregroundColor(.black)
                                        .multilineTextAlignment(.leading)
                                    
                                    Text("PLS DROP A RATING.\nITS FREE.")
                                        .font(Font.custom("IBMPlexMono-Medium", size: 11))
                                        .foregroundColor(.black.opacity(0.7))
                                        .lineSpacing(2)
                                        .multilineTextAlignment(.leading)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.black)
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                            )
                        }
                        .padding(.horizontal, 30)
                        
                        #if DEBUG
                        // Settings button (dev only)
                        Button(action: {
                            showSettings = true
                        }) {
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.black.opacity(0.9))
                                
                                HStack(spacing: 16) {
                                    // Gear icon with circular background
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.2))
                                            .frame(width: 42, height: 42)
                                        
                                        Image(systemName: "gearshape.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(.white)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("SETTINGS")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                            .foregroundColor(.white)
                                            .multilineTextAlignment(.leading)
                                        
                                        Text("CUSTOMIZE YOUR\nEXPERIENCE.")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 11))
                                            .foregroundColor(.white.opacity(0.8))
                                            .lineSpacing(2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 28)
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        // Effects Playground button (dev only)
                        Button(action: {
                            showPlayground = true
                        }) {
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.purple.opacity(0.9))
                                
                                HStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.2))
                                            .frame(width: 42, height: 42)
                                        
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 18))
                                            .foregroundColor(.white)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("EFFECTS PLAYGROUND")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                            .foregroundColor(.white)
                                            .multilineTextAlignment(.leading)
                                        
                                        Text("TEST TRAIL EFFECTS\n& INTERPOLATION.")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 11))
                                            .foregroundColor(.white.opacity(0.8))
                                            .lineSpacing(2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 28)
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        // Reset Onboarding button (dev only - for testing Fix 4)
                        Button(action: {
                            showResetConfirmation = true
                        }) {
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.red.opacity(0.9))
                                
                                HStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.2))
                                            .frame(width: 42, height: 42)
                                        
                                        Image(systemName: "arrow.counterclockwise")
                                            .font(.system(size: 18))
                                            .foregroundColor(.white)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("RESET ONBOARDING")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                            .foregroundColor(.white)
                                            .multilineTextAlignment(.leading)
                                        
                                        Text("TEST FRESH INSTALL\nFLOW (FIX 4 TEST).")
                                            .font(Font.custom("IBMPlexMono-Medium", size: 11))
                                            .foregroundColor(.white.opacity(0.8))
                                            .lineSpacing(2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 28)
                            }
                        }
                        .padding(.horizontal, 30)
                        #endif
                    }
                    
                    // Footer
                    HStack(spacing: 6) {
                        Text("MADE WITH")
                            .font(Font.custom("IBMPlexMono-Medium", size: 11))
                            .foregroundColor(.black.opacity(0.6))
                        
                        Image("heart")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 12, height: 12)
                            .foregroundColor(.black.opacity(0.6))
                        
                        Text("BY")
                            .font(Font.custom("IBMPlexMono-Medium", size: 11))
                            .foregroundColor(.black.opacity(0.6))
                        
                        Link(destination: URL(string: "https://x.com/itsiddharth_")!) {
                            Text("SIDDHARTH")
                                .font(Font.custom("IBMPlexMono-Medium", size: 11))
                                .foregroundColor(.black)
                                .underline()
                        }
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
            }
        }
        #if DEBUG
        .sheet(isPresented: $showSettings) {
            SettingsView(
                colorTheme: colorTheme,
                speed: $speed,
                intensity: $intensity,
                scale: $scale,
                softness: $softness,
                noiseIntensity: $noiseIntensity,
                enableTrails: $enableTrails,
                trailSize: $trailSize,
                trailBlur: $trailBlur,
                trailColorMode: $trailColorMode,
                trailBaseColor: $trailBaseColor,
                trailSecondaryColor: $trailSecondaryColor
            )
        }
        .fullScreenCover(isPresented: $showPlayground) {
            EffectsPlaygroundView()
        }
        .alert("Reset Onboarding?", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetOnboardingAndAuth()
            }
        } message: {
            Text("This will sign out of Firebase and reset onboarding state. The app will restart to test the fresh install flow.")
        }
        #endif
    }
    
    #if DEBUG
    // MARK: - Debug Reset Function
    
    private func resetOnboardingAndAuth() {
        // 1. Reset onboarding state
        OnboardingManager.shared.resetOnboarding()
        
        // 2. Sign out of Firebase
        do {
            try Auth.auth().signOut()
            print("✅ Firebase signed out")
        } catch {
            print("❌ Firebase sign out error: \(error.localizedDescription)")
        }
        
        // 3. Clear FirebaseManager state
        FirebaseManager.shared.currentUserId = nil
        FirebaseManager.shared.isAuthenticated = false
        
        // 4. Dismiss and restart the app flow
        dismiss()
        
        // Post notification to restart app at ContentView level
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            NotificationCenter.default.post(name: NSNotification.Name("OnboardingReset"), object: nil)
        }
    }
    #endif
    
    // MARK: - App Store Review
    
    private func requestAppStoreReview() {
        // Haptic feedback so user knows button was pressed
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        // Open App Store page directly for rating
        // This works reliably on TestFlight and production
        if let url = URL(string: "https://apps.apple.com/app/id\(appStoreId)?action=write-review") {
            openURL(url)
        }
    }
}

#Preview {
    #if DEBUG
    InfoSheetView(
        colorTheme: ColorThemeManager(),
        speed: .constant(1.0),
        intensity: .constant(1.0),
        scale: .constant(1.0),
        softness: .constant(0.5),
        noiseIntensity: .constant(0.15),
        enableTrails: .constant(true),
        trailSize: .constant(60.0),
        trailBlur: .constant(15.0),
        trailColorMode: .constant(0),
        trailBaseColor: .constant(.pink),
        trailSecondaryColor: .constant(.blue)
    )
    #else
    InfoSheetView(
        colorTheme: ColorThemeManager()
    )
    #endif
}


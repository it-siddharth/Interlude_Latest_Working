//
//  InfoSheetView.swift
//  Interlude
//
//  Info sheet displaying app information and actions
//

import SwiftUI
import StoreKit

struct InfoSheetView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    @Bindable var colorTheme: ColorThemeManager
    
    // App Store ID - Update this once the app is live on the App Store
    private let appStoreId = "6740544106"
    
    #if DEBUG
    @State private var showSettings = false
    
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
                    Text("WHAT IS THIS APP")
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
                    
                    // First paragraph
                    Text("THIS APP IS AN ART PROJECT THAT EXPLORES POSSIBLE WAYS OF CONNECTION THROUGH DIGITAL AND INTERACTIVE MEDIA. I MADE IT BECAUSE I WANTED TO FEEL WHAT IT'S LIKE TO BE PRESENT WITH OTHERS WITHOUT NEEDING TO SAY ANYTHING, PROVE ANYTHING, OR LEAVE ANYTHING BEHIND.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                        .tracking(0)
                        .foregroundColor(.black.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                        .lineSpacing(4)
                    
                    // Second paragraph
                    Text("INTERLUDE CREATES A SPACE WHERE STRANGERS CAN SENSE EACH OTHER, INTERSECT FOR A MOMENT, AND THEN LET GO. NOTHING IS CAPTURED. NOTHING ACCUMULATES.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                        .tracking(0)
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
        #endif
    }
    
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


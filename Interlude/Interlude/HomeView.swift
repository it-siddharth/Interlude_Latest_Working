//
//  HomeView.swift
//  Interlude
//
//  Main home page with mesh gradient background and text overlay
//

import SwiftUI

struct HomeView: View {
    @State private var showSettings = false
    @State private var audioManager = AudioManager.shared
    @State private var colorTheme = ColorThemeManager()
    
    var body: some View {
        ZStack {
            // Background mesh gradient
            MeshGradientView(colorTheme: colorTheme, showSettings: $showSettings)
                .ignoresSafeArea()
            
            // Top CTAs
            VStack {
                HStack {
                    // Info button (left)
                    Button(action: {
                        withAnimation { showSettings.toggle() }
                    }) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(colorTheme.foregroundColor)
                            .frame(width: 48, height: 48)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    .padding(.leading, 30)
                    
                    Spacer()
                    
                    // Mute button (right)
                    Button(action: {
                        audioManager.toggleMute()
                    }) {
                        Image(systemName: audioManager.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 20))
                            .foregroundColor(colorTheme.foregroundColor)
                            .frame(width: 48, height: 48)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    .padding(.trailing, 30)
                }
                .padding(.top, 65)
                
                Spacer()
            }
            
            // Bottom text overlay
            if !showSettings {
                VStack(spacing: 15) {
                    Spacer()
                    
                    // Diamond indicator
                    DiamondShape()
                        .fill(colorTheme.foregroundColor)
                        .frame(width: 15, height: 15)
                    
                    // Main heading
                    Text("You are here.")
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                        .tracking(-2.04) // -6% letter spacing
                        .foregroundColor(colorTheme.foregroundColor)
                        .multilineTextAlignment(.center)
                    
                    // Subtitle
                    Text("WHILE WE WAIT FOR OTHERS, LET'S TAKE A DEEP BREATH.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 16, relativeTo: .caption))
                        .tracking(0) // 0% letter spacing
                        .foregroundColor(colorTheme.foregroundColor)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 233)
                    
                    Spacer()
                        .frame(height: 100) // Bottom padding
                }
                .padding(.horizontal)
                .transition(.opacity)
            }
        }
        .onAppear {
            audioManager.play()
        }
    }
}

// Diamond shape for the indicator
struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let top = CGPoint(x: rect.midX, y: rect.minY)
        let right = CGPoint(x: rect.maxX, y: rect.midY)
        let bottom = CGPoint(x: rect.midX, y: rect.maxY)
        let left = CGPoint(x: rect.minX, y: rect.midY)
        
        path.move(to: top)
        path.addLine(to: right)
        path.addLine(to: bottom)
        path.addLine(to: left)
        path.closeSubpath()
        
        return path
    }
}

#Preview {
    HomeView()
}


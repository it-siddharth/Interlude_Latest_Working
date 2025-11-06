//
//  HomeView.swift
//  Interlude
//
//  Main home page with real-time collaborative drawing
//

import SwiftUI

struct HomeView: View {
    @State private var showSettings = false
    @State private var audioManager = AudioManager.shared
    @State private var colorTheme = ColorThemeManager()
    @State private var firebaseManager = FirebaseManager.shared
    @State private var trailSync = TrailSyncManager()
    @State private var presence = UserPresenceManager()
    @State private var collisionDetector = CollisionDetector()
    
    var body: some View {
        ZStack {
            // Drawing canvas with real-time collaboration
            if firebaseManager.isAuthenticated, let userId = firebaseManager.currentUserId {
                DrawingCanvasView(
                    trailSync: trailSync,
                    presence: presence,
                    collisionDetector: collisionDetector,
                    userId: userId,
                    userColor: colorTheme.foregroundColor,
                    colorTheme: colorTheme,
                    showSettings: $showSettings
                )
                .ignoresSafeArea()
                .allowsHitTesting(!showSettings) // Disable drawing when settings are open
            } else {
                // Fallback: Show static mesh gradient while authenticating
                MeshGradientView(colorTheme: colorTheme, showSettings: $showSettings)
                    .ignoresSafeArea()
            }
            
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
                
                // Active users presence indicator
                if !showSettings && !presence.activeUsers.isEmpty {
                    Text(presence.getPresenceText())
                        .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
                        .foregroundColor(colorTheme.foregroundColor)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                        .padding(.top, 20)
                        .transition(.opacity)
                }
                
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
                    
                    // Main heading - dynamic based on presence
                    Text(presence.activeUsers.isEmpty ? "You are here." : "We are here.")
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                        .tracking(-2.04) // -6% letter spacing
                        .foregroundColor(colorTheme.foregroundColor)
                        .multilineTextAlignment(.center)
                    
                    // Subtitle - dynamic based on presence
                    Text(presence.activeUsers.isEmpty ? "WHILE WE WAIT FOR OTHERS, LET'S TAKE A DEEP BREATH." : "DRAW WHAT YOU FEEL. CONNECT WITH OTHERS.")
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
            
            // Connection status indicator
            if !firebaseManager.isConnected {
                VStack {
                    Spacer()
                    HStack {
                        Image(systemName: "wifi.slash")
                            .font(.system(size: 12))
                        Text("Reconnecting...")
                            .font(Font.custom("IBMPlexMono-Medium", size: 12, relativeTo: .caption))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.red.opacity(0.8))
                    .cornerRadius(20)
                    .padding(.bottom, 120)
                }
            }
        }
        .onAppear {
            print("🏠 HomeView appeared")
            print("🔐 Firebase authenticated: \(firebaseManager.isAuthenticated)")
            print("👤 Current user ID: \(firebaseManager.currentUserId ?? "nil")")
            
            audioManager.play()
            
            // Start observing presence if authenticated
            if let userId = firebaseManager.currentUserId {
                print("🚀 Starting trail sync and presence for user: \(userId)")
                trailSync.startBroadcasting(userId: userId)
                presence.startObserving(excludeUserId: userId)
            } else {
                print("⚠️ No user ID available, skipping trail sync setup")
            }
        }
        .onDisappear {
            presence.stopObserving()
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


//
//  HomeView.swift
//  Interlude
//
//  Main home page with real-time collaborative drawing
//

import SwiftUI

struct HomeView: View {
    @State private var showInfoSheet = false
    @State private var audioManager = AudioManager.shared
    @State private var meditativeAudio = MeditativeAudioEngine()
    @State private var colorTheme = ColorThemeManager()
    @State private var firebaseManager = FirebaseManager.shared
    @State private var trailSync = TrailSyncManager()
    @State private var presence = UserPresenceManager()
    @State private var collisionDetector = CollisionDetector()
    
    // Copy from Remote Config
    private let copy = CopyManager.shared
    
    #if DEBUG
    @State private var showSettings = false
    
    // Settings state for InfoSheetView/SettingsView (dev only)
    @State private var speed: CGFloat = 1.0
    @State private var intensity: CGFloat = 1.0
    @State private var scale: CGFloat = 1.0
    @State private var softness: CGFloat = 0.5
    @State private var noiseIntensity: CGFloat = 0.12
    @State private var enableTrails: Bool = true
    @State private var trailSize: CGFloat = 60.0
    @State private var trailBlur: CGFloat = 15.0
    @State private var trailColorMode: Int = 0
    @State private var trailBaseColor: Color = Color(red: 1.0, green: 0.3, blue: 0.8)
    @State private var trailSecondaryColor: Color = Color(red: 0.3, green: 0.8, blue: 1.0)
    #endif
    
    var body: some View {
        ZStack {
            // Drawing canvas with real-time collaboration
            if firebaseManager.isAuthenticated, let userId = firebaseManager.currentUserId {
                #if DEBUG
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
                #else
                DrawingCanvasView(
                    trailSync: trailSync,
                    presence: presence,
                    collisionDetector: collisionDetector,
                    userId: userId,
                    userColor: colorTheme.foregroundColor,
                    colorTheme: colorTheme,
                    showSettings: .constant(false)
                )
                .ignoresSafeArea()
                #endif
            } else {
                // Fallback: Show static mesh gradient while authenticating
                #if DEBUG
                MeshGradientView(colorTheme: colorTheme, showSettings: $showSettings)
                    .ignoresSafeArea()
                #else
                MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false))
                    .ignoresSafeArea()
                #endif
            }
            
            // Top CTAs
            VStack {
                HStack {
                    // Info button (left) - Liquid Glass Style
                    LiquidGlassButton(action: {
                        showInfoSheet = true
                    }) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(colorTheme.foregroundColor)
                            .frame(width: 48, height: 48)
                    }
                    .padding(.leading, 30)
                    
                    Spacer()
                    
                    // Volume button (right) - Liquid Glass Style
                    LiquidGlassButton(action: {
                        if meditativeAudio.isPlaying {
                            meditativeAudio.pause()
                        } else {
                            meditativeAudio.play()
                        }
                    }) {
                        Image(systemName: meditativeAudio.isPlaying ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 20))
                            .foregroundColor(colorTheme.foregroundColor)
                            .frame(width: 48, height: 48)
                    }
                    .padding(.trailing, 30)
                }
                .padding(.top, 65)
                
                Spacer()
            }
            
            // Main content overlay
            if !showInfoSheet {
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 120) // Top padding to position content higher
                    
                    // Main heading - dynamic based on presence
                    Text(copy.homeHeading(hasOthers: !presence.activeUsers.isEmpty))
                        .font(Font.custom("NanumMyeongjo", size: 34))
                        .tracking(-2.04) // -6% letter spacing
                        .foregroundColor(colorTheme.foregroundColor)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 15)
                    
                    // Subtitle - dynamic based on presence
                    Text(copy.homeSubtitle(hasOthers: !presence.activeUsers.isEmpty))
                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                        .tracking(0) // 0% letter spacing
                        .foregroundColor(colorTheme.foregroundColor.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 280)
                        .padding(.bottom, 15)
                    
                    // Diamond indicator
                    DiamondShape()
                        .fill(colorTheme.foregroundColor)
                        .frame(width: 15, height: 15)
                    
                    Spacer()
                    
                    // Bottom status indicator
                    Text(presence.getBottomStatusText(isConnected: firebaseManager.isConnected))
                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                        .foregroundColor(colorTheme.foregroundColor)
                        .padding(.bottom, 60)
                }
                .padding(.horizontal)
                .transition(.opacity)
            }
        }
        .sheet(isPresented: $showInfoSheet) {
            #if DEBUG
            InfoSheetView(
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
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            #else
            InfoSheetView(
                colorTheme: colorTheme
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            #endif
        }
        .onAppear {
            // Configure meditative audio for binaural meditation mode
            meditativeAudio.currentMode = .binauralMeditation
            meditativeAudio.masterVolume = 0.8 // 80% volume
            meditativeAudio.play()
            
            // Start observing presence if authenticated
            if let userId = firebaseManager.currentUserId {
                trailSync.startBroadcasting(userId: userId)
                presence.startObserving(excludeUserId: userId)
            }
        }
        .onDisappear {
            meditativeAudio.stop()
            presence.stopObserving()
            
            // Clear own trails from Firebase when leaving app
            trailSync.stopBroadcastingAndCleanup()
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

// Liquid Glass Button Style
struct LiquidGlassButton<Content: View>: View {
    let content: Content
    let action: () -> Void
    @State private var isPressed = false
    
    init(action: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.action = action
        self.content = content()
    }
    
    var body: some View {
        Button(action: action) {
            content
        }
        .buttonStyle(LiquidGlassButtonStyle(isPressed: $isPressed))
    }
}

struct LiquidGlassButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                ZStack {
                    // Base blur layer
                    Circle()
                        .fill(.ultraThinMaterial)
                    
                    // Gradient overlay for depth
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.15),
                                    Color.white.opacity(0.05)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Border glow
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(configuration.isPressed ? 0.5 : 0.3),
                                    Color.white.opacity(configuration.isPressed ? 0.3 : 0.1)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                        .shadow(
                            color: Color.white.opacity(configuration.isPressed ? 0.4 : 0.2),
                            radius: configuration.isPressed ? 8 : 4,
                            x: 0,
                            y: 0
                        )
                }
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { oldValue, newValue in
                isPressed = newValue
            }
    }
}

#Preview {
    HomeView()
}


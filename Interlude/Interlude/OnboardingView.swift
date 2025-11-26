//
//  OnboardingView.swift
//  Interlude
//
//  Onboarding flow with 9 screens
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentScreen = 0
    @State private var username = ""
    @State private var isHoldingButton = false
    @State private var holdProgress: CGFloat = 0
    @State private var headerHeight: CGFloat = 0
    @State private var topSafeAreaInset: CGFloat = 0
    @State private var screen4Blobs: [DemoBlob] = []
    @State private var screen5Blobs: [DemoBlob] = []
    
    // User-drawn trails for Screen 3 (Screen4 function)
    @State private var screen4UserTrails: [OnboardingTrailPoint] = []
    @State private var screen4LastTouchPosition: CGPoint = .zero
    @State private var screen4TrailStartTime: Date = Date()
    @State private var screen4HasStartedDrawing: Bool = false
    
    // User-drawn trails for Screen 4 (Screen5 function) with collision detection
    @State private var screen5UserTrails: [OnboardingTrailPoint] = []
    @State private var screen5LastTouchPosition: CGPoint = .zero
    @State private var screen5TrailStartTime: Date = Date()
    @State private var screen5ParticleBursts: [OnboardingParticleBurst] = []
    @State private var screen5LastCollisionTime: Date = Date.distantPast
    
    // Screen 9 blur-to-sharp animation
    @State private var screen9BlurAmount: CGFloat = 15.0
    @State private var showSettings = false
    @State private var noiseIntensity: CGFloat = 0.12
    
    private let onboardingManager = OnboardingManager.shared
    @State private var colorTheme: ColorThemeManager = {
        let theme = ColorThemeManager()
        // Warmer color palette for onboarding
        theme.colorA = Color(red: 1.0, green: 0.4, blue: 0.7)      // Warm pink/magenta
        theme.colorB = Color(red: 1.0, green: 0.6, blue: 0.45)     // Coral/peach
        theme.colorC = Color(red: 1.0, green: 0.85, blue: 0.5)     // Warm yellow
        theme.bgColor = Color(red: 1.0, green: 0.910, blue: 0.502)  // #FFE880 - Lighter yellow
        return theme
    }()
    
    var body: some View {
        ZStack {
            // Background
            if needsGradientBackground {
                MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
                    .ignoresSafeArea()
            } else {
                Color.white
                    .ignoresSafeArea()
            }
            
            // For screens with full-screen canvas (Screen4, Screen5, Screen6), render them directly
            // so their canvas can extend to the true top of the screen and content aligns consistently
            if currentScreen == 2 || currentScreen == 3 || currentScreen == 4 {
                // Full-screen content layer
                Group {
                    if currentScreen == 2 {
                        Screen4()
                    } else if currentScreen == 3 {
                        Screen5()
                    } else {
                        Screen6()
                    }
                }
                
                // Header as overlay (so canvas can draw behind it)
                VStack {
                    OnboardingHeader()
                        .padding(.top, 60)
                        .background(HeaderHeightReader())
                    Spacer()
                }
            } else {
                // Standard VStack layout for other screens
                VStack(spacing: 0) {
                    // Header with logo (most screens)
                    if currentScreen != 9 {
                        OnboardingHeader()
                            .padding(.top, 60)
                            .background(HeaderHeightReader())
                    }
                    
                    // Screen content
                    Group {
                        switch currentScreen {
                        case 0:
                            Screen1()
                        case 1:
                            Screen2()
                        case 5:
                            Screen7()
                        case 6:
                            Screen8()
                        case 7:
                            Screen9()
                        default:
                            EmptyView()
                        }
                    }
                    
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .onPreferenceChange(HeaderHeightPreferenceKey.self) { newValue in
            headerHeight = newValue
        }
        .background(TopSafeAreaReader())
        .onPreferenceChange(TopSafeAreaPreferenceKey.self) { newValue in
            topSafeAreaInset = newValue
        }
        .sheet(isPresented: $showSettings) {
            OnboardingSettingsView(
                colorTheme: colorTheme,
                noiseIntensity: $noiseIntensity
            )
        }
    }
    
    private var needsGradientBackground: Bool {
        // Gradient backgrounds for screens that require full-screen gradients
        false
    }
    
    // MARK: - Screen 1
    @ViewBuilder
    private func Screen1() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 365
            let gradientHeight = max(screenHeight - gradientStart, 0)
            let heroAspectRatio: CGFloat = 456.0 / 784.0
            let heroHeight = geometry.size.width * heroAspectRatio
            
            ZStack {
                // Base white background
                Color.white
                    .ignoresSafeArea()
                
                // Mesh gradient extending from 365px to absolute bottom edge
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.05), location: 0.15),
                                    .init(color: .white.opacity(0.15), location: 0.25),
                                    .init(color: .white.opacity(0.35), location: 0.35),
                                    .init(color: .white.opacity(0.6), location: 0.45),
                                    .init(color: .white.opacity(0.85), location: 0.55),
                                    .init(color: .white, location: 0.65),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)
                
                // Content layer with new layout order
                VStack(spacing: 0) {
                    // Gap after header (adjusted for new layout)
                    Spacer()
                        .frame(height: 80)
                    
                    // Main text - positioned at top
                    Text("What if connection\nrequired nothing but\nshowing up?")
                        .font(Font.custom("NanumMyeongjoBold", size: 40))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 30)
                    
                    // Gap before "NO LIKES" text
                    Spacer()
                        .frame(height: 30)
                    
                    // "NO LIKES. NO FOLLOWS. JUST PRESENCE." text
                    Text("NO LIKES. NO FOLLOWS.\nJUST PRESENCE.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 14))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .textCase(.uppercase)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 280)
                        .lineSpacing(6)
                    
                    // Gap before hero image (small gap for overlap effect)
                    Spacer()
                        .frame(height: 10)
                    
                    // Hero image - EDGE TO EDGE (full width, ignoring safe areas)
                    Image("hero image")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: heroHeight)
                        .clipped()
                    
                    Spacer()
                    
                    // Tap and hold component (button + text together)
                    VStack(spacing: 26) {
                        TapAndHoldButton(
                            isHolding: $isHoldingButton,
                            progress: $holdProgress,
                            onComplete: {
                                withAnimation {
                                    currentScreen += 1
                                }
                            }
                        )
                        
                        Text("tap and hold to proceed.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 12))
                            .foregroundColor(.white)
                            .textCase(.uppercase)
                    }
                    
                    // 70px bottom padding (reduced from 90 to move button up)
                    Spacer()
                        .frame(height: 70)
                }
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Screen 2
    @ViewBuilder
    private func Screen2() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 380
            let gradientHeight = max(screenHeight - gradientStart, 0)
            
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.1), location: 0.12),
                                    .init(color: .white.opacity(0.2), location: 0.2),
                                    .init(color: .white.opacity(0.35), location: 0.32),
                                    .init(color: .white.opacity(0.6), location: 0.45),
                                    .init(color: .white.opacity(0.85), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)
                
                VStack {
                    Spacer()
                    
                    Text("Digital spaces feel cold.\nLet's make one warm.")
                        .font(Font.custom("NanumMyeongjo", size: 34))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, headerHeight + topSafeAreaInset)
                .padding(.bottom, 200) // Account for button area
                
                VStack(spacing: 20) {
                    Text("TAP TO PROCEED.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                    
                    TapButton {
                        withAnimation {
                            currentScreen += 1
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 90)
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Screen 3
    @ViewBuilder
    private func Screen3() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 380
            let gradientHeight = max(screenHeight - gradientStart, 0)
            
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.1), location: 0.12),
                                    .init(color: .white.opacity(0.2), location: 0.2),
                                    .init(color: .white.opacity(0.35), location: 0.32),
                                    .init(color: .white.opacity(0.6), location: 0.45),
                                    .init(color: .white.opacity(0.85), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)
                
                VStack {
                    Spacer(minLength: 0)
                    
                    Text("No likes. No follows.\nJust presence.")
                        .font(Font.custom("NanumMyeongjo", size: 34))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(y: -(headerHeight + topSafeAreaInset) / 2)
                
                VStack(spacing: 20) {
                    Text("TAP TO PROCEED.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                    
                    TapButton {
                        withAnimation {
                            currentScreen += 1
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 90)
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Screen 4 (Screen 3 in user terms - User-drawn trails)
    @ViewBuilder
    private func Screen4() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 380
            let gradientHeight = max(screenHeight - gradientStart, 0)
            
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.1), location: 0.12),
                                    .init(color: .white.opacity(0.2), location: 0.2),
                                    .init(color: .white.opacity(0.35), location: 0.32),
                                    .init(color: .white.opacity(0.6), location: 0.45),
                                    .init(color: .white.opacity(0.85), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)
                
                // Trail canvas - extends into safe area for full-screen drawing
                GeometryReader { canvasGeometry in
                    TimelineView(.animation) { context in
                        // Use relative time for user trails
                        let relativeTime = context.date.timeIntervalSince(screen4TrailStartTime)
                        
                        Canvas { ctx, size in
                            // Use canvas size directly
                            let renderSize = size
                        
                            // Only show user-drawn trail (no auto trail)
                            for (index, point) in screen4UserTrails.enumerated().reversed() {
                                let age = relativeTime - point.time
                                guard age < 3.0 else { continue }
                                
                                let opacity = (1.0 - age / 3.0) * 0.8
                                let baseSize: CGFloat = 50.0
                                let sizeMultiplier = 1.0 - (CGFloat(screen4UserTrails.count - index - 1) * 0.015)
                                let pointSize = baseSize * max(sizeMultiplier, 0.3)
                                let blurRadius = 8.0 + CGFloat(screen4UserTrails.count - index - 1) * 0.3
                                
                                let hue = fmod(point.time * 0.1 + Double(point.position.x) * 0.3, 1.0)
                                let pointColor = Color(hue: hue, saturation: 0.8, brightness: 0.9)
                                
                                let screenX = point.position.x * renderSize.width
                                let screenY = point.position.y * renderSize.height
                                
                                let rect = CGRect(
                                    x: screenX - pointSize / 2,
                                    y: screenY - pointSize / 2,
                                    width: pointSize,
                                    height: pointSize
                                )
                                
                                var copy = ctx
                                copy.addFilter(.blur(radius: blurRadius))
                                copy.opacity = opacity
                                copy.fill(Path(ellipseIn: rect), with: .color(pointColor))
                            }
                        }
                        .allowsHitTesting(false)
                    }
                }
                .ignoresSafeArea()
                
                // Gesture detection overlay - also ignores safe area
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                // Normalize to geometry size
                                handleScreen4Touch(at: value.location, in: geometry.size)
                            }
                    )
                    .ignoresSafeArea()
            
                VStack(spacing: 26) {
                    Image("icon-draw")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .accessibilityHidden(true)
                    
                    Text("HOW IT WORKS")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                        .tracking(0)
                    
                    Text("Your screen,\na global canvas.\nDraw what you feel.")
                        .font(Font.custom("NanumMyeongjo", size: 34))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 320)
                        .padding(.horizontal, 30)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 300)
                .allowsHitTesting(false)
                
                VStack(spacing: 20) {
                    Text("TAP TO PROCEED.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                    
                    TapButton {
                        withAnimation {
                            currentScreen += 1
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 90)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            screen4TrailStartTime = Date()
            screen4UserTrails = []
            screen4HasStartedDrawing = false
        }
    }
    
    // Generate static trail points for Screen 4 initial display
    // All points stacked at the same position, 15px above "HOW IT WORKS"
    private func generateStaticTrailPoints(screenHeight: CGFloat) -> [CGPoint] {
        var points: [CGPoint] = []
        let centerX: CGFloat = 0.5
        
        // "HOW IT WORKS" is at roughly 40% from top (offset y: -60 from center)
        // We want 15px above it - calculate normalized Y position
        // Approximate: center is 0.5, text is offset -60 from center, so roughly at 0.38
        // 15px above that in normalized coords depends on screen height
        let pixelsAbove: CGFloat = 15
        let normalizedOffset = pixelsAbove / screenHeight
        let centerY: CGFloat = 0.36 - normalizedOffset  // Position above "HOW IT WORKS"
        
        // All 30 points at the exact same position (stacked)
        for _ in 0..<30 {
            points.append(CGPoint(x: centerX, y: centerY))
        }
        
        return points
    }
    
    // MARK: - Screen 5 (Screen 4 in user terms - User trail + Auto trail with collision)
    @ViewBuilder
    private func Screen5() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 380
            let gradientHeight = max(screenHeight - gradientStart, 0)
            
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.1), location: 0.12),
                                    .init(color: .white.opacity(0.2), location: 0.2),
                                    .init(color: .white.opacity(0.35), location: 0.32),
                                    .init(color: .white.opacity(0.6), location: 0.45),
                                    .init(color: .white.opacity(0.85), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)
                
                // Combined canvas for auto trail, user trail, and particles
                GeometryReader { canvasGeometry in
                    TimelineView(.animation) { context in
                        // Use absolute time for blob position (blob.startTime is absolute)
                        let absoluteTime = context.date.timeIntervalSince1970
                        // Use relative time for user trails
                        let relativeTime = context.date.timeIntervalSince(screen5TrailStartTime)
                        
                        Canvas { ctx, size in
                            // Use canvas size directly
                            let renderSize = size
                        
                        // Draw automatic trail (yellow - representing another user)
                        if let blob = screen5Blobs.first {
                            // Warm yellow color for auto trail
                            let yellowColor = Color(red: 1.0, green: 0.85, blue: 0.3)
                            
                            for trailIndex in (0..<54).reversed() {
                                let trailTime = absoluteTime - Double(trailIndex) * 0.08
                                let position = calculateBlobPosition(blob: blob, at: trailTime)
                                let trailOpacity = 0.75 * (1.0 - Double(trailIndex) / 54.0)
                                let trailSize = blob.size * (1.0 - CGFloat(trailIndex) * 0.015)
                                let trailBlur = 8.0 + CGFloat(trailIndex) * 0.3
                                
                                let rect = CGRect(
                                    x: position.x * renderSize.width - trailSize / 2,
                                    y: position.y * renderSize.height - trailSize / 2,
                                    width: trailSize,
                                    height: trailSize
                                )
                                
                                var copy = ctx
                                copy.addFilter(.blur(radius: trailBlur))
                                copy.opacity = trailOpacity
                                copy.fill(Path(ellipseIn: rect), with: .color(yellowColor))
                            }
                        }
                        
                        // Draw user trail (rainbow)
                        for (index, point) in screen5UserTrails.enumerated().reversed() {
                            let age = relativeTime - point.time
                            guard age < 3.0 else { continue }
                            
                            let opacity = (1.0 - age / 3.0) * 0.8
                            let baseSize: CGFloat = 50.0
                            let sizeMultiplier = 1.0 - (CGFloat(screen5UserTrails.count - index - 1) * 0.015)
                            let pointSize = baseSize * max(sizeMultiplier, 0.3)
                            let blurRadius = 8.0 + CGFloat(screen5UserTrails.count - index - 1) * 0.3
                            
                            let hue = fmod(point.time * 0.1 + Double(point.position.x) * 0.3, 1.0)
                            let pointColor = Color(hue: hue, saturation: 0.8, brightness: 0.9)
                            
                            let screenX = point.position.x * renderSize.width
                            let screenY = point.position.y * renderSize.height
                            
                            let rect = CGRect(
                                x: screenX - pointSize / 2,
                                y: screenY - pointSize / 2,
                                width: pointSize,
                                height: pointSize
                            )
                            
                            var copy = ctx
                            copy.addFilter(.blur(radius: blurRadius))
                            copy.opacity = opacity
                            copy.fill(Path(ellipseIn: rect), with: .color(pointColor))
                        }
                        
                        // Draw particle bursts
                        for burst in screen5ParticleBursts {
                            for particle in burst.particles {
                                let particleSize: CGFloat = 6.0
                                let rect = CGRect(
                                    x: particle.x * renderSize.width - particleSize / 2,
                                    y: particle.y * renderSize.height - particleSize / 2,
                                    width: particleSize,
                                    height: particleSize
                                )
                                
                                var copy = ctx
                                copy.opacity = particle.opacity
                                copy.fill(Path(ellipseIn: rect), with: .color(.white))
                            }
                        }
                        }
                        .allowsHitTesting(false)
                    }
                }
                .ignoresSafeArea()
                
                // Gesture detection overlay - also ignores safe area
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                // Normalize to geometry size
                                handleScreen5Touch(at: value.location, in: geometry.size)
                            }
                    )
                    .ignoresSafeArea()
            
                VStack(spacing: 26) {
                    Image("icon-connection")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .accessibilityHidden(true)
                    
                    Text("HOW IT WORKS")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                        .tracking(0)
                    
                    Text("When others draw near you, you'll feel a vibration. A moment of connection.")
                        .font(Font.custom("NanumMyeongjo", size: 34))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 320)
                        .padding(.horizontal, 30)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 300)
                .allowsHitTesting(false)
                
                VStack(spacing: 20) {
                    Text("TAP TO PROCEED.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                    
                    TapButton {
                        withAnimation {
                            currentScreen += 1
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 90)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            screen5TrailStartTime = Date()
            screen5UserTrails = []
            screen5ParticleBursts = []
            initializeScreen5SingleBlob()
        }
    }
    
    // MARK: - Screen 6
    @ViewBuilder
    private func Screen6() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 380
            let gradientHeight = max(screenHeight - gradientStart, 0)
            
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.1), location: 0.12),
                                    .init(color: .white.opacity(0.2), location: 0.2),
                                    .init(color: .white.opacity(0.35), location: 0.32),
                                    .init(color: .white.opacity(0.6), location: 0.45),
                                    .init(color: .white.opacity(0.85), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)
            
            VStack(spacing: 26) {
                    Image("icon-zen")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .accessibilityHidden(true)
                    
                    Text("HOW IT WORKS")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                        .tracking(0)
                    
                    Text("& That's it.\nNothing more.\nNothing less.")
                        .font(Font.custom("NanumMyeongjo", size: 34))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 320)
                        .padding(.horizontal, 30)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 300)
                
                VStack(spacing: 20) {
                    Text("TAP TO PROCEED.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 12))
                        .foregroundColor(.black)
                    
                    TapButton {
                        withAnimation {
                            currentScreen += 1
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 90)
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Screen 7 (Notification Permission)
    @ViewBuilder
    private func Screen7() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 360
            let gradientHeight = max(screenHeight - gradientStart, 0)
            ZStack {
                Color.white
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)

                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.05), location: 0.15),
                                    .init(color: .white.opacity(0.2), location: 0.3),
                                    .init(color: .white.opacity(0.45), location: 0.45),
                                    .init(color: .white.opacity(0.75), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)

                VStack(spacing: 0) {
                    VStack(spacing: 36) {
                        Image("notifnew")
                            .resizable()
                            .scaledToFit()
                            .frame(width: min(geometry.size.width - 60, 320))
                            .accessibilityHidden(true)

                        Text("A single daily reminder.")
                            .font(Font.custom("NanumMyeongjo", size: 34))
                            .tracking(-2.04)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 320)

                        Text("A SOFT REMINDER THAT THIS SPACE IS HERE. COME WHEN YOU'RE READY. NO URGENCY. NO PRESSURE.\n\nJUST PRESENCE.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 14))
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 280)
                            .lineSpacing(6)
                    }
                    .padding(.top, 80)
                    .padding(.horizontal, 30)

                    Spacer(minLength: 0)

                    VStack(spacing: 16) {
                        Text("THIS IS A MANDATORY STEP.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 12))
                            .foregroundColor(Color.black.opacity(0.5))
                            .multilineTextAlignment(.center)

                        Button(action: {
                            // Trigger haptic feedback
                            let impact = UIImpactFeedbackGenerator(style: .rigid)
                            impact.impactOccurred()
                            
                            requestNotificationPermission()
                        }) {
                            Text("ALLOW NOTIFICATIONS")
                                .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 17)
                                .background(
                                    Capsule()
                                        .fill(Color.black)
                                )
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 90)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    // MARK: - Screen 8 (Username Entry)
    @ViewBuilder
    private func Screen8() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 360
            let gradientHeight = max(screenHeight - gradientStart, 0)
            let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
            let isConfirmEnabled = !trimmedUsername.isEmpty
            
            ZStack {
                Color.white
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)

                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.05), location: 0.15),
                                    .init(color: .white.opacity(0.2), location: 0.3),
                                    .init(color: .white.opacity(0.45), location: 0.45),
                                    .init(color: .white.opacity(0.75), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)

                VStack(spacing: 0) {
                    VStack(spacing: 36) {
                        UsernameInputField(
                            username: $username,
                            textColor: .black,
                            borderColor: .black,
                            autoFocus: true
                        )
                        .frame(width: min(geometry.size.width - 60, 320))

                        Text("Choose your display name")
                            .font(Font.custom("NanumMyeongjo", size: 34))
                            .tracking(-2.04)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 320)

                        Text("CHOOSE A NAME. BE WHOEVER YOU WANT TO BE. NAMES AND LABELS DON'T MATTER.\n\nWHAT MATTERS IS YOU ARE HERE. NOW.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 14))
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: geometry.size.width * 0.78)
                            .lineSpacing(6)
                    }
                    .padding(.top, 80)
                    .padding(.horizontal, 30)

                    Spacer(minLength: 0)

                    VStack(spacing: 16) {
                        Text("THIS IS A MANDATORY STEP\n& IT CANNOT BE REVERSED.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 12))
                            .foregroundColor(Color.black.opacity(0.5))
                            .multilineTextAlignment(.center)

                        Button(action: {
                            // Trigger haptic feedback
                            let impact = UIImpactFeedbackGenerator(style: .rigid)
                            impact.impactOccurred()
                            
                            saveUsername()
                        }) {
                            Text("CONFIRM YOUR NAME")
                                .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 17)
                                .background(
                                    Capsule()
                                        .fill(Color.black)
                                )
                        }
                        .disabled(!isConfirmEnabled)
                        .opacity(isConfirmEnabled ? 1.0 : 0.6)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 90)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    // MARK: - Screen 9 (Welcome) - Blur-to-Sharp Animation
    @ViewBuilder
    private func Screen9() -> some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            let gradientStart: CGFloat = 365
            let gradientHeight = max(screenHeight - gradientStart, 0)
            
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: gradientStart)
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: false, allowDrawing: false)
                        .frame(height: gradientHeight)
                        .mask(
                            LinearGradient(
                                gradient: Gradient(stops: [
                                    .init(color: .clear, location: 0.0),
                                    .init(color: .white.opacity(0.1), location: 0.12),
                                    .init(color: .white.opacity(0.2), location: 0.2),
                                    .init(color: .white.opacity(0.35), location: 0.32),
                                    .init(color: .white.opacity(0.6), location: 0.45),
                                    .init(color: .white.opacity(0.85), location: 0.6),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .white, location: 1.0)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .frame(height: screenHeight)
                .ignoresSafeArea(edges: .bottom)
                
                VStack {
                    Spacer()
                    
                    VStack(spacing: 50) {
                        // Sun icon image - with blur animation
                        Image("sunburst")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .blur(radius: screen9BlurAmount)
                            .accessibilityHidden(true)
                        
                        // Welcome text - with blur animation
                        (Text("Welcome ")
                            .font(Font.custom("NanumMyeongjo", size: 34))
                        +
                        Text(username)
                            .font(Font.custom("NanumMyeongjoBold", size: 34))
                        +
                        Text(".\nTake a deep breath.\n\nEverything here is temporary. Including this moment.")
                            .font(Font.custom("NanumMyeongjo", size: 34))
                        )
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.horizontal, 30)
                        .blur(radius: screen9BlurAmount)
                    }
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            // Reset blur for animation
            screen9BlurAmount = 15.0
            
            // Animate blur to sharp over 2.5 seconds
            withAnimation(.easeOut(duration: 2.5)) {
                screen9BlurAmount = 0
            }
            
            // Wait 3 seconds, then complete onboarding
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                onboardingManager.completeOnboarding()
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func requestNotificationPermission() {
        onboardingManager.requestNotificationPermission { granted in
            // Advance regardless of permission granted/denied
            withAnimation {
                currentScreen += 1
            }
        }
    }
    
    private func saveUsername() {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUsername.isEmpty, trimmedUsername.count <= 20 else { return }
        username = trimmedUsername
        onboardingManager.username = trimmedUsername
        withAnimation {
            currentScreen += 1
        }
    }
    
    private func initializeScreen4Blobs() {
        guard screen4Blobs.isEmpty else { return }
        let currentTime = Date().timeIntervalSince1970
        // Start position more towards center to avoid clipping at edges
        let blob = DemoBlob(
            startPosition: CGPoint(x: 0.5, y: 0.4),
            startTime: currentTime,
            color: Color(red: 1.0, green: 0.4, blue: 0.7),
            size: 50,
            phase: .random(in: 0...(2 * .pi)),
            speedMultiplier: 0.8  // Slower movement to stay in bounds
        )
        screen4Blobs = [blob]
    }
    
    // Handle touch for Screen 4 (user-drawn trails)
    private func handleScreen4Touch(at location: CGPoint, in size: CGSize) {
        // Mark that user has started drawing (hides static trail)
        if !screen4HasStartedDrawing {
            screen4HasStartedDrawing = true
            screen4UserTrails = []  // Clear any old trails
            screen4TrailStartTime = Date()  // Reset trail time
        }
        
        let normalizedPosition = CGPoint(
            x: location.x / size.width,
            y: location.y / size.height
        )
        
        // Check if moved enough from last position
        let distance = hypot(
            normalizedPosition.x - screen4LastTouchPosition.x,
            normalizedPosition.y - screen4LastTouchPosition.y
        )
        
        if distance > 0.01 {
            let currentTime = Date().timeIntervalSince(screen4TrailStartTime)
            let newPoint = OnboardingTrailPoint(
                position: normalizedPosition,
                time: currentTime
            )
            
            screen4UserTrails.append(newPoint)
            
            // Keep max 50 trail points
            if screen4UserTrails.count > 50 {
                screen4UserTrails.removeFirst()
            }
            
            screen4LastTouchPosition = normalizedPosition
        }
        
        // Clean up old trails
        let currentTime = Date().timeIntervalSince(screen4TrailStartTime)
        screen4UserTrails.removeAll { currentTime - $0.time > 3.0 }
    }
    
    private func initializeScreen5Blobs() {
        guard screen5Blobs.isEmpty else { return }
        let currentTime = Date().timeIntervalSince1970
        let warmBlob = DemoBlob(
            startPosition: CGPoint(x: .random(in: 0.2...0.4), y: .random(in: 0.3...0.6)),
            startTime: currentTime,
            color: Color(red: 1.0, green: 0.4, blue: 0.7),
            size: 50,
            phase: .random(in: 0...(2 * .pi)),
            speedMultiplier: .random(in: 0.8...1.2)
        )
        let blueBlob = DemoBlob(
            startPosition: CGPoint(x: .random(in: 0.6...0.8), y: .random(in: 0.4...0.7)),
            startTime: currentTime - 5.0,
            color: Color(red: 1.0, green: 0.6, blue: 0.45),
            size: 50,
            phase: .random(in: 0...(2 * .pi)),
            speedMultiplier: .random(in: 0.8...1.2)
        )
        screen5Blobs = [warmBlob, blueBlob]
    }
    
    // Initialize single automatic blob for Screen 5 (collision demo)
    private func initializeScreen5SingleBlob() {
        let currentTime = Date().timeIntervalSince1970
        let blob = DemoBlob(
            startPosition: CGPoint(x: 0.5, y: 0.4),
            startTime: currentTime,
            color: .white,
            size: 50,
            phase: .random(in: 0...(2 * .pi)),
            speedMultiplier: 1.0
        )
        screen5Blobs = [blob]
    }
    
    // Handle touch for Screen 5 (user-drawn trails with collision detection)
    private func handleScreen5Touch(at location: CGPoint, in size: CGSize) {
        let normalizedPosition = CGPoint(
            x: location.x / size.width,
            y: location.y / size.height
        )
        
        // Check if moved enough from last position
        let distance = hypot(
            normalizedPosition.x - screen5LastTouchPosition.x,
            normalizedPosition.y - screen5LastTouchPosition.y
        )
        
        if distance > 0.01 {
            let currentTime = Date().timeIntervalSince(screen5TrailStartTime)
            let newPoint = OnboardingTrailPoint(
                position: normalizedPosition,
                time: currentTime
            )
            
            screen5UserTrails.append(newPoint)
            
            // Keep max 50 trail points
            if screen5UserTrails.count > 50 {
                screen5UserTrails.removeFirst()
            }
            
            screen5LastTouchPosition = normalizedPosition
            
            // Check collision with auto blob
            if let blob = screen5Blobs.first {
                let blobPosition = calculateBlobPosition(blob: blob, at: currentTime)
                let collisionDistance = hypot(
                    normalizedPosition.x - blobPosition.x,
                    normalizedPosition.y - blobPosition.y
                )
                
                // Collision threshold (normalized coordinates)
                let threshold: CGFloat = 0.08
                
                // Rate limit collisions (minimum 0.3s between collisions)
                let timeSinceLastCollision = Date().timeIntervalSince(screen5LastCollisionTime)
                
                if collisionDistance < threshold && timeSinceLastCollision > 0.3 {
                    screen5LastCollisionTime = Date()
                    
                    // Trigger haptic feedback
                    let impact = UIImpactFeedbackGenerator(style: .heavy)
                    impact.impactOccurred()
                    
                    // Create particle burst at collision point
                    let collisionPoint = CGPoint(
                        x: (normalizedPosition.x + blobPosition.x) / 2,
                        y: (normalizedPosition.y + blobPosition.y) / 2
                    )
                    let burst = OnboardingParticleBurst(
                        at: collisionPoint,
                        birthTime: Date().timeIntervalSince1970
                    )
                    screen5ParticleBursts.append(burst)
                    
                    // Clean up old particle bursts
                    screen5ParticleBursts.removeAll { !$0.isAlive }
                }
            }
        }
        
        // Clean up old trails
        let currentTime = Date().timeIntervalSince(screen5TrailStartTime)
        screen5UserTrails.removeAll { currentTime - $0.time > 3.0 }
        
        // Update particle bursts
        let now = Date().timeIntervalSince1970
        for i in screen5ParticleBursts.indices {
            screen5ParticleBursts[i].update(currentTime: now)
        }
        screen5ParticleBursts.removeAll { now - $0.birthTime > 1.0 }
    }
}

// MARK: - Onboarding Header

private struct HeaderHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct HeaderHeightReader: View {
    var body: some View {
        GeometryReader { geometry in
            Color.clear
                .preference(key: HeaderHeightPreferenceKey.self, value: geometry.size.height)
        }
    }
}

private struct TopSafeAreaPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

private struct TopSafeAreaReader: View {
    var body: some View {
        GeometryReader { geometry in
            Color.clear
                .preference(key: TopSafeAreaPreferenceKey.self, value: geometry.safeAreaInsets.top)
        }
    }
}

// MARK: - Trail System (Spec-Compliant)

// User-drawn trail point for onboarding screens
struct OnboardingTrailPoint {
    let position: CGPoint  // Normalized 0-1 coordinates
    let time: Double       // Time since trail start
}

// Particle system for onboarding collision effects
struct OnboardingParticleBurst: Identifiable {
    let id = UUID()
    let position: CGPoint  // Normalized coordinates
    let birthTime: Double
    var particles: [OnboardingParticle]
    
    init(at position: CGPoint, birthTime: Double) {
        self.position = position
        self.birthTime = birthTime
        
        // Create 12 particles in radial pattern
        var newParticles: [OnboardingParticle] = []
        for i in 0..<12 {
            let angle = (Double(i) / 12.0) * 2 * .pi + Double.random(in: -0.2...0.2)
            let speed = Double.random(in: 0.08...0.15)
            newParticles.append(OnboardingParticle(
                x: position.x,
                y: position.y,
                vx: cos(angle) * speed,
                vy: sin(angle) * speed,
                birthTime: birthTime
            ))
        }
        self.particles = newParticles
    }
    
    mutating func update(currentTime: Double) {
        for i in particles.indices {
            particles[i].update(currentTime: currentTime)
        }
    }
    
    var isAlive: Bool {
        particles.contains { $0.isAlive }
    }
}

struct OnboardingParticle {
    var x: Double
    var y: Double
    let vx: Double
    let vy: Double
    let birthTime: Double
    let lifetime: Double = 0.8
    
    var isAlive: Bool { true }  // Computed in opacity
    
    var opacity: Double {
        let age = Date().timeIntervalSince1970 - birthTime
        let progress = age / lifetime
        return max(0, 1.0 - progress)
    }
    
    mutating func update(currentTime: Double) {
        let age = currentTime - birthTime
        // Apply velocity with deceleration
        let deceleration = max(0, 1.0 - age / lifetime)
        x += vx * 0.016 * deceleration
        y += vy * 0.016 * deceleration
    }
}

struct DemoBlob: Identifiable {
    let id = UUID()
    let startPosition: CGPoint
    let startTime: TimeInterval
    let color: Color
    let size: CGFloat
    let phase: CGFloat
    let speedMultiplier: CGFloat
}

private func calculateBlobPosition(blob: DemoBlob, at currentTime: TimeInterval) -> CGPoint {
    let elapsed = currentTime - blob.startTime
    let speed = 0.35 * blob.speedMultiplier
    let freq1: CGFloat = 1.2
    let freq2: CGFloat = 0.8
    let freq3: CGFloat = 0.6
    let freq4: CGFloat = 1.5
    let t = CGFloat(elapsed)
    
    let wave1X = sin(t * freq1 + blob.phase) * 0.35
    let wave2X = sin(t * freq2 + blob.phase * 1.7) * 0.25
    let wave3X = cos(t * freq3 + blob.phase * 2.3) * 0.20
    let wave4X = sin(t * freq4 + blob.phase * 0.9) * 0.20
    let offsetX = (wave1X + wave2X + wave3X + wave4X) * speed
    
    let wave1Y = cos(t * freq1 * 0.85 + blob.phase * 1.3) * 0.35
    let wave2Y = sin(t * freq2 * 1.15 + blob.phase * 0.7) * 0.25
    let wave3Y = cos(t * freq3 * 1.4 + blob.phase * 1.9) * 0.20
    let wave4Y = cos(t * freq4 * 0.9 + blob.phase * 2.1) * 0.20
    let offsetY = (wave1Y + wave2Y + wave3Y + wave4Y) * speed
    
    let newX = max(0.08, min(0.92, blob.startPosition.x + offsetX))
    let newY = max(0.05, min(0.85, blob.startPosition.y + offsetY))
    
    return CGPoint(x: newX, y: newY)
}

private struct TrailView: View {
    let blobs: [DemoBlob]
    @State private var startTime = Date()
    
    var body: some View {
        TimelineView(.animation) { context in
            Canvas { ctx, size in
                let currentTime = context.date.timeIntervalSince(startTime)
                
                for blob in blobs {
                    for trailIndex in (0..<54).reversed() {
                        let trailTime = currentTime - Double(trailIndex) * 0.08
                        let position = calculateBlobPosition(blob: blob, at: trailTime)
                        let trailOpacity = 0.75 * (1.0 - Double(trailIndex) / 54.0)
                        let trailSize = blob.size * (1.0 - CGFloat(trailIndex) * 0.015)
                        let trailBlur = 8.0 + CGFloat(trailIndex) * 0.3
                        
                        let rect = CGRect(
                            x: position.x * size.width - trailSize / 2,
                            y: position.y * size.height - trailSize / 2,
                            width: trailSize,
                            height: trailSize
                        )
                        
                        var copy = ctx
                        copy.addFilter(.blur(radius: trailBlur))
                        copy.opacity = trailOpacity
                        copy.fill(Path(ellipseIn: rect), with: .color(blob.color))
                    }
                }
            }
            .allowsHitTesting(false)
        }
        .onAppear {
            startTime = Date()
        }
    }
}

struct OnboardingHeader: View {
    var body: some View {
        HStack(spacing: 10) {
            // Left decorative image (20% smaller)
            Image("left decor")
                .resizable()
                .scaledToFit()
                .frame(height: 8.8)
            
            Text("Interlude")
                .font(Font.custom("Miss Fajardose", size: 32))
                .foregroundColor(.black)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .allowsTightening(true)
            
            // Right decorative image (20% smaller)
            Image("right decor")
                .resizable()
                .scaledToFit()
                .frame(height: 8.8)
        }
        .padding(.horizontal, 60)
    }
}

// MARK: - Tap and Hold Button

struct TapAndHoldButton: View {
    @Binding var isHolding: Bool
    @Binding var progress: CGFloat
    let onComplete: () -> Void
    
    @State private var timer: Timer?
    @State private var lastHapticProgress: CGFloat = 0
    @State private var hapticCounter: Int = 0
    private let holdDuration: CGFloat = 1.0
    private let buttonSize: CGFloat = 71
    
    // Persistent haptic generators for smooth continuous feedback
    private let rigidGenerator = UIImpactFeedbackGenerator(style: .rigid)
    private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    
    var body: some View {
        ZStack {
            // White background circle
            Circle()
                .fill(Color.white)
                .frame(width: buttonSize, height: buttonSize)
            
            // Black fill circle that grows from center
            Circle()
                .fill(Color.black)
                .frame(width: buttonSize, height: buttonSize)
                .scaleEffect(progress)
            
            // Arrow icon - color changes based on progress
            Image(systemName: "arrow.right")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(progress > 0.5 ? .white : .black)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isHolding {
                        startHolding()
                    }
                }
                .onEnded { _ in
                    stopHolding()
                }
        )
    }
    
    private func startHolding() {
        isHolding = true
        lastHapticProgress = 0
        hapticCounter = 0
        
        // Prepare persistent haptic generators for reduced latency
        rigidGenerator.prepare()
        heavyGenerator.prepare()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            withAnimation(.easeOut(duration: 0.016)) {
                progress += 0.016 / holdDuration
            }
            
            // Continuous haptic feedback with progressive intensity
            // Trigger every 2 frames (30Hz) for smoother continuous feedback
            hapticCounter += 1
            if progress < 1.0 && hapticCounter % 2 == 0 {
                if progress < 0.33 {
                    rigidGenerator.impactOccurred(intensity: 1.0)  // Strong start (0-33%)
                    rigidGenerator.prepare()
                } else if progress < 0.66 {
                    heavyGenerator.impactOccurred(intensity: 0.8)  // Stronger (33-66%)
                    heavyGenerator.prepare()
                } else {
                    heavyGenerator.impactOccurred(intensity: 1.0)  // Maximum intensity (66-100%)
                    heavyGenerator.prepare()
                }
            }
            
            if progress >= 1.0 {
                // Final completion haptic - strongest
                heavyGenerator.impactOccurred(intensity: 1.0)
                stopHolding()
                onComplete()
            }
        }
    }
    
    private func stopHolding() {
        isHolding = false
        timer?.invalidate()
        timer = nil
        lastHapticProgress = 0
        hapticCounter = 0
        withAnimation(.easeOut(duration: 0.3)) {
            progress = 0
        }
    }
}

// MARK: - Tap Button

struct TapButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            // Trigger haptic feedback
            let impact = UIImpactFeedbackGenerator(style: .rigid)
            impact.impactOccurred()
            
            action()
        }) {
            ZStack {
                Circle()
                    .fill(Color.black)
                    .frame(width: 54, height: 54)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Username Input Field

struct UsernameInputField: View {
    @Binding var username: String
    var textColor: Color = .black
    var borderColor: Color = .black
    var autoFocus: Bool = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 33, style: .continuous)
                .stroke(borderColor, lineWidth: 1.5)

            TextField(
                "",
                text: $username,
                prompt: Text("")
            )
            .font(Font.custom("NanumMyeongjo", size: 28))
            .foregroundColor(textColor)
            .multilineTextAlignment(.center)
            .focused($isFocused)
            .textInputAutocapitalization(.words)
            .disableAutocorrection(true)
            .padding(.horizontal, 74)
        }
        .frame(height: 66)
        .overlay(
            HStack {
                OnboardingDiamondShape()
                    .fill(borderColor)
                    .frame(width: 16, height: 16)
                    .accessibilityHidden(true)
                Spacer()
                OnboardingDiamondShape()
                    .fill(borderColor)
                    .frame(width: 16, height: 16)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 20)
        )
        .onAppear {
            if autoFocus {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isFocused = true
                }
            }
        }
    }
}

private struct OnboardingDiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let halfWidth = rect.width / 2
        let halfHeight = rect.height / 2
        path.move(to: CGPoint(x: cx, y: cy - halfHeight))
        path.addLine(to: CGPoint(x: cx + halfWidth, y: cy))
        path.addLine(to: CGPoint(x: cx, y: cy + halfHeight))
        path.addLine(to: CGPoint(x: cx - halfWidth, y: cy))
        path.closeSubpath()
        return path
    }
}

// MARK: - Onboarding Settings View

struct OnboardingSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var colorTheme: ColorThemeManager
    @Binding var noiseIntensity: CGFloat
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background with current theme
                colorTheme.bgColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        // MARK: - Colors Section
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Colors")
                                .font(.system(size: 22, weight: .bold))
                                .fontWeight(.bold)
                                .foregroundColor(colorTheme.foregroundColor)
                            
                            OnboardingColorRow(label: "Color A", color: $colorTheme.colorA, foregroundColor: colorTheme.foregroundColor)
                            OnboardingColorRow(label: "Color B", color: $colorTheme.colorB, foregroundColor: colorTheme.foregroundColor)
                            OnboardingColorRow(label: "Color C", color: $colorTheme.colorC, foregroundColor: colorTheme.foregroundColor)
                            OnboardingColorRow(label: "Background", color: $colorTheme.bgColor, foregroundColor: colorTheme.foregroundColor)
                        }
                        
                        Divider()
                            .background(colorTheme.foregroundColor.opacity(0.3))
                        
                        // MARK: - Noise Intensity Section
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Noise")
                                .font(.system(size: 22, weight: .bold))
                                .fontWeight(.bold)
                                .foregroundColor(colorTheme.foregroundColor)
                            
                            OnboardingParameterSlider(
                                icon: "aqi.low",
                                label: "Intensity",
                                value: $noiseIntensity,
                                range: 0.0...1.0,
                                foregroundColor: colorTheme.foregroundColor
                            )
                        }
                    }
                    .padding(30)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(colorTheme.foregroundColor)
                    }
                }
            }
        }
    }
}

// MARK: - Onboarding Settings Helper Components

struct OnboardingParameterSlider: View {
    let icon: String
    let label: String
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    var foregroundColor: Color = .white
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(foregroundColor.opacity(0.7))
                    .frame(width: 24)
                Text("\(label): \(String(format: "%.2f", value))")
                    .foregroundColor(foregroundColor)
                Spacer()
            }
            .font(.system(size: 17))
            
            Slider(value: $value, in: range)
                .tint(foregroundColor.opacity(0.8))
        }
    }
}

struct OnboardingColorRow: View {
    let label: String
    @Binding var color: Color
    var foregroundColor: Color = .white
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(foregroundColor)
            Spacer()
            ColorPicker("", selection: $color)
                .labelsHidden()
        }
    }
}

#Preview {
    OnboardingView()
}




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
            
            // Content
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
                    case 2:
                        Screen4()
                    case 3:
                        Screen5()
                    case 4:
                        Screen6()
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
            .onPreferenceChange(HeaderHeightPreferenceKey.self) { newValue in
                headerHeight = newValue
            }
            
            // Settings button removed for release build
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
                        .font(Font.custom("NanumMyeongjoBold", size: 40, relativeTo: .largeTitle))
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
                        .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
                            .font(Font.custom("IBMPlexMono-Medium", size: 12, relativeTo: .caption))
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
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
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
                        .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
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
                        .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
    
    // MARK: - Screen 4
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
                
                TrailView(blobs: screen4Blobs)
                    .ignoresSafeArea()
            
            VStack(spacing: 26) {
                Text("HOW IT WORKS")
                    .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .subheadline))
                    .foregroundColor(.black)
                    .tracking(0)
                
                Text("Your screen,\na global canvas.\nDraw what you feel.")
                    .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                    .tracking(-2.04)
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
                    .padding(.horizontal, 30)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .offset(y: -60)
            
            VStack(spacing: 20) {
                Text("TAP TO PROCEED.")
                    .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
            initializeScreen4Blobs()
        }
    }
    
    // MARK: - Screen 5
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
                
                TrailView(blobs: screen5Blobs)
                    .ignoresSafeArea()
            
            VStack(spacing: 26) {
                Text("HOW IT WORKS")
                    .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .subheadline))
                    .foregroundColor(.black)
                    .tracking(0)
                
                Text("When others draw\nnear you, you'll feel\na vibration.\nA moment of\nconnection.")
                    .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                    .tracking(-2.04)
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
                    .padding(.horizontal, 30)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .offset(y: -60)
            
            VStack(spacing: 20) {
                Text("TAP TO PROCEED.")
                    .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
            initializeScreen5Blobs()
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
                    Text("HOW IT WORKS")
                        .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .subheadline))
                        .foregroundColor(.black)
                        .tracking(0)
                    
                    Text("& That's it.\nNothing more.\nNothing less.")
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 280)
                        .padding(.horizontal, 30)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(y: -60)
                
                VStack(spacing: 20) {
                    Text("TAP TO PROCEED.")
                        .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
                            .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                            .tracking(-2.04)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 320)

                        Text("A SOFT REMINDER THIS SPACE IS HERE. COME WHEN YOU'RE READY. NO URGENCY. NO PRESSURE.\n\nJUST PRESENCE.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
                            .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
                            .foregroundColor(Color.black.opacity(0.5))
                            .multilineTextAlignment(.center)

                        Button(action: {
                            // Trigger haptic feedback
                            let impact = UIImpactFeedbackGenerator(style: .rigid)
                            impact.impactOccurred()
                            
                            requestNotificationPermission()
                        }) {
                            Text("ALLOW NOTIFICATIONS")
                                .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
                            .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                            .tracking(-2.04)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 320)

                        Text("CHOOSE A NAME. BE WHOEVER YOU WANT TO BE. OUR NAMES AND LABELS DON'T MATTER.\n\nWHAT MATTERS IS WE ARE HERE. NOW.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 280)
                            .lineSpacing(6)
                    }
                    .padding(.top, 80)
                    .padding(.horizontal, 30)

                    Spacer(minLength: 0)

                    VStack(spacing: 16) {
                        Text("THIS IS A MANDATORY STEP\n& IT CANNOT BE REVERSED.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
                            .foregroundColor(Color.black.opacity(0.5))
                            .multilineTextAlignment(.center)

                        Button(action: {
                            // Trigger haptic feedback
                            let impact = UIImpactFeedbackGenerator(style: .rigid)
                            impact.impactOccurred()
                            
                            saveUsername()
                        }) {
                            Text("CONFIRM YOUR NAME")
                                .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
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
    
    // MARK: - Screen 9 (Welcome)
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
                        // Sun icon image
                        Image("sunburst")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .accessibilityHidden(true)
                        
                        (Text("Welcome ")
                            .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                        +
                        Text(username)
                            .font(Font.custom("NanumMyeongjoBold", size: 34, relativeTo: .largeTitle))
                        +
                        Text(".\nTake a deep breath.\n\nThere is no rush.\nAll that matters is now.")
                            .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                        )
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.horizontal, 30)
                    }
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .onAppear {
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
        let blob = DemoBlob(
            startPosition: CGPoint(x: .random(in: 0.3...0.7), y: .random(in: 0.3...0.6)),
            startTime: currentTime,
            color: Color(red: 1.0, green: 0.4, blue: 0.7),
            size: 50,
            phase: .random(in: 0...(2 * .pi)),
            speedMultiplier: .random(in: 0.8...1.2)
        )
        screen4Blobs = [blob]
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
    
    let newX = max(0.15, min(0.85, blob.startPosition.x + offsetX))
    let newY = max(0.20, min(0.80, blob.startPosition.y + offsetY))
    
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
                .font(Font.custom("Miss Fajardose", size: 32, relativeTo: .title))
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
    private let holdDuration: CGFloat = 1.0
    private let buttonSize: CGFloat = 71
    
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
        
        // Initial haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            withAnimation(.easeOut(duration: 0.016)) {
                progress += 0.016 / holdDuration
            }
            
            // Smoother progressive haptics at 50% only
            if progress >= 0.5 && lastHapticProgress < 0.5 {
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                lastHapticProgress = 0.5
            }
            
            if progress >= 1.0 {
                // Final completion haptic
                let impact = UIImpactFeedbackGenerator(style: .medium)
                impact.impactOccurred()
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
            .font(Font.custom("NanumMyeongjo", size: 28, relativeTo: .title2))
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
                                .font(.title2)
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
                                .font(.title2)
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
            .font(.body)
            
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




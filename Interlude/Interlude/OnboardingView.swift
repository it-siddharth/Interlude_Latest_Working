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
    @Environment(\.dismiss) var dismiss
    
    private let onboardingManager = OnboardingManager.shared
    private let colorTheme: ColorThemeManager = {
        let theme = ColorThemeManager()
        // Warmer color palette for onboarding
        theme.colorA = Color(red: 1.0, green: 0.4, blue: 0.7)      // Warm pink/magenta
        theme.colorB = Color(red: 1.0, green: 0.6, blue: 0.45)     // Coral/peach
        theme.colorC = Color(red: 1.0, green: 0.85, blue: 0.5)     // Warm yellow
        theme.bgColor = Color(red: 0.25, green: 0.15, blue: 0.35)  // Warm deep purple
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
                        Screen3()
                    case 3:
                        Screen4()
                    case 4:
                        Screen5()
                    case 5:
                        Screen6()
                    case 6:
                        Screen7()
                    case 7:
                        Screen8()
                    case 8:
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
        }
        .background(TopSafeAreaReader())
        .onPreferenceChange(TopSafeAreaPreferenceKey.self) { newValue in
            topSafeAreaInset = newValue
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
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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
                
                // Content layer with wireframe spacing
                VStack(spacing: 0) {
                    // 60px gap after header
                    Spacer()
                        .frame(height: 60)
                    
                    // Hero image - EDGE TO EDGE (full width, ignoring safe areas)
                    Image("hero image")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: heroHeight)
                        .clipped()
                    
                    // 70px gap
                    Spacer()
                        .frame(height: 70)
                    
                    // Main text - full sentence
                    Text("What if connection\nrequired nothing but\nshowing up?")
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                        .tracking(-2.04)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 30)
                    
                    // 50px gap
                    Spacer()
                        .frame(height: 50)
                    
                    // Tap and hold component (text + button together)
                    VStack(spacing: 20) {
                        Text("TAP AND HOLD TO PROCEED.")
                            .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .caption))
                            .foregroundColor(.black)
                            .tracking(0)
                        
                        TapAndHoldButton(
                            isHolding: $isHoldingButton,
                            progress: $holdProgress,
                            onComplete: {
                                withAnimation {
                                    currentScreen += 1
                                }
                            }
                        )
                    }
                    
                    // 90px bottom padding
                    Spacer()
                        .frame(height: 90)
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
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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
                    
                    Text("Digital spaces feel cold.\nLet's make one warm.")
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
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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
                
                // Noise texture layer on top of trails
                NoiseTextureView(intensity: 0.15)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .blendMode(.overlay)
            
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
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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
                
                // Noise texture layer on top of trails
                NoiseTextureView(intensity: 0.15)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .blendMode(.overlay)
            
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
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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

                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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
                        Image("notif")
                            .resizable()
                            .scaledToFit()
                            .frame(width: min(geometry.size.width - 60, 320))
                            .accessibilityHidden(true)

                        Text("Notifications suck.\nThis app only has 1.")
                            .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                            .tracking(-2.04)
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 320)

                        Text("COME TO THIS APP WHENEVER.\nI HOPE YOU DO.\n\nBUT I ASK YOU COME TO THIS APP ONLY ONCE. COST OF COMMUNITY IS INCONVENIENCE SO ALLOW ME TO DISTURB YOU FOR A MOMENT OF SERENDIPITY.")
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

                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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

                        Text("Choose your moniker.\nBe who you want to be.")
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
                    
                    MeshGradientView(colorTheme: colorTheme, showSettings: .constant(false), showNoise: true, allowDrawing: false)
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
                
                VStack(spacing: 0) {
                    // Position content from top
                    Spacer()
                        .frame(height: 200)
                    
                    // Sun icon image
                    Image("sunburst")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .accessibilityHidden(true)
                    
                    Spacer()
                        .frame(height: 50)
                    
                    (Text("Welcome ")
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                    +
                    Text(username)
                        .font(Font.custom("NanumMyeongjoBold", size: 34, relativeTo: .largeTitle))
                    +
                    Text(".\nTake a deep breath.\n\nEverything's going\nto be okay.")
                        .font(Font.custom("NanumMyeongjo", size: 34, relativeTo: .largeTitle))
                    )
                    .tracking(-2.04)
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 30)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            // Wait 3 seconds, then dismiss immediately
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                onboardingManager.completeOnboarding()
                dismiss()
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
            // Left decorative image
            Image("left decor")
                .resizable()
                .scaledToFit()
                .frame(height: 11)
            
            Text("INTERLUDE")
                .font(Font.custom("IBMPlexMono-Medium", size: 14, relativeTo: .subheadline))
                .foregroundColor(.black)
                .tracking(0)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .allowsTightening(true)
            
            // Right decorative image
            Image("right decor")
                .resizable()
                .scaledToFit()
                .frame(height: 11)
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
    private let holdDuration: CGFloat = 1.5
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.black)
                .frame(width: 54, height: 54)
            
            // Arrow icon
            Image(systemName: "chevron.right")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.white)
            
            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.white, lineWidth: 3)
                .frame(width: 54, height: 54)
                .rotationEffect(.degrees(-90))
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
        
        // Trigger haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .rigid)
        impact.impactOccurred()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            progress += 0.02 / holdDuration
            if progress >= 1.0 {
                stopHolding()
                onComplete()
            }
        }
    }
    
    private func stopHolding() {
        isHolding = false
        timer?.invalidate()
        timer = nil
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

#Preview {
    OnboardingView()
}




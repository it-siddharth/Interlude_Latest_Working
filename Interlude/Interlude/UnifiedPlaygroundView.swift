//
//  UnifiedPlaygroundView.swift
//  Interlude
//
//  Unified playground combining all color, gradient, effects, and audio controls
//  DEBUG builds only
//

import SwiftUI

#if DEBUG

// MARK: - Effect Types (from EffectsPlaygroundView)

enum PlaygroundEffectType: String, CaseIterable {
    case rainbowTrail = "Rainbow Trail"
    case rippleBurst = "Ripple Burst"
    case liquidDrop = "Liquid Drop"
    case pixelateDissolve = "Pixelate Dissolve"
    case fireworkBurst = "Firework Burst"
    case starField = "Star Field"
    case particleExplosion = "Particle Explosion"
}

// MARK: - Trail Data Structure

struct PlaygroundTrail: Identifiable {
    let id = UUID()
    let position: CGPoint
    let birthTime: Double
    let effectType: PlaygroundEffectType
}

// MARK: - Unified Playground View

struct UnifiedPlaygroundView: View {
    @Environment(\.dismiss) var dismiss
    @State private var startTime = Date()
    
    // Color Theme
    @State private var colorTheme = ColorThemeManager()
    
    // Gradient Controls
    @State private var speed: CGFloat = 1.0
    @State private var intensity: CGFloat = 1.0
    @State private var scale: CGFloat = 1.0
    @State private var softness: CGFloat = 0.5
    @State private var noiseIntensity: CGFloat = 0.12
    
    // Trail System
    @State private var trails: [PlaygroundTrail] = []
    @State private var trailSize: CGFloat = 60.0
    @State private var trailBlur: CGFloat = 15.0
    @State private var trailColorMode: Int = 0 // 0=Rainbow, 1=Single, 2=Gradient
    @State private var trailBaseColor: Color = Color(red: 1.0, green: 0.3, blue: 0.8)
    @State private var trailSecondaryColor: Color = Color(red: 0.3, green: 0.8, blue: 1.0)
    
    // Effect Controls
    @State private var selectedEffect: PlaygroundEffectType = .rainbowTrail
    @State private var enableInterpolation: Bool = true
    @State private var lastTouchPosition: CGPoint? = nil
    private let interpolationThreshold: CGFloat = 0.02
    
    // Audio Controls
    @State private var audioEngine = MeditativeAudioEngine()
    @State private var lastTouchTime: TimeInterval = 0
    
    // UI State
    @State private var showControls: Bool = false
    @State private var showTestOnboarding: Bool = false
    
    // Section Expansion State
    @State private var gradientExpanded: Bool = false
    @State private var colorsExpanded: Bool = false
    @State private var effectsExpanded: Bool = true  // Default expanded for easy effect switching
    @State private var trailsExpanded: Bool = false
    @State private var audioExpanded: Bool = false
    @State private var devToolsExpanded: Bool = false
    
    var body: some View {
        TimelineView(.animation) { context in
            GeometryReader { geometry in
                let time = context.date.timeIntervalSince(startTime)
                
                ZStack {
                    // MARK: - Background Mesh Gradient
                    Color.white
                        .colorEffect(
                            ShaderLibrary.meshGradient(
                                .float2(geometry.size),
                                .float(time),
                                .float(speed),
                                .float(intensity),
                                .float(scale),
                                .float(softness),
                                .color(colorTheme.colorA),
                                .color(colorTheme.colorB),
                                .color(colorTheme.colorC),
                                .color(colorTheme.bgColor)
                            )
                        )
                        .ignoresSafeArea()
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    handleTouch(at: value.location, in: geometry.size, time: time)
                                }
                                .onEnded { _ in
                                    lastTouchPosition = nil
                                }
                        )
                    
                    // MARK: - Noise Texture Layer
                    NoiseTextureView(intensity: noiseIntensity)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .blendMode(.overlay)
                    
                    // MARK: - Effects Rendering Layer
                    Canvas { context, size in
                        renderEffect(context: context, size: size, time: time)
                    }
                    .allowsHitTesting(false)
                    
                    // MARK: - UI Overlay
                    VStack {
                        // Top bar
                        HStack {
                            // Close button
                            Button(action: {
                                audioEngine.stop()
                                dismiss()
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                    .frame(width: 48, height: 48)
                                    .background(Circle().fill(.ultraThinMaterial))
                            }
                            .padding(.leading, 20)
                            
                            Spacer()
                            
                            // Title
                            Text("PLAYGROUND")
                                .font(Font.custom("IBMPlexMono-Medium", size: 14))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            // Controls toggle
                            Button(action: {
                                withAnimation(.spring(response: 0.3)) {
                                    showControls.toggle()
                                }
                            }) {
                                Image(systemName: showControls ? "slider.horizontal.3" : "gearshape.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                                    .frame(width: 48, height: 48)
                                    .background(Circle().fill(.ultraThinMaterial))
                            }
                            .padding(.trailing, 20)
                        }
                        .padding(.top, 50)
                        
                        Spacer()
                        
                        // MARK: - Controls Panel
                        if showControls {
                            controlsPanel
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
            }
        }
        .onAppear {
            startTime = Date()
        }
        .onDisappear {
            audioEngine.stop()
        }
        .fullScreenCover(isPresented: $showTestOnboarding) {
            OnboardingView()
                .onDisappear {
                    OnboardingManager.shared.completeOnboarding()
                }
        }
    }
    
    // MARK: - Controls Panel
    
    private var controlsPanel: some View {
        ScrollView {
            VStack(spacing: 12) {
                // MARK: Gradient Section
                CollapsibleSection(
                    title: "Gradient",
                    icon: "waveform",
                    isExpanded: $gradientExpanded,
                    foregroundColor: .white
                ) {
                    VStack(spacing: 10) {
                        PlaygroundSlider(icon: "hare", label: "Speed", value: $speed, range: 0.0...3.0)
                        PlaygroundSlider(icon: "sun.max", label: "Opacity", value: $intensity, range: 0.0...1.5)
                        PlaygroundSlider(icon: "aspectratio", label: "Scale", value: $scale, range: 0.5...2.0)
                        PlaygroundSlider(icon: "circle.dotted", label: "Softness", value: $softness, range: 0.0...3.0)
                        PlaygroundSlider(icon: "aqi.low", label: "Noise", value: $noiseIntensity, range: 0.0...1.0)
                    }
                }
                
                // MARK: Colors Section
                CollapsibleSection(
                    title: "Colors",
                    icon: "paintpalette",
                    isExpanded: $colorsExpanded,
                    foregroundColor: .white
                ) {
                    VStack(spacing: 10) {
                        PlaygroundColorRow(label: "Color A", color: $colorTheme.colorA)
                        PlaygroundColorRow(label: "Color B", color: $colorTheme.colorB)
                        PlaygroundColorRow(label: "Color C", color: $colorTheme.colorC)
                        PlaygroundColorRow(label: "Background", color: $colorTheme.bgColor)
                    }
                }
                
                // MARK: Cursor Effects Section
                CollapsibleSection(
                    title: "Cursor Effects",
                    icon: "sparkles",
                    isExpanded: $effectsExpanded,
                    foregroundColor: .white
                ) {
                    VStack(spacing: 10) {
                        // Effect picker
                        HStack {
                            Text("Effect")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                            Spacer()
                            Picker("Effect", selection: $selectedEffect) {
                                ForEach(PlaygroundEffectType.allCases, id: \.self) { effect in
                                    Text(effect.rawValue).tag(effect)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.white)
                        }
                        
                        // Clear trails button
                        Button(action: {
                            trails.removeAll()
                        }) {
                            HStack {
                                Image(systemName: "trash")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.system(size: 14))
                                Text("Clear Trails")
                                    .foregroundColor(.white)
                                    .font(.system(size: 14))
                                Spacer()
                                Text("\(trails.count)")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.system(size: 12))
                            }
                            .padding(.vertical, 6)
                        }
                        
                        // Smooth trails toggle
                        HStack {
                            Image(systemName: "line.diagonal")
                                .foregroundColor(.white.opacity(0.7))
                                .font(.system(size: 14))
                            Text("Smooth Trails")
                                .foregroundColor(.white)
                                .font(.system(size: 14))
                            Spacer()
                            Toggle("", isOn: $enableInterpolation)
                                .labelsHidden()
                                .tint(.white.opacity(0.8))
                        }
                    }
                }
                
                // MARK: Trail Settings Section
                CollapsibleSection(
                    title: "Trail Settings",
                    icon: "scribble.variable",
                    isExpanded: $trailsExpanded,
                    foregroundColor: .white
                ) {
                    VStack(spacing: 10) {
                        PlaygroundSlider(icon: "circle.fill", label: "Size", value: $trailSize, range: 20.0...120.0)
                        PlaygroundSlider(icon: "aqi.medium", label: "Blur", value: $trailBlur, range: 0.0...30.0)
                        
                        // Color mode picker
                        Picker("Color Mode", selection: $trailColorMode) {
                            Text("Rainbow").tag(0)
                            Text("Single").tag(1)
                            Text("Gradient").tag(2)
                        }
                        .pickerStyle(.segmented)
                        
                        if trailColorMode == 1 {
                            PlaygroundColorRow(label: "Trail Color", color: $trailBaseColor)
                        } else if trailColorMode == 2 {
                            PlaygroundColorRow(label: "Start Color", color: $trailBaseColor)
                            PlaygroundColorRow(label: "End Color", color: $trailSecondaryColor)
                        }
                    }
                }
                
                // MARK: Audio Section
                CollapsibleSection(
                    title: "Audio",
                    icon: "music.note",
                    isExpanded: $audioExpanded,
                    foregroundColor: .white
                ) {
                    VStack(spacing: 10) {
                        // Play/pause
                        HStack {
                            Text("Meditative Audio")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Button(action: {
                                if audioEngine.isPlaying {
                                    audioEngine.pause()
                                } else {
                                    audioEngine.play()
                                }
                            }) {
                                Image(systemName: audioEngine.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.white)
                            }
                        }
                        
                        // Mode picker
                        HStack {
                            Text("Mode")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.8))
                            Spacer()
                            Picker("Audio Mode", selection: $audioEngine.currentMode) {
                                ForEach(MeditativeAudioMode.allCases, id: \.self) { mode in
                                    Text(mode.rawValue).tag(mode)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.white)
                        }
                        
                        // Master volume
                        PlaygroundSlider(
                            icon: "speaker.wave.2",
                            label: "Master",
                            value: Binding(
                                get: { CGFloat(audioEngine.masterVolume) },
                                set: { audioEngine.masterVolume = Float($0) }
                            ),
                            range: 0.0...1.0
                        )
                        
                        // Layer volumes (when applicable)
                        if audioEngine.currentMode == .ambientPads || audioEngine.currentMode == .dynamicGenerative {
                            PlaygroundSlider(
                                icon: "waveform",
                                label: "Drone",
                                value: Binding(
                                    get: { CGFloat(audioEngine.droneVolume) },
                                    set: { audioEngine.droneVolume = Float($0) }
                                ),
                                range: 0.0...1.0
                            )
                            
                            PlaygroundSlider(
                                icon: "waveform.path",
                                label: "Pads",
                                value: Binding(
                                    get: { CGFloat(audioEngine.padsVolume) },
                                    set: { audioEngine.padsVolume = Float($0) }
                                ),
                                range: 0.0...1.0
                            )
                        }
                        
                        // Touch response toggle
                        HStack {
                            Image(systemName: "hand.tap")
                                .foregroundColor(.white.opacity(0.7))
                                .font(.system(size: 14))
                            Text("Touch Response")
                                .foregroundColor(.white)
                                .font(.system(size: 14))
                            Spacer()
                            Toggle("", isOn: $audioEngine.dynamicResponseEnabled)
                                .labelsHidden()
                                .tint(.white.opacity(0.8))
                        }
                    }
                }
                
                // MARK: Developer Tools Section
                CollapsibleSection(
                    title: "Developer Tools",
                    icon: "hammer",
                    isExpanded: $devToolsExpanded,
                    foregroundColor: .white
                ) {
                    VStack(spacing: 10) {
                        // Send Test Notification
                        Button(action: {
                            OnboardingManager.shared.forceSendTestNotification()
                        }) {
                            HStack {
                                Image(systemName: "paperplane.fill")
                                    .foregroundColor(.white.opacity(0.7))
                                Text("Send Test Notification")
                                    .foregroundColor(.white)
                                    .font(.system(size: 14))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.system(size: 12))
                            }
                            .padding(.vertical, 8)
                        }
                        
                        // Test Onboarding
                        Button(action: {
                            OnboardingManager.shared.resetOnboarding()
                            showTestOnboarding = true
                        }) {
                            HStack {
                                Image(systemName: "play.circle")
                                    .foregroundColor(.white.opacity(0.7))
                                Text("Test Onboarding")
                                    .foregroundColor(.white)
                                    .font(.system(size: 14))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.system(size: 12))
                            }
                            .padding(.vertical, 8)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .frame(maxHeight: 400)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    // MARK: - Touch Handling
    
    func handleTouch(at location: CGPoint, in size: CGSize, time: Double) {
        let normalizedPosition = CGPoint(
            x: location.x / size.width,
            y: location.y / size.height
        )
        
        let absoluteTime = Date().timeIntervalSince1970
        
        // Interpolation for smooth trails
        if enableInterpolation, let lastPos = lastTouchPosition {
            let dx = normalizedPosition.x - lastPos.x
            let dy = normalizedPosition.y - lastPos.y
            let distance = sqrt(dx * dx + dy * dy)
            
            if distance > interpolationThreshold {
                let numPoints = Int(ceil(distance / interpolationThreshold))
                
                for i in 1...numPoints {
                    let t = CGFloat(i) / CGFloat(numPoints)
                    let interpolatedPosition = CGPoint(
                        x: lastPos.x + dx * t,
                        y: lastPos.y + dy * t
                    )
                    
                    let interpolatedTime = absoluteTime - Double(numPoints - i) * 0.008
                    
                    let newTrail = PlaygroundTrail(
                        position: interpolatedPosition,
                        birthTime: interpolatedTime,
                        effectType: selectedEffect
                    )
                    trails.append(newTrail)
                }
            } else {
                let newTrail = PlaygroundTrail(
                    position: normalizedPosition,
                    birthTime: absoluteTime,
                    effectType: selectedEffect
                )
                trails.append(newTrail)
            }
        } else {
            let newTrail = PlaygroundTrail(
                position: normalizedPosition,
                birthTime: absoluteTime,
                effectType: selectedEffect
            )
            trails.append(newTrail)
        }
        
        lastTouchPosition = normalizedPosition
        
        // Clean up old trails
        let maxLifetime: Double
        switch selectedEffect {
        case .rainbowTrail: maxLifetime = 3.0
        case .rippleBurst: maxLifetime = 2.0
        case .liquidDrop: maxLifetime = 2.5
        case .pixelateDissolve: maxLifetime = 3.0
        case .fireworkBurst: maxLifetime = 2.5
        case .starField: maxLifetime = 3.0
        case .particleExplosion: maxLifetime = 2.0
        }
        
        trails.removeAll { absoluteTime - $0.birthTime > maxLifetime }
        
        // Audio response
        if audioEngine.isPlaying && audioEngine.dynamicResponseEnabled {
            let touchInterval = time - lastTouchTime
            let velocity = Float(min(1.0, 1.0 / max(touchInterval, 0.01)))
            
            audioEngine.handleTouch(
                normalizedY: Float(normalizedPosition.y),
                normalizedX: Float(normalizedPosition.x),
                velocity: velocity
            )
            
            lastTouchTime = time
        }
    }
    
    // MARK: - Render Effects
    
    func renderEffect(context: GraphicsContext, size: CGSize, time: Double) {
        for trail in trails {
            let age = time - trail.birthTime
            
            switch trail.effectType {
            case .rainbowTrail:
                renderRainbowTrail(context: context, size: size, trail: trail, age: age, time: time)
            case .rippleBurst:
                renderRippleBurst(context: context, size: size, trail: trail, age: age)
            case .liquidDrop:
                renderLiquidDrop(context: context, size: size, trail: trail, age: age)
            case .pixelateDissolve:
                renderPixelateDissolve(context: context, size: size, trail: trail, age: age)
            case .fireworkBurst:
                renderFireworkBurst(context: context, size: size, trail: trail, age: age)
            case .starField:
                renderStarField(context: context, size: size, trail: trail, age: age)
            case .particleExplosion:
                renderParticleExplosion(context: context, size: size, trail: trail, age: age)
            }
        }
    }
    
    // MARK: - Effect Renderers
    
    func renderRainbowTrail(context: GraphicsContext, size: CGSize, trail: PlaygroundTrail, age: Double, time: Double) {
        let lifetime = 3.0
        let absoluteAge = Date().timeIntervalSince1970 - trail.birthTime
        guard absoluteAge < lifetime else { return }
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let progress = absoluteAge / lifetime
        let opacity = (1.0 - progress) * 0.8
        let baseSize: CGFloat = 50.0 * (trailSize / 60.0)
        let sizeMultiplier = max(1.0 - progress * 0.7, 0.3)
        let pointSize = baseSize * sizeMultiplier
        let baseBlur: CGFloat = 8.0 + (trailBlur - 15.0) * 0.5
        let blurRadius = baseBlur + progress * 12.0
        
        let pointColor: Color
        switch trailColorMode {
        case 0: // Rainbow
            let hue = fmod(trail.birthTime * 0.1 + Double(trail.position.x) * 0.3, 1.0)
            pointColor = Color(hue: hue, saturation: 0.8, brightness: 0.9)
        case 1: // Single
            pointColor = trailBaseColor
        case 2: // Gradient
            let gradientProgress = trail.position.x
            pointColor = Color(
                red: trailBaseColor.toRGB().r * (1 - gradientProgress) + trailSecondaryColor.toRGB().r * gradientProgress,
                green: trailBaseColor.toRGB().g * (1 - gradientProgress) + trailSecondaryColor.toRGB().g * gradientProgress,
                blue: trailBaseColor.toRGB().b * (1 - gradientProgress) + trailSecondaryColor.toRGB().b * gradientProgress
            )
        default:
            pointColor = trailBaseColor
        }
        
        let rect = CGRect(
            x: position.x - pointSize / 2,
            y: position.y - pointSize / 2,
            width: pointSize,
            height: pointSize
        )
        
        var localContext = context
        localContext.addFilter(.blur(radius: blurRadius))
        localContext.opacity = opacity
        localContext.fill(Path(ellipseIn: rect), with: .color(pointColor))
    }
    
    func renderRippleBurst(context: GraphicsContext, size: CGSize, trail: PlaygroundTrail, age: Double) {
        let lifetime = 2.0
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let numRings = 5
        let sizeScale = trailSize / 60.0
        
        for i in 0..<numRings {
            let ringDelay = Double(i) * 0.1
            let ringAge = max(0, age - ringDelay)
            let ringProgress = min(ringAge / (lifetime - ringDelay), 1.0)
            
            if ringProgress > 0 {
                let radius = (20.0 + ringProgress * 150.0) * sizeScale
                let opacity = (1.0 - ringProgress) * 0.6
                
                var localContext = context
                localContext.opacity = opacity
                localContext.addFilter(.blur(radius: trailBlur))
                
                let strokeWidth = (3.0 - ringProgress * 2.0) * sizeScale
                
                localContext.stroke(
                    Circle().path(in: CGRect(
                        x: position.x - radius,
                        y: position.y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )),
                    with: .color(.white),
                    lineWidth: max(strokeWidth, 0.5)
                )
            }
        }
    }
    
    func renderLiquidDrop(context: GraphicsContext, size: CGSize, trail: PlaygroundTrail, age: Double) {
        let lifetime = 2.5
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let bounceFreq = 4.0
        let dampening = exp(-progress * 3.0)
        let bounce = sin(progress * bounceFreq * .pi * 2) * dampening
        
        let width = trailSize * (1.0 + bounce * 0.3)
        let height = trailSize * (1.0 - bounce * 0.3)
        
        let opacity = 1.0 - progress
        
        var localContext = context
        localContext.opacity = opacity
        localContext.addFilter(.blur(radius: trailBlur))
        
        let rect = CGRect(
            x: position.x - width / 2,
            y: position.y - height / 2,
            width: width,
            height: height
        )
        
        localContext.fill(
            Ellipse().path(in: rect),
            with: .color(Color(hue: 0.6, saturation: 0.8, brightness: 0.9))
        )
    }
    
    func renderPixelateDissolve(context: GraphicsContext, size: CGSize, trail: PlaygroundTrail, age: Double) {
        let lifetime = 3.0
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let sizeScale = trailSize / 60.0
        
        if progress < 0.5 {
            let opacity = 1.0 - progress * 2.0 * 0.3
            
            var localContext = context
            localContext.opacity = opacity
            localContext.addFilter(.blur(radius: trailBlur))
            
            localContext.fill(
                Circle().path(in: CGRect(
                    x: position.x - trailSize / 2,
                    y: position.y - trailSize / 2,
                    width: trailSize,
                    height: trailSize
                )),
                with: .color(Color(hue: 0.8, saturation: 0.8, brightness: 0.9))
            )
        } else {
            let dissolveProgress = (progress - 0.5) * 2.0
            let opacity = 1.0 - dissolveProgress
            
            let gridSize = 4
            let pixelSize = trailSize / Double(gridSize)
            
            var localContext = context
            localContext.opacity = opacity
            localContext.addFilter(.blur(radius: trailBlur))
            
            for row in 0..<gridSize {
                for col in 0..<gridSize {
                    let hash = Double((row * gridSize + col) * 12345)
                    let randomAngle = hash.truncatingRemainder(dividingBy: .pi * 2)
                    let randomDist = (hash * 0.0001).truncatingRemainder(dividingBy: 1.0)
                    
                    let offset = dissolveProgress * 30.0 * sizeScale * randomDist
                    let offsetX = cos(randomAngle) * offset
                    let offsetY = sin(randomAngle) * offset
                    
                    let x = position.x - trailSize / 2 + Double(col) * pixelSize + offsetX
                    let y = position.y - trailSize / 2 + Double(row) * pixelSize + offsetY
                    
                    localContext.fill(
                        Rectangle().path(in: CGRect(
                            x: x,
                            y: y,
                            width: pixelSize * 0.8,
                            height: pixelSize * 0.8
                        )),
                        with: .color(Color(hue: 0.8, saturation: 0.8, brightness: 0.9))
                    )
                }
            }
        }
    }
    
    func renderFireworkBurst(context: GraphicsContext, size: CGSize, trail: PlaygroundTrail, age: Double) {
        let lifetime = 2.5
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let sizeScale = trailSize / 60.0
        
        if progress < 0.5 {
            let opacity = 1.0 - progress
            let blobSize = (40.0 + progress * 40.0) * sizeScale
            
            var localContext = context
            localContext.opacity = opacity
            localContext.addFilter(.blur(radius: trailBlur))
            
            localContext.fill(
                Circle().path(in: CGRect(
                    x: position.x - blobSize / 2,
                    y: position.y - blobSize / 2,
                    width: blobSize,
                    height: blobSize
                )),
                with: .color(Color(hue: 0.1, saturation: 0.9, brightness: 1.0))
            )
        } else {
            let burstProgress = (progress - 0.5) * 2.0
            let opacity = 1.0 - burstProgress
            
            let numParticles = 10
            
            var localContext = context
            localContext.opacity = opacity
            localContext.addFilter(.blur(radius: trailBlur))
            
            for i in 0..<numParticles {
                let angle = (Double(i) / Double(numParticles)) * .pi * 2.0
                let speed = (100.0 + Double(i % 3) * 20.0) * sizeScale
                let distance = burstProgress * speed
                
                let particleX = position.x + cos(angle) * distance
                let particleY = position.y + sin(angle) * distance
                
                let particleSize = (8.0 - burstProgress * 4.0) * sizeScale
                
                localContext.fill(
                    Circle().path(in: CGRect(
                        x: particleX - particleSize / 2,
                        y: particleY - particleSize / 2,
                        width: particleSize,
                        height: particleSize
                    )),
                    with: .color(Color(hue: Double(i) / Double(numParticles), saturation: 0.9, brightness: 1.0))
                )
            }
        }
    }
    
    func renderStarField(context: GraphicsContext, size: CGSize, trail: PlaygroundTrail, age: Double) {
        let lifetime = 3.0
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let numStars = 20
        let sizeScale = trailSize / 60.0
        
        var localContext = context
        localContext.addFilter(.blur(radius: trailBlur))
        
        for i in 0..<numStars {
            let hash = Double(trail.id.hashValue + i)
            let angle = (hash * 0.1).truncatingRemainder(dividingBy: .pi * 2)
            let initialRadius = (hash * 0.01).truncatingRemainder(dividingBy: 30.0 * sizeScale) + 10.0 * sizeScale
            let speed = (hash * 0.001).truncatingRemainder(dividingBy: 20.0) + 10.0
            
            let distance = initialRadius + progress * speed * sizeScale
            
            let starX = position.x + cos(angle) * distance
            let starY = position.y + sin(angle) * distance
            
            let twinkleSpeed = (hash * 0.0001).truncatingRemainder(dividingBy: 3.0) + 2.0
            let twinkle = (sin(age * twinkleSpeed) + 1.0) / 2.0
            
            let opacity = (1.0 - progress) * twinkle * 0.8
            let starSize = ((hash * 0.00001).truncatingRemainder(dividingBy: 3.0) + 2.0) * sizeScale
            
            localContext.opacity = opacity
            
            localContext.fill(
                Circle().path(in: CGRect(
                    x: starX - starSize / 2,
                    y: starY - starSize / 2,
                    width: starSize,
                    height: starSize
                )),
                with: .color(.white)
            )
        }
    }
    
    func renderParticleExplosion(context: GraphicsContext, size: CGSize, trail: PlaygroundTrail, age: Double) {
        let lifetime = 2.0
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let numParticles = 25
        let coalesceDuration = 0.5
        let sizeScale = trailSize / 60.0
        
        if progress < coalesceDuration / lifetime {
            let coalesceProgress = progress / (coalesceDuration / lifetime)
            
            var localContext = context
            localContext.addFilter(.blur(radius: trailBlur))
            
            for i in 0..<numParticles {
                let hash = Double(trail.id.hashValue + i * 7)
                let angle = (hash * 0.1).truncatingRemainder(dividingBy: .pi * 2)
                let startRadius = ((hash * 0.01).truncatingRemainder(dividingBy: 60.0) + 40.0) * sizeScale
                
                let currentRadius = startRadius * (1.0 - coalesceProgress)
                
                let particleX = position.x + cos(angle) * currentRadius
                let particleY = position.y + sin(angle) * currentRadius
                
                let particleSize = (4.0 + coalesceProgress * 2.0) * sizeScale
                let opacity = 0.8
                
                localContext.opacity = opacity
                
                localContext.fill(
                    Circle().path(in: CGRect(
                        x: particleX - particleSize / 2,
                        y: particleY - particleSize / 2,
                        width: particleSize,
                        height: particleSize
                    )),
                    with: .color(Color(hue: 0.55, saturation: 0.8, brightness: 0.9))
                )
            }
        } else {
            let fadeProgress = (progress - coalesceDuration / lifetime) / (1.0 - coalesceDuration / lifetime)
            let opacity = 1.0 - fadeProgress
            let blobSize = trailSize * (1.0 + fadeProgress * 0.5)
            
            var localContext = context
            localContext.opacity = opacity
            localContext.addFilter(.blur(radius: trailBlur + 5))
            
            localContext.fill(
                Circle().path(in: CGRect(
                    x: position.x - blobSize / 2,
                    y: position.y - blobSize / 2,
                    width: blobSize,
                    height: blobSize
                )),
                with: .color(Color(hue: 0.55, saturation: 0.8, brightness: 0.9))
            )
        }
    }
}

// MARK: - Helper Components

struct CollapsibleSection<Content: View>: View {
    let title: String
    let icon: String
    @Binding var isExpanded: Bool
    var foregroundColor: Color = .white
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(spacing: 0) {
            // Header row - tappable to expand/collapse
            HStack {
                Image(systemName: icon)
                    .foregroundColor(foregroundColor.opacity(0.7))
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(foregroundColor)
                Spacer()
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundColor(foregroundColor.opacity(0.5))
                    .font(.system(size: 12))
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring(response: 0.3)) {
                    isExpanded.toggle()
                }
            }
            
            if isExpanded {
                content
                    .padding(.bottom, 12)
            }
        }
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct PlaygroundSlider: View {
    let icon: String
    let label: String
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.white.opacity(0.7))
                .font(.system(size: 14))
                .frame(width: 20)
            Text("\(label): \(String(format: "%.2f", value))")
                .foregroundColor(.white)
                .font(.system(size: 14))
            Slider(value: $value, in: range)
                .tint(.white.opacity(0.8))
        }
    }
}

struct PlaygroundColorRow: View {
    let label: String
    @Binding var color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.white)
                .font(.system(size: 14))
            Spacer()
            ColorPicker("", selection: $color)
                .labelsHidden()
        }
    }
}

#Preview {
    UnifiedPlaygroundView()
}

#endif

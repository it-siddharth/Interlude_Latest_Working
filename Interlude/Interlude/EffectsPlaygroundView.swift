//
//  EffectsPlaygroundView.swift
//  Interlude
//
//  Effects testing playground for trail animations
//

import SwiftUI

enum EffectType: String, CaseIterable {
    case rainbowTrail = "Rainbow Trail"  // Matches production DrawingCanvasView style
    case rippleBurst = "Ripple Burst"
    case liquidDrop = "Liquid Drop"
    case pixelateDissolve = "Pixelate Dissolve"
    case fireworkBurst = "Firework Burst"
    case starField = "Star Field"
    case particleExplosion = "Particle Explosion"
}

struct EffectsPlaygroundView: View {
    @Environment(\.dismiss) var dismiss
    @State private var startTime = Date()
    @State private var selectedEffect: EffectType = .rainbowTrail  // Default to production style
    @State private var trails: [EffectTrail] = []
    @State private var colorTheme = ColorThemeManager()
    
    // Trail controls
    @State private var trailSize: CGFloat = 60.0
    @State private var trailBlur: CGFloat = 15.0
    @State private var noiseIntensity: CGFloat = 0.12
    
    // Audio controls
    @State private var audioEngine = MeditativeAudioEngine()
    @State private var showAudioControls: Bool = false
    @State private var lastTouchTime: TimeInterval = 0
    
    // Trail interpolation for smooth drawing (Issue #3 fix testing)
    @State private var lastTouchPosition: CGPoint? = nil
    @State private var enableInterpolation: Bool = true
    private let interpolationThreshold: CGFloat = 0.02 // Normalized distance threshold
    
    // UI visibility
    @State private var showEffectControls: Bool = false
    
    var body: some View {
        TimelineView(.animation) { context in
            GeometryReader { geometry in
                let time = context.date.timeIntervalSince(startTime)
                
                ZStack {
                    // Background gradient (non-interactive)
                    Color.white
                        .colorEffect(
                            ShaderLibrary.meshGradient(
                                .float2(geometry.size),
                                .float(time),
                                .float(1.0), // speed
                                .float(1.0), // intensity
                                .float(1.0), // scale
                                .float(0.5), // softness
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
                                    // Reset last touch position when gesture ends
                                    // This prevents interpolation across separate strokes
                                    lastTouchPosition = nil
                                }
                        )
                    
                    // Noise texture layer
                    NoiseTextureView(intensity: noiseIntensity)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .blendMode(.overlay)
                    
                    // Effects rendering layer
                    Canvas { context, size in
                        renderEffect(context: context, size: size, time: time)
                    }
                    .allowsHitTesting(false)
                    
                    // UI Overlay
                    VStack {
                        // Top bar with close button and effect picker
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
                            
                            // Controls toggle buttons
                            HStack(spacing: 12) {
                                // Effect controls toggle
                                Button(action: {
                                    withAnimation {
                                        showEffectControls.toggle()
                                        if showEffectControls {
                                            showAudioControls = false
                                        }
                                    }
                                }) {
                                    Image(systemName: showEffectControls ? "slider.horizontal.3" : "eye")
                                        .font(.system(size: 20))
                                        .foregroundColor(.white)
                                        .frame(width: 44, height: 44)
                                        .background(Circle().fill(.ultraThinMaterial))
                                }
                                
                                // Audio controls toggle
                                Button(action: {
                                    withAnimation {
                                        showAudioControls.toggle()
                                        if showAudioControls {
                                            showEffectControls = false
                                        }
                                    }
                                }) {
                                    Image(systemName: showAudioControls ? "music.note.list" : "music.note")
                                        .font(.system(size: 20))
                                        .foregroundColor(.white)
                                        .frame(width: 44, height: 44)
                                        .background(Circle().fill(.ultraThinMaterial))
                                }
                            }
                            .padding(.trailing, 20)
                        }
                        .padding(.top, 50)
                        
                        Spacer()
                        
                        // Controls at bottom (only show when toggled)
                        if showAudioControls || showEffectControls {
                            VStack(spacing: 12) {
                                // Audio Controls
                                if showAudioControls {
                                VStack(spacing: 12) {
                                    HStack {
                                        Text("Meditative Audio")
                                            .font(.system(size: 17, weight: .semibold))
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
                                                .font(.system(size: 32))
                                                .foregroundColor(.white)
                                        }
                                    }
                                    
                                    // Audio mode picker
                                    VStack(spacing: 8) {
                                        Text("Mode")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.8))
                                        
                                        Picker("Audio Mode", selection: $audioEngine.currentMode) {
                                            ForEach(MeditativeAudioMode.allCases, id: \.self) { mode in
                                                Text(mode.rawValue).tag(mode)
                                            }
                                        }
                                        .pickerStyle(.menu)
                                        .tint(.white)
                                    }
                                    
                                    // Master volume
                                    HStack {
                                        Image(systemName: "speaker.wave.2")
                                            .foregroundColor(.white.opacity(0.7))
                                            .frame(width: 20)
                                        Text("Master: \(String(format: "%.0f", audioEngine.masterVolume * 100))%")
                                            .foregroundColor(.white)
                                            .font(.system(size: 15))
                                        Spacer()
                                    }
                                    
                                    Slider(value: Binding(
                                        get: { Double(audioEngine.masterVolume) },
                                        set: { audioEngine.masterVolume = Float($0) }
                                    ), in: 0.0...1.0)
                                    .tint(.white.opacity(0.8))
                                    
                                    // Layer volumes (when applicable)
                                    if audioEngine.currentMode == .ambientPads || audioEngine.currentMode == .dynamicGenerative {
                                        HStack {
                                            Image(systemName: "waveform")
                                                .foregroundColor(.white.opacity(0.7))
                                                .frame(width: 20)
                                            Text("Drone: \(String(format: "%.0f", audioEngine.droneVolume * 100))%")
                                                .foregroundColor(.white)
                                                .font(.system(size: 15))
                                            Spacer()
                                        }
                                        
                                        Slider(value: Binding(
                                            get: { Double(audioEngine.droneVolume) },
                                            set: { audioEngine.droneVolume = Float($0) }
                                        ), in: 0.0...1.0)
                                        .tint(.white.opacity(0.8))
                                        
                                        HStack {
                                            Image(systemName: "waveform.path")
                                                .foregroundColor(.white.opacity(0.7))
                                                .frame(width: 20)
                                            Text("Pads: \(String(format: "%.0f", audioEngine.padsVolume * 100))%")
                                                .foregroundColor(.white)
                                                .font(.system(size: 15))
                                            Spacer()
                                        }
                                        
                                        Slider(value: Binding(
                                            get: { Double(audioEngine.padsVolume) },
                                            set: { audioEngine.padsVolume = Float($0) }
                                        ), in: 0.0...1.0)
                                        .tint(.white.opacity(0.8))
                                    }
                                    
                                    // Dynamic response toggle
                                    HStack {
                                        Image(systemName: "hand.tap")
                                            .foregroundColor(.white.opacity(0.7))
                                            .frame(width: 20)
                                        Text("Touch Response")
                                            .foregroundColor(.white)
                                            .font(.system(size: 15))
                                        Spacer()
                                        Toggle("", isOn: $audioEngine.dynamicResponseEnabled)
                                            .labelsHidden()
                                            .tint(.white.opacity(0.8))
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 15)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.ultraThinMaterial)
                                )
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                                }
                                
                                // Effect Controls
                                if showEffectControls {
                                    VStack(spacing: 10) {
                                        // Compact effect picker
                                        HStack {
                                            Text("Effect")
                                                .font(.system(size: 15))
                                                .foregroundColor(.white)
                                            Spacer()
                                            Picker("Effect", selection: $selectedEffect) {
                                                ForEach(EffectType.allCases, id: \.self) { effect in
                                                    Text(effect.rawValue).tag(effect)
                                                }
                                            }
                                            .pickerStyle(.menu)
                                            .tint(.white)
                                        }
                                        
                                        Divider()
                                            .background(Color.white.opacity(0.3))
                                        
                                        // Trail Interpolation toggle (Issue #3 fix testing)
                                        HStack {
                                            Image(systemName: "line.diagonal")
                                                .foregroundColor(.white.opacity(0.7))
                                                .font(.system(size: 12))
                                            Text("Smooth Trails")
                                                .foregroundColor(.white)
                                                .font(.system(size: 12))
                                            Spacer()
                                            Toggle("", isOn: $enableInterpolation)
                                                .labelsHidden()
                                                .tint(.white.opacity(0.8))
                                        }
                                        
                                        // Compact trail size
                                        HStack {
                                            Image(systemName: "circle.fill")
                                                .foregroundColor(.white.opacity(0.7))
                                                .font(.system(size: 12))
                                            Text("Size: \(String(format: "%.0f", trailSize))")
                                                .foregroundColor(.white)
                                                .font(.system(size: 12))
                                            Slider(value: $trailSize, in: 20.0...120.0)
                                                .tint(.white.opacity(0.8))
                                        }
                                        
                                        // Compact trail blur
                                        HStack {
                                            Image(systemName: "aqi.medium")
                                                .foregroundColor(.white.opacity(0.7))
                                                .font(.system(size: 12))
                                            Text("Blur: \(String(format: "%.0f", trailBlur))")
                                                .foregroundColor(.white)
                                                .font(.system(size: 12))
                                            Slider(value: $trailBlur, in: 0.0...30.0)
                                                .tint(.white.opacity(0.8))
                                        }
                                        
                                        // Compact noise
                                        HStack {
                                            Image(systemName: "aqi.low")
                                                .foregroundColor(.white.opacity(0.7))
                                                .font(.system(size: 12))
                                            Text("Noise: \(String(format: "%.2f", noiseIntensity))")
                                                .foregroundColor(.white)
                                                .font(.system(size: 12))
                                            Slider(value: $noiseIntensity, in: 0.0...1.0)
                                                .tint(.white.opacity(0.8))
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.ultraThinMaterial)
                                    )
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
        }
        .onAppear {
            startTime = Date()
        }
        .onDisappear {
            // Clean up audio engine when leaving playground
            audioEngine.stop()
        }
    }
    
    // MARK: - Touch Handling
    
    func handleTouch(at location: CGPoint, in size: CGSize, time: Double) {
        let normalizedPosition = CGPoint(
            x: location.x / size.width,
            y: location.y / size.height
        )
        
        // Use absolute time for birthTime to ensure proper age-based fading
        // The TimelineView's `time` can be stale during gestures, causing all points
        // to have similar birthTimes and no progressive fade while drawing
        let absoluteTime = Date().timeIntervalSince1970
        
        // Interpolation for smooth trails (Issue #3 fix)
        // If we have a previous position and interpolation is enabled, generate intermediate points
        if enableInterpolation, let lastPos = lastTouchPosition {
            let dx = normalizedPosition.x - lastPos.x
            let dy = normalizedPosition.y - lastPos.y
            let distance = sqrt(dx * dx + dy * dy)
            
            // Only interpolate if distance exceeds threshold (fast movement)
            if distance > interpolationThreshold {
                // Calculate how many points to interpolate
                let numPoints = Int(ceil(distance / interpolationThreshold))
                
                // Generate intermediate points (excluding start, including end)
                for i in 1...numPoints {
                    let t = CGFloat(i) / CGFloat(numPoints)
                    let interpolatedPosition = CGPoint(
                        x: lastPos.x + dx * t,
                        y: lastPos.y + dy * t
                    )
                    
                    // Interpolate time as well for smooth age-based rendering
                    let interpolatedTime = absoluteTime - Double(numPoints - i) * 0.008 // ~8ms per point
                    
                    let newTrail = EffectTrail(
                        position: interpolatedPosition,
                        birthTime: interpolatedTime,
                        effectType: selectedEffect
                    )
                    trails.append(newTrail)
                }
            } else {
                // Distance is small enough, just add the point directly
                let newTrail = EffectTrail(
                    position: normalizedPosition,
                    birthTime: absoluteTime,
                    effectType: selectedEffect
                )
                trails.append(newTrail)
            }
        } else {
            // First touch or interpolation disabled - add point directly
            let newTrail = EffectTrail(
                position: normalizedPosition,
                birthTime: absoluteTime,
                effectType: selectedEffect
            )
            trails.append(newTrail)
        }
        
        // Update last touch position for next interpolation
        lastTouchPosition = normalizedPosition
        
        // Clean up old trails based on TIME only (no count limit)
        // This allows proper progressive fading - old points fade and disappear naturally
        // Count-based cleanup was causing "fixed snake" behavior by removing points too early
        let maxLifetime: Double
        switch selectedEffect {
        case .rainbowTrail: maxLifetime = 3.0  // Matches production 3-second fade
        case .rippleBurst: maxLifetime = 2.0
        case .liquidDrop: maxLifetime = 2.5
        case .pixelateDissolve: maxLifetime = 3.0
        case .fireworkBurst: maxLifetime = 2.5
        case .starField: maxLifetime = 3.0
        case .particleExplosion: maxLifetime = 2.0
        }
        
        trails.removeAll { absoluteTime - $0.birthTime > maxLifetime }
        
        // Pass touch to audio engine for dynamic response
        if audioEngine.isPlaying && audioEngine.dynamicResponseEnabled {
            // Calculate velocity based on time between touches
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
    
    // MARK: - Effect 0: Rainbow Trail (Production Style)
    // This matches the DrawingCanvasView trail rendering exactly
    // Key visual effects: opacity fade + size shrink + blur increase towards tail
    
    func renderRainbowTrail(context: GraphicsContext, size: CGSize, trail: EffectTrail, age: Double, time: Double) {
        let lifetime = 3.0
        
        // Use absolute time for age calculation to ensure proper fading while drawing
        let absoluteAge = Date().timeIntervalSince1970 - trail.birthTime
        guard absoluteAge < lifetime else { return }
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        // Calculate progress (0 = new, 1 = about to disappear)
        let progress = absoluteAge / lifetime
        
        // 1. OPACITY: Fade out over 3 seconds (0.8 → 0)
        let opacity = (1.0 - progress) * 0.8
        
        // 2. SIZE: Shrink towards tail (100% → 30% of base size)
        let baseSize: CGFloat = 50.0 * (trailSize / 60.0)
        let sizeMultiplier = max(1.0 - progress * 0.7, 0.3) // Shrink to 30% min
        let pointSize = baseSize * sizeMultiplier
        
        // 3. BLUR: Increase towards tail (8pt → 20pt)
        let baseBlur: CGFloat = 8.0 + (trailBlur - 15.0) * 0.5
        let blurRadius = baseBlur + progress * 12.0 // More blur as it fades
        
        // Rainbow color based on time + position (matches production)
        let hue = fmod(trail.birthTime * 0.1 + Double(trail.position.x) * 0.3, 1.0)
        let pointColor = Color(hue: hue, saturation: 0.8, brightness: 0.9)
        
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
    
    // MARK: - Effect 1: Ripple Burst
    
    func renderRippleBurst(context: GraphicsContext, size: CGSize, trail: EffectTrail, age: Double) {
        let lifetime = 2.0
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let numRings = 5
        let sizeScale = trailSize / 60.0 // Normalize to base size
        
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
    
    // MARK: - Effect 2: Liquid Drop
    
    func renderLiquidDrop(context: GraphicsContext, size: CGSize, trail: EffectTrail, age: Double) {
        let lifetime = 2.5
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        // Bouncy deformation using elastic ease-out
        let bounceFreq = 4.0
        let dampening = exp(-progress * 3.0)
        let bounce = sin(progress * bounceFreq * .pi * 2) * dampening
        
        let sizeScale = trailSize / 60.0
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
    
    // MARK: - Effect 3: Pixelate Dissolve
    
    func renderPixelateDissolve(context: GraphicsContext, size: CGSize, trail: EffectTrail, age: Double) {
        let lifetime = 3.0
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let sizeScale = trailSize / 60.0
        
        if progress < 0.5 {
            // First half: solid circle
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
            // Second half: break into pixels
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
    
    // MARK: - Effect 4: Firework Burst
    
    func renderFireworkBurst(context: GraphicsContext, size: CGSize, trail: EffectTrail, age: Double) {
        let lifetime = 2.5
        let progress = min(age / lifetime, 1.0)
        
        let position = CGPoint(
            x: trail.position.x * size.width,
            y: trail.position.y * size.height
        )
        
        let sizeScale = trailSize / 60.0
        
        if progress < 0.5 {
            // First half: single blob growing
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
            // Second half: explode into particles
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
    
    // MARK: - Effect 5: Star Field
    
    func renderStarField(context: GraphicsContext, size: CGSize, trail: EffectTrail, age: Double) {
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
            
            // Twinkling effect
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
    
    // MARK: - Effect 6: Particle Explosion
    
    func renderParticleExplosion(context: GraphicsContext, size: CGSize, trail: EffectTrail, age: Double) {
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
            // Particles moving inward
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
            // Merged blob fading out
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

// MARK: - Trail Data Structure

struct EffectTrail: Identifiable {
    let id = UUID()
    let position: CGPoint
    let birthTime: Double
    let effectType: EffectType
}

#Preview {
    EffectsPlaygroundView()
}


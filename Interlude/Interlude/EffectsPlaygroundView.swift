//
//  EffectsPlaygroundView.swift
//  Interlude
//
//  Effects testing playground for trail animations
//

import SwiftUI

enum EffectType: String, CaseIterable {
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
    @State private var selectedEffect: EffectType = .rippleBurst
    @State private var trails: [EffectTrail] = []
    @State private var colorTheme = ColorThemeManager()
    
    // Trail controls
    @State private var trailSize: CGFloat = 60.0
    @State private var trailBlur: CGFloat = 15.0
    @State private var noiseIntensity: CGFloat = 0.15
    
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
                        }
                        .padding(.top, 50)
                        
                        Spacer()
                        
                        // Controls at bottom
                        VStack(spacing: 15) {
                            // Effect picker
                            VStack(spacing: 8) {
                                Text("Effect Type")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))
                                
                                Picker("Effect", selection: $selectedEffect) {
                                    ForEach(EffectType.allCases, id: \.self) { effect in
                                        Text(effect.rawValue).tag(effect)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.ultraThinMaterial)
                                )
                            }
                            
                            // Trail parameters
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "circle.fill")
                                        .foregroundColor(.white.opacity(0.7))
                                        .frame(width: 20)
                                    Text("Size: \(String(format: "%.0f", trailSize))")
                                        .foregroundColor(.white)
                                        .font(.subheadline)
                                    Spacer()
                                }
                                
                                Slider(value: $trailSize, in: 20.0...120.0)
                                    .tint(.white.opacity(0.8))
                                
                                HStack {
                                    Image(systemName: "aqi.medium")
                                        .foregroundColor(.white.opacity(0.7))
                                        .frame(width: 20)
                                    Text("Blur: \(String(format: "%.0f", trailBlur))")
                                        .foregroundColor(.white)
                                        .font(.subheadline)
                                    Spacer()
                                }
                                
                                Slider(value: $trailBlur, in: 0.0...30.0)
                                    .tint(.white.opacity(0.8))
                                
                                HStack {
                                    Image(systemName: "aqi.low")
                                        .foregroundColor(.white.opacity(0.7))
                                        .frame(width: 20)
                                    Text("Noise: \(String(format: "%.2f", noiseIntensity))")
                                        .foregroundColor(.white)
                                        .font(.subheadline)
                                    Spacer()
                                }
                                
                                Slider(value: $noiseIntensity, in: 0.0...1.0)
                                    .tint(.white.opacity(0.8))
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 15)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.ultraThinMaterial)
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 50)
                    }
                }
            }
        }
        .onAppear {
            startTime = Date()
        }
    }
    
    // MARK: - Touch Handling
    
    func handleTouch(at location: CGPoint, in size: CGSize, time: Double) {
        let normalizedPosition = CGPoint(
            x: location.x / size.width,
            y: location.y / size.height
        )
        
        let newTrail = EffectTrail(
            position: normalizedPosition,
            birthTime: time,
            effectType: selectedEffect
        )
        
        trails.append(newTrail)
        
        // Keep max 50 trails
        if trails.count > 50 {
            trails.removeFirst()
        }
        
        // Clean up old trails (different lifetimes per effect)
        let maxLifetime: Double
        switch selectedEffect {
        case .rippleBurst: maxLifetime = 2.0
        case .liquidDrop: maxLifetime = 2.5
        case .pixelateDissolve: maxLifetime = 3.0
        case .fireworkBurst: maxLifetime = 2.5
        case .starField: maxLifetime = 3.0
        case .particleExplosion: maxLifetime = 2.0
        }
        
        trails.removeAll { time - $0.birthTime > maxLifetime }
    }
    
    // MARK: - Render Effects
    
    func renderEffect(context: GraphicsContext, size: CGSize, time: Double) {
        for trail in trails {
            let age = time - trail.birthTime
            
            switch trail.effectType {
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


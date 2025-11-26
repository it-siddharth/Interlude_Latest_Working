//
//  MeshGradientView.swift
//  Interlude
//

import SwiftUI
import UIKit

struct MeshGradientView: View {
    @State private var startTime = Date()
    @Bindable var colorTheme: ColorThemeManager
    
    // Gradient Controls
    @State private var speed: CGFloat = 1.0
    @State private var intensity: CGFloat = 1.0
    @State private var scale: CGFloat = 1.0
    @State private var softness: CGFloat = 0.5
    @State private var noiseIntensity: CGFloat = 0.12
    
    // Trail System
    @State private var trails: [TrailBlob] = []
    @State private var enableTrails: Bool = true
    @State private var trailSize: CGFloat = 60.0
    @State private var trailBlur: CGFloat = 15.0
    @State private var trailColorMode: Int = 0 // 0=Rainbow, 1=Single, 2=Gradient
    @State private var trailBaseColor: Color = Color(red: 1.0, green: 0.3, blue: 0.8)
    @State private var trailSecondaryColor: Color = Color(red: 0.3, green: 0.8, blue: 1.0)
    @State private var lastTouchPosition: CGPoint = .zero
    @State private var lastTouchTime: Date = Date()
    
    // UI
    @Binding var showSettings: Bool
    
    #if DEBUG
    @State private var showPlayground: Bool = false
    @State private var showTestOnboarding: Bool = false
    #endif
    
    // Control whether to show noise layer and trails
    var showNoise: Bool = true
    var allowDrawing: Bool = true
    
    var body: some View {
        TimelineView(.animation) { context in
            GeometryReader { geometry in
                let time = context.date.timeIntervalSince(startTime)
                
                ZStack {
                    // Gradient layer with integrated background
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
                        .if(allowDrawing) { view in
                            view.gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        if enableTrails {
                                            handleTouch(at: value.location, in: geometry.size, time: time)
                                        }
                                    }
                            )
                        }
                    
                    // Noise texture layer
                    if showNoise {
                        NoiseTextureView(intensity: noiseIntensity)
                            .ignoresSafeArea()
                            .allowsHitTesting(false)
                            .blendMode(.overlay)
                    }
                    
                    // Trail layer
                    if enableTrails && allowDrawing {
                        Canvas { context, size in
                            for (index, trail) in trails.enumerated() {
                                let age = min(1.0, (time - trail.birthTime) / 2.0)
                                let opacity = 1.0 - age
                                
                                if opacity > 0.01 {
                                    let position = CGPoint(
                                        x: trail.position.x * size.width,
                                        y: trail.position.y * size.height
                                    )
                                    
                                    let trailColor = getTrailColor(index: index, position: trail.position, time: time)
                                    
                                    let blobSize = trailSize * (0.5 + opacity * 0.5)
                                    
                                    context.opacity = opacity
                                    context.fill(
                                        Circle().path(in: CGRect(
                                            x: position.x - blobSize / 2,
                                            y: position.y - blobSize / 2,
                                            width: blobSize,
                                            height: blobSize
                                        )),
                                        with: .color(trailColor)
                                    )
                                }
                            }
                        }
                        .blur(radius: trailBlur)
                        .blendMode(.screen)
                        .allowsHitTesting(false)
                    }
                }
            }
        }
        .onAppear {
            startTime = Date()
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
        .sheet(isPresented: $showPlayground) {
            EffectsPlaygroundView()
        }
        .fullScreenCover(isPresented: $showTestOnboarding) {
            OnboardingView()
                .onDisappear {
                    // Restore completed state after testing
                    OnboardingManager.shared.completeOnboarding()
                }
        }
        #endif
    }
    
    // MARK: - Trail Helper Functions
    
    func handleTouch(at location: CGPoint, in size: CGSize, time: Double) {
        let normalizedPosition = CGPoint(
            x: location.x / size.width,
            y: location.y / size.height
        )
        
        // Check if moved enough from last position
        let distance = hypot(
            normalizedPosition.x - lastTouchPosition.x,
            normalizedPosition.y - lastTouchPosition.y
        )
        
        if distance > 0.01 {
            let newTrail = TrailBlob(
                position: normalizedPosition,
                birthTime: time
            )
            
            trails.append(newTrail)
            
            // Keep max 30 trails
            if trails.count > 30 {
                trails.removeFirst()
            }
            
            lastTouchPosition = normalizedPosition
        }
        
        // Clean up old trails
        trails.removeAll { time - $0.birthTime > 2.0 }
    }
    
    func getTrailColor(index: Int, position: CGPoint, time: Double) -> Color {
        switch trailColorMode {
        case 0: // Rainbow
            let hue = fmod(time * 0.1 + Double(position.x) * 0.3, 1.0)
            return Color(hue: hue, saturation: 0.8, brightness: 0.9)
        case 1: // Single
            return trailBaseColor
        case 2: // Gradient
            let progress = Double(index) / Double(max(trails.count - 1, 1))
            return Color(
                red: trailBaseColor.toRGB().r * (1 - progress) + trailSecondaryColor.toRGB().r * progress,
                green: trailBaseColor.toRGB().g * (1 - progress) + trailSecondaryColor.toRGB().g * progress,
                blue: trailBaseColor.toRGB().b * (1 - progress) + trailSecondaryColor.toRGB().b * progress
            )
        default:
            return trailBaseColor
        }
    }
}

// MARK: - Trail Data

struct TrailBlob {
    let position: CGPoint
    let birthTime: Double
}

// MARK: - View Extension for Conditional Modifiers

extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - Color Extension

extension Color {
    func toRGB() -> (r: Double, g: Double, b: Double) {
        guard let components = UIColor(self).cgColor.components else {
            return (0, 0, 0)
        }
        
        if components.count >= 3 {
            return (Double(components[0]), Double(components[1]), Double(components[2]))
        } else if components.count == 2 {
            // Grayscale
            return (Double(components[0]), Double(components[0]), Double(components[0]))
        }
        
        return (0, 0, 0)
    }
}

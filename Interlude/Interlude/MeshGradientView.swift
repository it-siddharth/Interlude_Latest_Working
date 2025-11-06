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
    @State private var noiseIntensity: CGFloat = 0.15
    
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
    @State private var showPlayground: Bool = false
    @State private var showTestOnboarding: Bool = false
    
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
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    if enableTrails {
                                        handleTouch(at: value.location, in: geometry.size, time: time)
                                    }
                                }
                        )
                    
                    // Noise texture layer
                    NoiseTextureView(intensity: noiseIntensity)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .blendMode(.overlay)
                    
                    // Trail layer
                    if enableTrails {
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
                    
                    // Settings panel
                    if showSettings {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 25) {
                                Text("Controls")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                // MARK: - Gradient Parameters
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Gradient")
                                        .font(.headline)
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    ParameterSlider(
                                        icon: "hare",
                                        label: "Speed",
                                        value: $speed,
                                        range: 0.0...3.0
                                    )
                                    
                                    ParameterSlider(
                                        icon: "sun.max",
                                        label: "Opacity",
                                        value: $intensity,
                                        range: 0.0...1.5
                                    )
                                    
                                    ParameterSlider(
                                        icon: "aspectratio",
                                        label: "Scale",
                                        value: $scale,
                                        range: 0.5...2.0
                                    )
                                    
                                    ParameterSlider(
                                        icon: "circle.dotted",
                                        label: "Softness",
                                        value: $softness,
                                        range: 0.0...3.0
                                    )
                                    
                                    ParameterSlider(
                                        icon: "aqi.low",
                                        label: "Noise",
                                        value: $noiseIntensity,
                                        range: 0.0...1.0
                                    )
                                }
                                
                                Divider().background(Color.white.opacity(0.3))
                                
                                // MARK: - Colors
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Colors")
                                        .font(.headline)
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    ColorRow(label: "Color A", color: $colorTheme.colorA)
                                    ColorRow(label: "Color B", color: $colorTheme.colorB)
                                    ColorRow(label: "Color C", color: $colorTheme.colorC)
                                    ColorRow(label: "Background", color: $colorTheme.bgColor)
                                }
                                
                                Divider().background(Color.white.opacity(0.3))
                                
                                // MARK: - Trail System
                                VStack(alignment: .leading, spacing: 15) {
                                    HStack {
                                        Text("Touch Trails")
                                            .font(.headline)
                                            .foregroundColor(.white.opacity(0.7))
                                        Spacer()
                                        Toggle("", isOn: $enableTrails)
                                            .labelsHidden()
                                            .tint(.white.opacity(0.8))
                                    }
                                    
                                    if enableTrails {
                                        ParameterSlider(
                                            icon: "circle.fill",
                                            label: "Size",
                                            value: $trailSize,
                                            range: 20.0...120.0
                                        )
                                        
                                        ParameterSlider(
                                            icon: "aqi.medium",
                                            label: "Blur",
                                            value: $trailBlur,
                                            range: 0.0...30.0
                                        )
                                        
                                        Picker("Color Mode", selection: $trailColorMode) {
                                            Text("Rainbow").tag(0)
                                            Text("Single").tag(1)
                                            Text("Gradient").tag(2)
                                        }
                                        .pickerStyle(.segmented)
                                        .tint(.white.opacity(0.8))
                                        
                                        if trailColorMode == 1 {
                                            ColorRow(label: "Trail Color", color: $trailBaseColor)
                                        } else if trailColorMode == 2 {
                                            ColorRow(label: "Start Color", color: $trailBaseColor)
                                            ColorRow(label: "End Color", color: $trailSecondaryColor)
                                        }
                                    }
                                }
                                
                                Divider().background(Color.white.opacity(0.3))
                                
                                // MARK: - Effects Playground
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Developer Tools")
                                        .font(.headline)
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Button(action: {
                                        OnboardingManager.shared.forceSendTestNotification()
                                    }) {
                                        HStack {
                                            Image(systemName: "paperplane.fill")
                                                .foregroundColor(.white.opacity(0.7))
                                            Text("Send Test Notification")
                                                .foregroundColor(.white)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.white.opacity(0.5))
                                                .font(.caption)
                                        }
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color.white.opacity(0.1))
                                        )
                                    }

                                    Button(action: {
                                        showPlayground = true
                                    }) {
                                        HStack {
                                            Image(systemName: "wand.and.stars")
                                                .foregroundColor(.white.opacity(0.7))
                                            Text("Open Effects Playground")
                                                .foregroundColor(.white)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.white.opacity(0.5))
                                                .font(.caption)
                                        }
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color.white.opacity(0.1))
                                        )
                                    }
                                    
                                    Button(action: {
                                        OnboardingManager.shared.resetOnboarding()
                                        showTestOnboarding = true
                                    }) {
                                        HStack {
                                            Image(systemName: "play.circle")
                                                .foregroundColor(.white.opacity(0.7))
                                            Text("Test Onboarding")
                                                .foregroundColor(.white)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.white.opacity(0.5))
                                                .font(.caption)
                                        }
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color.white.opacity(0.1))
                                        )
                                    }
                                }
                            }
                            .padding(30)
                        }
                        .frame(maxHeight: 500)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .padding()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
        }
        .onAppear {
            startTime = Date()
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

// MARK: - Helper Components

struct ParameterSlider: View {
    let icon: String
    let label: String
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.white.opacity(0.7))
                    .frame(width: 20)
                Text("\(label): \(String(format: "%.2f", value))")
                    .foregroundColor(.white)
                Spacer()
            }
            .font(.subheadline)
            
            Slider(value: $value, in: range)
                .tint(.white.opacity(0.8))
        }
    }
}

struct ColorRow: View {
    let label: String
    @Binding var color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.white)
            Spacer()
            ColorPicker("", selection: $color)
                .labelsHidden()
        }
    }
}

// MARK: - Trail Data

struct TrailBlob {
    let position: CGPoint
    let birthTime: Double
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

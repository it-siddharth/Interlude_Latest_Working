//
//  SettingsView.swift
//  Interlude
//
//  Full-page settings and controls view
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var colorTheme: ColorThemeManager
    
    // Gradient Controls
    @Binding var speed: CGFloat
    @Binding var intensity: CGFloat
    @Binding var scale: CGFloat
    @Binding var softness: CGFloat
    @Binding var noiseIntensity: CGFloat
    
    // Trail System
    @Binding var enableTrails: Bool
    @Binding var trailSize: CGFloat
    @Binding var trailBlur: CGFloat
    @Binding var trailColorMode: Int
    @Binding var trailBaseColor: Color
    @Binding var trailSecondaryColor: Color
    
    @State private var showPlayground: Bool = false
    @State private var showTestOnboarding: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                colorTheme.bgColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        // MARK: - Gradient Parameters
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Gradient")
                                .font(.system(size: 22, weight: .bold))
                                .fontWeight(.bold)
                                .foregroundColor(colorTheme.foregroundColor)
                            
                            ParameterSlider(
                                icon: "hare",
                                label: "Speed",
                                value: $speed,
                                range: 0.0...3.0,
                                foregroundColor: colorTheme.foregroundColor
                            )
                            
                            ParameterSlider(
                                icon: "sun.max",
                                label: "Opacity",
                                value: $intensity,
                                range: 0.0...1.5,
                                foregroundColor: colorTheme.foregroundColor
                            )
                            
                            ParameterSlider(
                                icon: "aspectratio",
                                label: "Scale",
                                value: $scale,
                                range: 0.5...2.0,
                                foregroundColor: colorTheme.foregroundColor
                            )
                            
                            ParameterSlider(
                                icon: "circle.dotted",
                                label: "Softness",
                                value: $softness,
                                range: 0.0...3.0,
                                foregroundColor: colorTheme.foregroundColor
                            )
                            
                            ParameterSlider(
                                icon: "aqi.low",
                                label: "Noise",
                                value: $noiseIntensity,
                                range: 0.0...1.0,
                                foregroundColor: colorTheme.foregroundColor
                            )
                        }
                        
                        Divider()
                            .background(colorTheme.foregroundColor.opacity(0.3))
                        
                        // MARK: - Colors
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Colors")
                                .font(.system(size: 22, weight: .bold))
                                .fontWeight(.bold)
                                .foregroundColor(colorTheme.foregroundColor)
                            
                            ColorRow(label: "Color A", color: $colorTheme.colorA, foregroundColor: colorTheme.foregroundColor)
                            ColorRow(label: "Color B", color: $colorTheme.colorB, foregroundColor: colorTheme.foregroundColor)
                            ColorRow(label: "Color C", color: $colorTheme.colorC, foregroundColor: colorTheme.foregroundColor)
                            ColorRow(label: "Background", color: $colorTheme.bgColor, foregroundColor: colorTheme.foregroundColor)
                        }
                        
                        Divider()
                            .background(colorTheme.foregroundColor.opacity(0.3))
                        
                        // MARK: - Trail System
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("Touch Trails")
                                    .font(.system(size: 22, weight: .bold))
                                    .fontWeight(.bold)
                                    .foregroundColor(colorTheme.foregroundColor)
                                Spacer()
                                Toggle("", isOn: $enableTrails)
                                    .labelsHidden()
                                    .tint(colorTheme.foregroundColor.opacity(0.8))
                            }
                            
                            if enableTrails {
                                ParameterSlider(
                                    icon: "circle.fill",
                                    label: "Size",
                                    value: $trailSize,
                                    range: 20.0...120.0,
                                    foregroundColor: colorTheme.foregroundColor
                                )
                                
                                ParameterSlider(
                                    icon: "aqi.medium",
                                    label: "Blur",
                                    value: $trailBlur,
                                    range: 0.0...30.0,
                                    foregroundColor: colorTheme.foregroundColor
                                )
                                
                                Picker("Color Mode", selection: $trailColorMode) {
                                    Text("Rainbow").tag(0)
                                    Text("Single").tag(1)
                                    Text("Gradient").tag(2)
                                }
                                .pickerStyle(.segmented)
                                .tint(colorTheme.foregroundColor.opacity(0.8))
                                
                                if trailColorMode == 1 {
                                    ColorRow(label: "Trail Color", color: $trailBaseColor, foregroundColor: colorTheme.foregroundColor)
                                } else if trailColorMode == 2 {
                                    ColorRow(label: "Start Color", color: $trailBaseColor, foregroundColor: colorTheme.foregroundColor)
                                    ColorRow(label: "End Color", color: $trailSecondaryColor, foregroundColor: colorTheme.foregroundColor)
                                }
                            }
                        }
                        
                        Divider()
                            .background(colorTheme.foregroundColor.opacity(0.3))
                        
                        // MARK: - Developer Tools
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Developer Tools")
                                .font(.system(size: 22, weight: .bold))
                                .fontWeight(.bold)
                                .foregroundColor(colorTheme.foregroundColor)
                            
                            Button(action: {
                                OnboardingManager.shared.forceSendTestNotification()
                            }) {
                                HStack {
                                    Image(systemName: "paperplane.fill")
                                        .foregroundColor(colorTheme.foregroundColor.opacity(0.7))
                                    Text("Send Test Notification")
                                        .foregroundColor(colorTheme.foregroundColor)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(colorTheme.foregroundColor.opacity(0.5))
                                        .font(.system(size: 12))
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(colorTheme.foregroundColor.opacity(0.1))
                                )
                            }

                            Button(action: {
                                showPlayground = true
                            }) {
                                HStack {
                                    Image(systemName: "wand.and.stars")
                                        .foregroundColor(colorTheme.foregroundColor.opacity(0.7))
                                    Text("Open Effects Playground")
                                        .foregroundColor(colorTheme.foregroundColor)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(colorTheme.foregroundColor.opacity(0.5))
                                        .font(.system(size: 12))
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(colorTheme.foregroundColor.opacity(0.1))
                                )
                            }
                            
                            Button(action: {
                                OnboardingManager.shared.resetOnboarding()
                                showTestOnboarding = true
                            }) {
                                HStack {
                                    Image(systemName: "play.circle")
                                        .foregroundColor(colorTheme.foregroundColor.opacity(0.7))
                                    Text("Test Onboarding")
                                        .foregroundColor(colorTheme.foregroundColor)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(colorTheme.foregroundColor.opacity(0.5))
                                        .font(.system(size: 12))
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(colorTheme.foregroundColor.opacity(0.1))
                                )
                            }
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
}

// MARK: - Helper Components (Updated with foregroundColor parameter)

struct ParameterSlider: View {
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

struct ColorRow: View {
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
    SettingsView(
        colorTheme: ColorThemeManager(),
        speed: .constant(1.0),
        intensity: .constant(1.0),
        scale: .constant(1.0),
        softness: .constant(0.5),
        noiseIntensity: .constant(0.15),
        enableTrails: .constant(true),
        trailSize: .constant(60.0),
        trailBlur: .constant(15.0),
        trailColorMode: .constant(0),
        trailBaseColor: .constant(.pink),
        trailSecondaryColor: .constant(.blue)
    )
}



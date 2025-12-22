//
//  ColorThemeManager.swift
//  Interlude
//
//  Manages dynamic foreground colors based on background brightness
//  Colors are loaded from Firebase Remote Config
//

import SwiftUI

@Observable
class ColorThemeManager {
    var colorA: Color
    var colorB: Color
    var colorC: Color
    var bgColor: Color
    
    init() {
        // Load colors from Remote Config (with bundled defaults as fallback)
        var colors = RemoteConfigManager.shared.themeColors
        colors.shuffle()
        
        colorA = colors[0]
        colorB = colors[1]
        colorC = colors[2]
        bgColor = colors[3]
    }
    
    /// Initialize with specific colors (used by onboarding for fixed warm palette)
    init(colorA: Color, colorB: Color, colorC: Color, bgColor: Color) {
        self.colorA = colorA
        self.colorB = colorB
        self.colorC = colorC
        self.bgColor = bgColor
    }
    
    // Computed property to determine if background is dark
    var isDarkBackground: Bool {
        let avgLuminance = (luminance(of: colorA) + luminance(of: colorB) + 
                           luminance(of: colorC) + luminance(of: bgColor)) / 4.0
        return avgLuminance < 0.5 // Threshold for dark vs light
    }
    
    // Foreground color based on background brightness
    var foregroundColor: Color {
        isDarkBackground ? .white : .black
    }
    
    // Calculate relative luminance of a color
    // Using W3C formula: https://www.w3.org/TR/WCAG20/#relativeluminancedef
    private func luminance(of color: Color) -> Double {
        let components = color.toRGB()
        
        let r = linearize(components.r)
        let g = linearize(components.g)
        let b = linearize(components.b)
        
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }
    
    private func linearize(_ component: Double) -> Double {
        if component <= 0.03928 {
            return component / 12.92
        } else {
            return pow((component + 0.055) / 1.055, 2.4)
        }
    }
}


//
//  ColorThemeManager.swift
//  Interlude
//
//  Manages dynamic foreground colors based on background brightness
//

import SwiftUI

@Observable
class ColorThemeManager {
    var colorA: Color = Color(red: 1.0, green: 0.4, blue: 0.7)      // #FF66B2 - Warm pink/magenta
    var colorB: Color = Color(red: 1.0, green: 0.6, blue: 0.45)     // #FF9973 - Coral/peach
    var colorC: Color = Color(red: 1.0, green: 0.85, blue: 0.5)     // #FFD980 - Warm yellow
    var bgColor: Color = Color(red: 0.25, green: 0.15, blue: 0.35)  // #402659 - Warm deep purple
    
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


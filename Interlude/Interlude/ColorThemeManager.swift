//
//  ColorThemeManager.swift
//  Interlude
//
//  Manages dynamic foreground colors based on background brightness
//

import SwiftUI

@Observable
class ColorThemeManager {
    var colorA: Color
    var colorB: Color
    var colorC: Color
    var bgColor: Color
    
    init() {
        var colors = [
            Color(red: 1.0, green: 0.4, blue: 0.7),      // #FF66B2 - Warm pink/magenta
            Color(red: 1.0, green: 0.6, blue: 0.45),     // #FF9973 - Coral/peach
            Color(red: 1.0, green: 0.85, blue: 0.5),     // #FFD980 - Warm yellow
            Color(red: 1.0, green: 0.404, blue: 0.624)   // #FF679F - Pink
        ]
        colors.shuffle()
        
        colorA = colors[0]
        colorB = colors[1]
        colorC = colors[2]
        bgColor = colors[3]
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


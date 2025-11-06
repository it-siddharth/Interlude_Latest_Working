//
//  TrailPoint.swift
//  Interlude
//
//  Data models for collaborative drawing system
//

import Foundation
import SwiftUI
import UIKit

// MARK: - Trail Point

struct TrailPoint: Codable, Identifiable {
    let id = UUID()
    let x: Double      // Normalized 0.0 to 1.0
    let y: Double      // Normalized 0.0 to 1.0
    let t: TimeInterval // Unix timestamp
    
    enum CodingKeys: String, CodingKey {
        case x, y, t
    }
}

// MARK: - Remote User

struct RemoteUser: Identifiable, Equatable {
    let id: String          // Firebase userId
    let username: String
    let color: Color
    var trail: [TrailPoint]
    var isDrawing: Bool
    var lastSeen: Date
    
    static func == (lhs: RemoteUser, rhs: RemoteUser) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Local Trail State

struct LocalTrail {
    var points: [TrailPoint] = []
    var isDrawing: Bool = false
    
    mutating func addPoint(x: Double, y: Double) {
        let point = TrailPoint(x: x, y: y, t: Date().timeIntervalSince1970)
        points.append(point)
    }
    
    mutating func clear() {
        points.removeAll()
        isDrawing = false
    }
    
    mutating func removeOldPoints(olderThan seconds: TimeInterval) {
        let now = Date().timeIntervalSince1970
        points.removeAll { point in
            now - point.t > seconds
        }
    }
}

// MARK: - Color Extension

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6: // RGB
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            return nil
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
    
    func toHex() -> String {
        guard let components = UIColor(self).cgColor.components else {
            return "#000000"
        }
        
        let r = components[0]
        let g = components[1]
        let b = components[2]
        
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}

// MARK: - CGPoint Extension

extension CGPoint {
    func distance(to point: CGPoint) -> CGFloat {
        let dx = x - point.x
        let dy = y - point.y
        return sqrt(dx * dx + dy * dy)
    }
}


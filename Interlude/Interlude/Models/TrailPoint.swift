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

// MARK: - Particle System

struct Particle: Identifiable, Codable {
    let id: String
    var x: Double           // Normalized screen position (0.0 to 1.0)
    var y: Double           // Normalized screen position (0.0 to 1.0)
    var vx: Double          // Velocity in x direction (normalized units/sec)
    var vy: Double          // Velocity in y direction (normalized units/sec)
    let createdAt: TimeInterval
    var lifetime: Double    // Total lifetime in seconds
    var opacity: Double     // Current opacity (0.0 to 1.0)
    
    enum CodingKeys: String, CodingKey {
        case id, x, y, vx, vy, createdAt, lifetime, opacity
    }
    
    init(x: Double, y: Double, vx: Double, vy: Double, lifetime: Double = 1.5) {
        self.id = UUID().uuidString
        self.x = x
        self.y = y
        self.vx = vx
        self.vy = vy
        self.createdAt = Date().timeIntervalSince1970
        self.lifetime = lifetime
        self.opacity = 1.0
    }
    
    mutating func update(deltaTime: TimeInterval, gravity: Double = 0.0002) {
        // Update position based on velocity
        x += vx * deltaTime
        y += vy * deltaTime
        
        // Apply gravity (normalized screen space)
        vy += gravity * deltaTime
        
        // Update opacity based on age
        let age = Date().timeIntervalSince1970 - createdAt
        opacity = max(0, 1.0 - (age / lifetime))
    }
    
    var isAlive: Bool {
        let age = Date().timeIntervalSince1970 - createdAt
        return age < lifetime && opacity > 0
    }
}

struct ParticleBurst: Identifiable, Codable {
    let id: String
    let x: Double           // Normalized collision point
    let y: Double           // Normalized collision point
    let createdAt: TimeInterval
    var particles: [Particle]
    
    enum CodingKeys: String, CodingKey {
        case id, x, y, createdAt, particles
    }
    
    init(x: Double, y: Double, particleCount: Int = 15) {
        self.id = UUID().uuidString
        self.x = x
        self.y = y
        self.createdAt = Date().timeIntervalSince1970
        self.particles = []
        
        // Generate particles with random radial velocities
        for _ in 0..<particleCount {
            let angle = Double.random(in: 0...(2 * .pi))
            let speed = Double.random(in: 0.05...0.15) // Normalized units per second
            
            let vx = cos(angle) * speed
            let vy = sin(angle) * speed
            
            let particle = Particle(x: x, y: y, vx: vx, vy: vy)
            particles.append(particle)
        }
    }
    
    mutating func update(deltaTime: TimeInterval) {
        for i in 0..<particles.count {
            particles[i].update(deltaTime: deltaTime)
        }
        
        // Remove dead particles
        particles.removeAll { !$0.isAlive }
    }
    
    var isAlive: Bool {
        !particles.isEmpty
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


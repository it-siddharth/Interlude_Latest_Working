//
//  DrawingCanvasView.swift
//  Interlude
//
//  Interactive drawing canvas with real-time collaboration
//

import SwiftUI

struct DrawingCanvasView: View {
    @Bindable var trailSync: TrailSyncManager
    @Bindable var presence: UserPresenceManager
    let collisionDetector: CollisionDetector
    
    let userId: String
    let userColor: Color
    let colorTheme: ColorThemeManager
    let showSettings: Binding<Bool>
    
    @State private var currentTouchPoint: CGPoint?
    @State private var isDrawing: Bool = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background mesh gradient (drawing disabled - handled by this view's gesture)
                MeshGradientView(colorTheme: colorTheme, showSettings: showSettings, allowDrawing: false)
                    .ignoresSafeArea()
                
                // Canvas for trails and particles
                TimelineView(.animation) { context in
                    Canvas { ctx, size in
                        // Draw remote trails (white)
                        for (remoteUserId, points) in trailSync.remoteTrails {
                            drawTrail(context: ctx, points: points, size: size, color: .white, isLocal: false)
                        }
                        
                        // Draw local trail (rainbow)
                        let localTrail = trailSync.getLocalTrail()
                        if !localTrail.isEmpty {
                            drawTrail(context: ctx, points: localTrail, size: size, color: userColor, isLocal: true)
                        }
                        
                        // Draw local particle bursts only
                        // Each user generates their own particles when they detect collisions
                        for burst in trailSync.particleBursts {
                            drawParticleBurst(context: ctx, burst: burst, size: size)
                        }
                    }
                    .allowsHitTesting(false)
                }
                
                // Invisible overlay for gesture detection
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                handleTouchMove(point: value.location, screenSize: geometry.size)
                            }
                            .onEnded { _ in
                                handleTouchEnd()
                            }
                    )
            }
        }
    }
    
    // MARK: - Touch Handling
    
    private func handleTouchMove(point: CGPoint, screenSize: CGSize) {
        if !isDrawing {
            isDrawing = true
            trailSync.startDrawing()
        }
        
        currentTouchPoint = point
        
        // Add to local trail and broadcast
        trailSync.addLocalPoint(point, screenSize: screenSize)
        
        // Check collisions with remote trails
        let collisionEvents = collisionDetector.checkCollisions(
            localPoint: point,
            remoteTrails: trailSync.remoteTrails,
            screenSize: screenSize
        )
        
        // Create particle bursts at collision points
        for event in collisionEvents {
            trailSync.createParticleBurst(at: event.position, screenSize: screenSize)
        }
    }
    
    private func handleTouchEnd() {
        isDrawing = false
        trailSync.stopDrawing()
        currentTouchPoint = nil
    }
    
    // MARK: - Trail Rendering
    
    private func drawTrail(context: GraphicsContext, points: [TrailPoint], size: CGSize, color: Color, isLocal: Bool) {
        guard !points.isEmpty else { return }
        
        let currentTime = Date().timeIntervalSince1970
        
        // Draw trail with fade-out effect
        for (index, point) in points.enumerated().reversed() {
            let age = currentTime - point.t
            guard age < 3.0 else { continue } // Don't draw points older than 3 seconds
            
            // Calculate opacity based on age only (removes position-based fading to preserve shape)
            let ageOpacity = 1.0 - (age / 3.0) // Fade out over 3 seconds
            let opacity = ageOpacity * 0.8
            
            // Calculate size (shrink towards tail)
            let baseSize: CGFloat = 50.0
            let sizeMultiplier = 1.0 - (CGFloat(points.count - index - 1) * 0.015)
            let pointSize = baseSize * max(sizeMultiplier, 0.3)
            
            // Calculate blur (more blur towards tail)
            let blurRadius = 8.0 + CGFloat(points.count - index - 1) * 0.3
            
            // Determine color based on whether this is local or remote trail
            let pointColor: Color
            if isLocal {
                // Rainbow progression for local trails
                let hue = fmod(point.t * 0.1 + Double(point.x) * 0.3, 1.0)
                pointColor = Color(hue: hue, saturation: 0.8, brightness: 0.9)
            } else {
                // White for remote trails
                pointColor = .white
            }
            
            // Convert normalized coordinates to screen coordinates
            let screenX = CGFloat(point.x) * size.width
            let screenY = CGFloat(point.y) * size.height
            
            let rect = CGRect(
                x: screenX - pointSize / 2,
                y: screenY - pointSize / 2,
                width: pointSize,
                height: pointSize
            )
            
            var copy = context
            copy.addFilter(.blur(radius: blurRadius))
            copy.opacity = opacity
            copy.fill(Path(ellipseIn: rect), with: .color(pointColor))
        }
    }
    
    // MARK: - Particle Rendering
    
    private func drawParticleBurst(context: GraphicsContext, burst: ParticleBurst, size: CGSize) {
        for particle in burst.particles {
            guard particle.isAlive else { continue }
            
            // Convert normalized coordinates to screen coordinates
            let screenX = CGFloat(particle.x) * size.width
            let screenY = CGFloat(particle.y) * size.height
            
            // Particle size: 6pt diameter
            let particleSize: CGFloat = 6.0
            
            let rect = CGRect(
                x: screenX - particleSize / 2,
                y: screenY - particleSize / 2,
                width: particleSize,
                height: particleSize
            )
            
            // Create context with opacity (no blur for sharp particles)
            var copy = context
            copy.opacity = particle.opacity
            
            // Draw particle as white sharp circle
            copy.fill(Path(ellipseIn: rect), with: .color(.white))
        }
    }
}


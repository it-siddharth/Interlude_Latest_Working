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
                // Background mesh gradient (includes settings panel)
                MeshGradientView(colorTheme: colorTheme, showSettings: showSettings)
                    .ignoresSafeArea()
                
                // Drawing layer (only active when settings are closed)
                if !showSettings.wrappedValue {
                    ZStack {
                        // Canvas for trails
                        TimelineView(.animation) { context in
                            Canvas { ctx, size in
                                // Draw remote trails
                                for (remoteUserId, points) in trailSync.remoteTrails {
                                    // Get user color
                                    let userColor = presence.activeUsers.first(where: { $0.id == remoteUserId })?.color ?? .gray
                                    drawTrail(context: ctx, points: points, size: size, color: userColor)
                                }
                                
                                // Draw local trail
                                let localTrail = trailSync.getLocalTrail()
                                if !localTrail.isEmpty {
                                    drawTrail(context: ctx, points: localTrail, size: size, color: userColor)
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
        let _ = collisionDetector.checkCollisions(
            localPoint: point,
            remoteTrails: trailSync.remoteTrails,
            screenSize: screenSize
        )
    }
    
    private func handleTouchEnd() {
        isDrawing = false
        trailSync.stopDrawing()
        currentTouchPoint = nil
    }
    
    // MARK: - Trail Rendering
    
    private func drawTrail(context: GraphicsContext, points: [TrailPoint], size: CGSize, color: Color) {
        guard !points.isEmpty else { return }
        
        let currentTime = Date().timeIntervalSince1970
        
        // Draw trail with fade-out effect
        for (index, point) in points.enumerated().reversed() {
            let age = currentTime - point.t
            guard age < 5.0 else { continue } // Don't draw points older than 5 seconds
            
            // Calculate opacity based on age and position in trail
            let ageOpacity = 1.0 - (age / 5.0) // Fade out over 5 seconds
            let trailOpacity = Double(index) / Double(points.count) // Fade from start to end
            let opacity = min(ageOpacity, trailOpacity) * 0.8
            
            // Calculate size (shrink towards tail)
            let baseSize: CGFloat = 50.0
            let sizeMultiplier = 1.0 - (CGFloat(points.count - index - 1) * 0.015)
            let pointSize = baseSize * max(sizeMultiplier, 0.3)
            
            // Calculate blur (more blur towards tail)
            let blurRadius = 8.0 + CGFloat(points.count - index - 1) * 0.3
            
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
            copy.fill(Path(ellipseIn: rect), with: .color(color))
        }
    }
}


//
//  CollisionDetector.swift
//  Interlude
//
//  Client-side haptic collision detection with spatial hashing
//

import Foundation
import UIKit
import SwiftUI
import CoreHaptics

class CollisionDetector {
    
    // MARK: - Properties
    
    private var lastHapticTimes: [String: Date] = [:] // userId -> last haptic time
    private let hapticDebounceInterval: TimeInterval = 2.0 // 2 seconds - prevents repeated buzzing
    private let collisionThreshold: CGFloat = 30.0 // points
    
    private var hapticEngine: CHHapticEngine?
    
    // Spatial hashing grid
    private let gridSize: Int = 10 // 10x10 grid
    private var spatialGrid: [Int: Set<TrailPointWithUser>] = [:]
    
    // MARK: - Initialization
    
    init() {
        setupHaptics()
    }
    
    private func setupHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
            
            // Auto-restart on reset
            hapticEngine?.resetHandler = { [weak self] in
                do {
                    try self?.hapticEngine?.start()
                } catch {
                    print("Failed to restart haptic engine: \(error)")
                }
            }
            
            // Handle engine stopping (important for long-running sessions)
            hapticEngine?.stoppedHandler = { [weak self] reason in
                print("Haptic engine stopped: \(reason.rawValue)")
                // Attempt to restart the engine
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    do {
                        try self?.hapticEngine?.start()
                        print("Haptic engine restarted successfully")
                    } catch {
                        print("Failed to restart stopped haptic engine: \(error)")
                    }
                }
            }
        } catch {
            print("Failed to create haptic engine: \(error)")
        }
    }
    
    // MARK: - Collision Detection
    
    struct CollisionEvent {
        let userId: String
        let position: CGPoint  // Screen coordinates of collision
    }
    
    func checkCollisions(
        localPoint: CGPoint,
        remoteTrails: [String: [TrailPoint]],
        screenSize: CGSize
    ) -> [CollisionEvent] {
        var collisionEvents: [CollisionEvent] = []
        let now = Date()
        
        // Build spatial hash grid for efficient collision detection
        buildSpatialGrid(remoteTrails: remoteTrails, screenSize: screenSize)
        
        // Get grid cell for local point
        let cellIndex = getCellIndex(point: localPoint, screenSize: screenSize)
        
        // Check collisions in current cell and adjacent cells
        let adjacentCells = getAdjacentCells(cellIndex: cellIndex)
        
        for cell in adjacentCells {
            guard let pointsInCell = spatialGrid[cell] else { continue }
            
            for trailPointWithUser in pointsInCell {
                let userId = trailPointWithUser.userId
                
                // Check debounce
                if let lastHaptic = lastHapticTimes[userId],
                   now.timeIntervalSince(lastHaptic) < hapticDebounceInterval {
                    continue
                }
                
                let remotePoint = trailPointWithUser.screenPoint
                let distance = localPoint.distance(to: remotePoint)
                
                if distance < collisionThreshold {
                    // Calculate collision point (midpoint between local and remote point)
                    let collisionPoint = CGPoint(
                        x: (localPoint.x + remotePoint.x) / 2,
                        y: (localPoint.y + remotePoint.y) / 2
                    )
                    
                    let event = CollisionEvent(userId: userId, position: collisionPoint)
                    collisionEvents.append(event)
                    lastHapticTimes[userId] = now
                    break // Only count once per user per check
                }
            }
        }
        
        // Trigger haptic if collisions detected
        if !collisionEvents.isEmpty {
            triggerHaptic()
        }
        
        return collisionEvents
    }
    
    // MARK: - Spatial Hashing
    
    private func buildSpatialGrid(remoteTrails: [String: [TrailPoint]], screenSize: CGSize) {
        spatialGrid.removeAll()
        
        for (userId, trailPoints) in remoteTrails {
            for trailPoint in trailPoints {
                let screenPoint = CGPoint(
                    x: CGFloat(trailPoint.x) * screenSize.width,
                    y: CGFloat(trailPoint.y) * screenSize.height
                )
                
                let cellIndex = getCellIndex(point: screenPoint, screenSize: screenSize)
                
                let pointWithUser = TrailPointWithUser(
                    userId: userId,
                    screenPoint: screenPoint,
                    trailPoint: trailPoint
                )
                
                if spatialGrid[cellIndex] == nil {
                    spatialGrid[cellIndex] = Set()
                }
                spatialGrid[cellIndex]?.insert(pointWithUser)
            }
        }
    }
    
    private func getCellIndex(point: CGPoint, screenSize: CGSize) -> Int {
        let cellWidth = screenSize.width / CGFloat(gridSize)
        let cellHeight = screenSize.height / CGFloat(gridSize)
        
        let col = min(Int(point.x / cellWidth), gridSize - 1)
        let row = min(Int(point.y / cellHeight), gridSize - 1)
        
        return row * gridSize + col
    }
    
    private func getAdjacentCells(cellIndex: Int) -> [Int] {
        let row = cellIndex / gridSize
        let col = cellIndex % gridSize
        
        var cells: [Int] = [cellIndex]
        
        // Add adjacent cells (8 neighbors + current cell)
        for dr in -1...1 {
            for dc in -1...1 {
                if dr == 0 && dc == 0 { continue } // Skip current cell (already added)
                
                let newRow = row + dr
                let newCol = col + dc
                
                if newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize {
                    cells.append(newRow * gridSize + newCol)
                }
            }
        }
        
        return cells
    }
    
    // MARK: - Haptic Feedback
    
    private func triggerHaptic() {
        guard let engine = hapticEngine else { return }
        
        // Verify engine is running before attempting to play
        if engine.currentTime <= 0 {
            // Engine not running, try to restart
            do {
                try engine.start()
            } catch {
                print("Failed to start haptic engine: \(error)")
                return
            }
        }
        
        do {
            // Create a longer, more intense haptic pattern
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
            
            // Create a strong impact event with 0.3 second duration
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [intensity, sharpness],
                relativeTime: 0,
                duration: 0.3
            )
            
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            // Create new player each time to prevent resource accumulation
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
            // Player will be deallocated after use, preventing memory buildup
        } catch {
            print("Failed to play haptic pattern: \(error)")
            // If haptic fails, try to restart engine for next time
            try? engine.start()
        }
    }
    
    // MARK: - Cleanup
    
    func cleanup() {
        lastHapticTimes.removeAll()
        spatialGrid.removeAll()
        hapticEngine?.stop()
    }
}

// MARK: - Helper Struct

private struct TrailPointWithUser: Hashable {
    let userId: String
    let screenPoint: CGPoint
    let trailPoint: TrailPoint
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(userId)
        hasher.combine(trailPoint.id)
    }
    
    static func == (lhs: TrailPointWithUser, rhs: TrailPointWithUser) -> Bool {
        return lhs.userId == rhs.userId && lhs.trailPoint.id == rhs.trailPoint.id
    }
}


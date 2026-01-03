//
//  TrailSyncManager.swift
//  Interlude
//
//  Real-time trail synchronization with throttling and cleanup
//

import Foundation
import FirebaseDatabase
import Combine
import SwiftUI

@Observable
class TrailSyncManager {
    
    // MARK: - Properties
    
    private var database: DatabaseReference?
    private var trailsRef: DatabaseReference?
    private var userId: String?
    
    var remoteTrails: [String: [TrailPoint]] = [:] // userId -> trail points
    var particleBursts: [ParticleBurst] = [] // Local particle bursts only (no sync)
    
    private var broadcastTimer: Timer?
    private var cleanupTimer: Timer?
    private var particleUpdateTimer: Timer?
    private var localTrailBuffer: [TrailPoint] = []
    private var lastBroadcastTime: Date = .distantPast
    private var lastParticleUpdateTime: Date = .distantPast
    private var lastNormalizedPosition: CGPoint? = nil // For interpolation
    private var cleanupCounter: Int = 0 // Counter for Firebase cleanup (every 10 cleanups)
    
    private let throttleInterval: TimeInterval = 0.05 // 50ms = 20 updates/sec
    private let interpolationThreshold: Double = 0.02 // Normalized distance threshold
    private let maxPointsPerUser: Int = 100
    private let trailLifetime: TimeInterval = 3.0 // seconds
    private let particleUpdateInterval: TimeInterval = 1.0 / 60.0 // 60 FPS
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        // Initialize Firebase references
        self.database = Database.database().reference()
        self.trailsRef = database?.child("interlude/trails")
        
        setupCleanupTimer()
        setupParticleUpdateTimer()
    }
    
    // MARK: - Broadcasting
    
    func startBroadcasting(userId: String) {
        self.userId = userId
        
        // DEBUG: Track when broadcasting starts
        let startTime = Date().timeIntervalSince1970
        print("🚀 DEBUG: Starting broadcasting at \(startTime) for user: \(userId)")
        
        // FIX: Clear any stale trail data from Firebase on app start
        // Handles crashes and prevents ghost collisions from previous sessions
        clearOwnTrailsFromFirebase()
        
        observeRemoteTrails()
        print("✅ Trail sync started for user: \(userId)")
    }
    
    func addLocalPoint(_ point: CGPoint, screenSize: CGSize) {
        guard let userId = userId else { return }
        
        // Normalize coordinates to 0-1 range
        let normalizedX = Double(point.x / screenSize.width)
        let normalizedY = Double(point.y / screenSize.height)
        
        let currentTime = Date().timeIntervalSince1970
        
        // Interpolate points if moving fast (prevents staggered trails)
        if let lastPos = lastNormalizedPosition {
            let distance = hypot(normalizedX - lastPos.x, normalizedY - lastPos.y)
            
            if distance > interpolationThreshold {
                // Generate intermediate points for smooth trails
                let steps = Int(distance / interpolationThreshold)
                for i in 1..<steps {
                    let t = Double(i) / Double(steps)
                    let interpX = lastPos.x + (normalizedX - lastPos.x) * t
                    let interpY = lastPos.y + (normalizedY - lastPos.y) * t
                    
                    // Round to 2 decimal places for bandwidth optimization
                    let x = round(interpX * 100) / 100
                    let y = round(interpY * 100) / 100
                    
                    let interpPoint = TrailPoint(
                        x: x,
                        y: y,
                        t: currentTime - Double(steps - i) * 0.001 // Slight time offset
                    )
                    localTrailBuffer.append(interpPoint)
                }
            }
        }
        
        // Round to 2 decimal places for bandwidth optimization
        let x = round(normalizedX * 100) / 100
        let y = round(normalizedY * 100) / 100
        
        let trailPoint = TrailPoint(
            x: x,
            y: y,
            t: currentTime
        )
        
        localTrailBuffer.append(trailPoint)
        lastNormalizedPosition = CGPoint(x: normalizedX, y: normalizedY)
        
        // Throttle broadcasts
        let now = Date()
        if now.timeIntervalSince(lastBroadcastTime) >= throttleInterval {
            broadcastTrail(userId: userId)
            lastBroadcastTime = now
        }
    }
    
    func stopDrawing() {
        guard let userId = userId else { return }
        
        // Broadcast final points
        if !localTrailBuffer.isEmpty {
            broadcastTrail(userId: userId)
        }
        
        // Update isDrawing status
        FirebaseManager.shared.updateDrawingStatus(isDrawing: false)
        
        // Reset interpolation state for next drawing session
        lastNormalizedPosition = nil
        
        // Don't clear local buffer - let it fade naturally via cleanup timer
        // localTrailBuffer.removeAll()
    }
    
    func startDrawing() {
        guard let userId = userId else { return }
        FirebaseManager.shared.updateDrawingStatus(isDrawing: true)
        // Don't clear local buffer - allow old trails to fade naturally
        // localTrailBuffer.removeAll()
    }
    
    private func broadcastTrail(userId: String) {
        guard !localTrailBuffer.isEmpty else { return }
        guard let trailsRef = trailsRef else { return }
        
        let userTrailRef = trailsRef.child(userId).child("points")
        
        // Keep only last maxPointsPerUser points
        let pointsToSend = Array(localTrailBuffer.suffix(maxPointsPerUser))
        
        // Convert to dictionary format for Firebase
        let pointsData = pointsToSend.map { point in
            return [
                "x": point.x,
                "y": point.y,
                "t": point.t
            ]
        }
        
        userTrailRef.setValue(pointsData) { error, _ in
            if let error = error {
                print("❌ Failed to broadcast trail: \(error.localizedDescription)")
            } else {
                print("📤 Broadcasted \(pointsToSend.count) points for user: \(userId)")
            }
        }
    }
    
    // MARK: - Receiving Remote Trails
    
    private func observeRemoteTrails() {
        guard let trailsRef = trailsRef else { return }
        
        print("👀 DEBUG: Setting up remote trail observers")
        
        trailsRef.observe(.childAdded) { [weak self] snapshot in
            let timestamp = Date().timeIntervalSince1970
            print("➕ DEBUG: childAdded event at \(timestamp) for user: \(snapshot.key)")
            self?.handleTrailUpdate(snapshot: snapshot)
        }
        
        trailsRef.observe(.childChanged) { [weak self] snapshot in
            let timestamp = Date().timeIntervalSince1970
            print("🔄 DEBUG: childChanged event at \(timestamp) for user: \(snapshot.key)")
            self?.handleTrailUpdate(snapshot: snapshot)
        }
        
        trailsRef.observe(.childRemoved) { [weak self] snapshot in
            guard let self = self else { return }
            let userId = snapshot.key
            let timestamp = Date().timeIntervalSince1970
            print("➖ DEBUG: childRemoved event at \(timestamp) for user: \(userId)")
            DispatchQueue.main.async {
                self.remoteTrails.removeValue(forKey: userId)
            }
        }
    }
    
    private func handleTrailUpdate(snapshot: DataSnapshot) {
        let userId = snapshot.key
        
        // Don't process own trail
        guard userId != self.userId else {
            print("🔵 Skipping own trail: \(userId)")
            return
        }
        
        guard let pointsData = snapshot.childSnapshot(forPath: "points").value as? [[String: Any]] else {
            print("⚠️ No points data for user: \(userId)")
            return
        }
        
        let currentTime = Date().timeIntervalSince1970
        
        let points = pointsData.compactMap { dict -> TrailPoint? in
            guard let x = dict["x"] as? Double,
                  let y = dict["y"] as? Double,
                  let t = dict["t"] as? TimeInterval else {
                return nil
            }
            
            // FIX: Filter out VERY stale points (older than 2 minutes)
            // Prevents ghost collisions from old data in Firebase
            // NOTE: Use 120 seconds (not trailLifetime=3s) to account for network latency
            // and ensure we only block truly old ghost trails from previous sessions
            let staleThreshold: TimeInterval = 120.0  // 2 minutes
            guard currentTime - t <= staleThreshold else {
                print("⚠️ DEBUG: Rejected point that is \(currentTime - t) seconds old (threshold: \(staleThreshold)s)")
                return nil
            }
            
            return TrailPoint(x: x, y: y, t: t)
        }
        
        // Only update if we have fresh points
        guard !points.isEmpty else {
            print("⚠️ All points from user \(userId) are stale, ignoring")
            return
        }
        
        print("🎨 Received \(points.count) fresh trail points from user: \(userId)")
        
        DispatchQueue.main.async {
            self.remoteTrails[userId] = points
            print("✅ Updated remote trails. Total users: \(self.remoteTrails.count)")
        }
    }
    
    // MARK: - Cleanup
    
    private func setupCleanupTimer() {
        cleanupTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.cleanupStaleTrails()
        }
    }
    
    private func cleanupStaleTrails() {
        let now = Date().timeIntervalSince1970
        
        // DEBUG: Track cleanup activity
        let localBefore = localTrailBuffer.count
        let remoteBefore = remoteTrails.count
        let remotePointsBefore = remoteTrails.values.reduce(0) { $0 + $1.count }
        
        // Clean up local buffer
        localTrailBuffer.removeAll { point in
            now - point.t > trailLifetime
        }
        
        // Clean up remote trails (in memory)
        for (userId, points) in remoteTrails {
            let freshPoints = points.filter { point in
                now - point.t <= trailLifetime
            }
            
            if freshPoints.isEmpty {
                remoteTrails.removeValue(forKey: userId)
                print("🧹 DEBUG: Removed all trails for user \(userId) (stale)")
            } else if freshPoints.count != points.count {
                remoteTrails[userId] = freshPoints
                print("🧹 DEBUG: Cleaned \(points.count - freshPoints.count) stale points for user \(userId)")
            }
        }
        
        // FIREBASE CLEANUP: Delete very old trails from Firebase (every 10 cleanups = every 10 seconds)
        // This prevents accumulation of old data and reduces bandwidth
        cleanupCounter += 1
        if cleanupCounter >= 10 {
            cleanupCounter = 0
            cleanupFirebaseTrails(olderThan: 120.0) // Delete trails older than 2 minutes
        }
        
        // DEBUG: Log cleanup summary
        let localAfter = localTrailBuffer.count
        let remoteAfter = remoteTrails.count
        let remotePointsAfter = remoteTrails.values.reduce(0) { $0 + $1.count }
        
        if localBefore != localAfter || remoteBefore != remoteAfter || remotePointsBefore != remotePointsAfter {
            print("🧹 Cleanup: Local \(localBefore)→\(localAfter), Remote users \(remoteBefore)→\(remoteAfter), Remote points \(remotePointsBefore)→\(remotePointsAfter)")
        }
    }
    
    func getLocalTrail() -> [TrailPoint] {
        return localTrailBuffer
    }
    
    // MARK: - Particle System (Local Only)
    
    func createParticleBurst(at point: CGPoint, screenSize: CGSize) {
        // Normalize coordinates
        let x = Double(point.x / screenSize.width)
        let y = Double(point.y / screenSize.height)
        
        // Create burst with 15 particles (in the 12-20 range)
        let burst = ParticleBurst(x: x, y: y, particleCount: 15)
        
        // Add to local bursts only (no Firebase sync)
        // Each user generates their own particles when they detect collisions
        DispatchQueue.main.async {
            self.particleBursts.append(burst)
        }
        
        print("💥 Created local particle burst at (\(x), \(y))")
    }
    
    private func setupParticleUpdateTimer() {
        particleUpdateTimer = Timer.scheduledTimer(withTimeInterval: particleUpdateInterval, repeats: true) { [weak self] _ in
            self?.updateParticlePhysics()
        }
    }
    
    private func updateParticlePhysics() {
        let now = Date()
        let deltaTime = now.timeIntervalSince(lastParticleUpdateTime)
        lastParticleUpdateTime = now
        
        // Update local particle bursts
        for i in 0..<particleBursts.count {
            particleBursts[i].update(deltaTime: deltaTime)
        }
        
        // Remove dead bursts
        particleBursts.removeAll { !$0.isAlive }
    }
    
    // MARK: - Firebase Cleanup
    
    private func clearOwnTrailsFromFirebase() {
        guard let userId = userId, let trailsRef = trailsRef else { return }
        
        let userTrailRef = trailsRef.child(userId)
        userTrailRef.removeValue { error, _ in
            if let error = error {
                print("⚠️ Failed to clear own trails: \(error.localizedDescription)")
            } else {
                print("🧹 Cleared own trails from Firebase on app start")
            }
        }
    }
    
    private func cleanupFirebaseTrails(olderThan threshold: TimeInterval) {
        guard let trailsRef = trailsRef else { return }
        
        let now = Date().timeIntervalSince1970
        
        // Query all trails
        trailsRef.observeSingleEvent(of: .value) { snapshot in
            guard let trails = snapshot.value as? [String: Any] else { return }
            
            var deletedCount = 0
            
            for (userId, trailData) in trails {
                guard let trailDict = trailData as? [String: Any],
                      let pointsData = trailDict["points"] as? [[String: Any]] else {
                    continue
                }
                
                // Check if ANY point is fresh
                let hasFreshPoints = pointsData.contains { dict in
                    guard let t = dict["t"] as? TimeInterval else { return false }
                    return now - t <= threshold
                }
                
                // If NO fresh points, delete entire trail for this user
                if !hasFreshPoints {
                    trailsRef.child(userId).removeValue { error, _ in
                        if let error = error {
                            print("⚠️ Failed to delete stale trail for user \(userId): \(error.localizedDescription)")
                        }
                    }
                    deletedCount += 1
                }
            }
            
            if deletedCount > 0 {
                print("🗑️ FIREBASE CLEANUP: Deleted \(deletedCount) stale trail(s) from Firebase")
            }
        }
    }
    
    func stopBroadcastingAndCleanup() {
        guard let userId = userId, let trailsRef = trailsRef else { return }
        
        // Clear own trails from Firebase when user disconnects
        let userTrailRef = trailsRef.child(userId)
        userTrailRef.removeValue { error, _ in
            if let error = error {
                print("⚠️ Failed to clear trails on disconnect: \(error.localizedDescription)")
            } else {
                print("🧹 Cleared own trails from Firebase on disconnect")
            }
        }
    }
    
    // MARK: - Cleanup
    
    deinit {
        broadcastTimer?.invalidate()
        cleanupTimer?.invalidate()
        particleUpdateTimer?.invalidate()
        trailsRef?.removeAllObservers()
        
        // Clean up Firebase data when manager is deallocated
        stopBroadcastingAndCleanup()
        
        print("🔌 Trail sync disconnected")
    }
}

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
    
    private var database: DatabaseReference
    private var trailsRef: DatabaseReference
    private var userId: String?
    
    var remoteTrails: [String: [TrailPoint]] = [:] // userId -> trail points
    
    private var broadcastTimer: Timer?
    private var cleanupTimer: Timer?
    private var localTrailBuffer: [TrailPoint] = []
    private var lastBroadcastTime: Date = .distantPast
    
    private let throttleInterval: TimeInterval = 0.05 // 50ms = 20 updates/sec
    private let maxPointsPerUser: Int = 100
    private let trailLifetime: TimeInterval = 5.0 // seconds
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        self.database = Database.database().reference()
        self.trailsRef = database.child("interlude/trails")
        
        setupCleanupTimer()
    }
    
    // MARK: - Broadcasting
    
    func startBroadcasting(userId: String) {
        self.userId = userId
        observeRemoteTrails()
        print("✅ Trail sync started for user: \(userId)")
    }
    
    func addLocalPoint(_ point: CGPoint, screenSize: CGSize) {
        guard let userId = userId else { return }
        
        // Normalize coordinates to 0-1 range
        let normalizedX = Double(point.x / screenSize.width)
        let normalizedY = Double(point.y / screenSize.height)
        
        // Round to 2 decimal places for bandwidth optimization
        let x = round(normalizedX * 100) / 100
        let y = round(normalizedY * 100) / 100
        
        let trailPoint = TrailPoint(
            x: x,
            y: y,
            t: Date().timeIntervalSince1970
        )
        
        localTrailBuffer.append(trailPoint)
        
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
        
        // Clear local buffer
        localTrailBuffer.removeAll()
    }
    
    func startDrawing() {
        guard let userId = userId else { return }
        FirebaseManager.shared.updateDrawingStatus(isDrawing: true)
        localTrailBuffer.removeAll() // Start fresh
    }
    
    private func broadcastTrail(userId: String) {
        guard !localTrailBuffer.isEmpty else { return }
        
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
            }
        }
    }
    
    // MARK: - Receiving Remote Trails
    
    private func observeRemoteTrails() {
        trailsRef.observe(.childAdded) { [weak self] snapshot in
            self?.handleTrailUpdate(snapshot: snapshot)
        }
        
        trailsRef.observe(.childChanged) { [weak self] snapshot in
            self?.handleTrailUpdate(snapshot: snapshot)
        }
        
        trailsRef.observe(.childRemoved) { [weak self] snapshot in
            guard let self = self else { return }
            let userId = snapshot.key
            DispatchQueue.main.async {
                self.remoteTrails.removeValue(forKey: userId)
            }
        }
    }
    
    private func handleTrailUpdate(snapshot: DataSnapshot) {
        let userId = snapshot.key
        
        // Don't process own trail
        guard userId != self.userId else { return }
        
        guard let pointsData = snapshot.childSnapshot(forPath: "points").value as? [[String: Any]] else {
            return
        }
        
        let points = pointsData.compactMap { dict -> TrailPoint? in
            guard let x = dict["x"] as? Double,
                  let y = dict["y"] as? Double,
                  let t = dict["t"] as? TimeInterval else {
                return nil
            }
            return TrailPoint(x: x, y: y, t: t)
        }
        
        DispatchQueue.main.async {
            self.remoteTrails[userId] = points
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
        
        // Clean up local buffer
        localTrailBuffer.removeAll { point in
            now - point.t > trailLifetime
        }
        
        // Clean up remote trails
        for (userId, points) in remoteTrails {
            let freshPoints = points.filter { point in
                now - point.t <= trailLifetime
            }
            
            if freshPoints.isEmpty {
                remoteTrails.removeValue(forKey: userId)
            } else if freshPoints.count != points.count {
                remoteTrails[userId] = freshPoints
            }
        }
    }
    
    func getLocalTrail() -> [TrailPoint] {
        return localTrailBuffer
    }
    
    // MARK: - Cleanup
    
    deinit {
        broadcastTimer?.invalidate()
        cleanupTimer?.invalidate()
        trailsRef.removeAllObservers()
        print("🔌 Trail sync disconnected")
    }
}


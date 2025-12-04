//
//  UserPresenceManager.swift
//  Interlude
//
//  Track active users and display presence information
//

import Foundation
import FirebaseDatabase
import SwiftUI

@Observable
class UserPresenceManager {
    
    // MARK: - Properties
    
    private var database: DatabaseReference?
    private var usersRef: DatabaseReference?
    
    var activeUsers: [RemoteUser] = []
    
    private let presenceThreshold: TimeInterval = 10.0 // Consider offline after 10s
    
    // MARK: - Initialization
    
    init() {
        // Initialize Firebase references
        self.database = Database.database().reference()
        self.usersRef = database?.child("interlude/users")
    }
    
    // MARK: - Observe Users
    
    func startObserving(excludeUserId: String?) {
        guard let usersRef = usersRef else { return }
        
        usersRef.observe(.childAdded) { [weak self] snapshot in
            self?.handleUserUpdate(snapshot: snapshot, excludeUserId: excludeUserId)
        }
        
        usersRef.observe(.childChanged) { [weak self] snapshot in
            self?.handleUserUpdate(snapshot: snapshot, excludeUserId: excludeUserId)
        }
        
        usersRef.observe(.childRemoved) { [weak self] snapshot in
            guard let self = self else { return }
            let userId = snapshot.key
            DispatchQueue.main.async {
                self.activeUsers.removeAll { $0.id == userId }
                print("👋 User left: \(userId)")
            }
        }
        
        print("👀 Started observing user presence")
    }
    
    private func handleUserUpdate(snapshot: DataSnapshot, excludeUserId: String?) {
        let userId = snapshot.key
        
        // Don't show self
        guard userId != excludeUserId else { return }
        
        guard let userData = snapshot.value as? [String: Any],
              let username = userData["username"] as? String,
              let colorHex = userData["color"] as? String,
              let isDrawing = userData["isDrawing"] as? Bool,
              let lastSeenTimestamp = userData["lastSeen"] as? TimeInterval else {
            return
        }
        
        // Firebase timestamps are in milliseconds
        let lastSeen = Date(timeIntervalSince1970: lastSeenTimestamp / 1000)
        let now = Date()
        
        // Check if user is still active
        guard now.timeIntervalSince(lastSeen) < presenceThreshold else {
            // Remove inactive user
            DispatchQueue.main.async {
                self.activeUsers.removeAll { $0.id == userId }
            }
            return
        }
        
        let color = Color(hex: colorHex) ?? .gray
        
        let remoteUser = RemoteUser(
            id: userId,
            username: username,
            color: color,
            trail: [],
            isDrawing: isDrawing,
            lastSeen: lastSeen
        )
        
        DispatchQueue.main.async {
            if let index = self.activeUsers.firstIndex(where: { $0.id == userId }) {
                self.activeUsers[index] = remoteUser
            } else {
                self.activeUsers.append(remoteUser)
                print("👋 User joined: \(username)")
            }
        }
    }
    
    // MARK: - Helpers
    
    func getActiveUsernames() -> [String] {
        return activeUsers.map { $0.username }
    }
    
    func getUserCount() -> Int {
        return activeUsers.count
    }
    
    func getPresenceText() -> String {
        let count = activeUsers.count
        if count == 0 {
            return ""
        } else if count == 1 {
            return "\(activeUsers[0].username) is here"
        } else if count == 2 {
            return "\(activeUsers[0].username) and \(activeUsers[1].username) are here"
        } else {
            let firstTwo = activeUsers.prefix(2).map { $0.username }.joined(separator: ", ")
            return "\(firstTwo) and \(count - 2) others are here"
        }
    }
    
    func getBottomStatusText(isConnected: Bool = true) -> String {
        // Show connecting status if offline
        if !isConnected {
            return "• CONNECTING..."
        }
        
        let count = activeUsers.count
        if count == 0 {
            return "• ONLINE"
        } else if count == 1 {
            return "• \(activeUsers[0].username.uppercased()) IS ALSO HERE"
        } else if count == 2 {
            return "• \(activeUsers[0].username.uppercased()) & \(activeUsers[1].username.uppercased()) ARE ALSO HERE"
        } else {
            let firstTwo = activeUsers.prefix(2).map { $0.username.uppercased() }
            let remaining = count - 2
            let humanText = remaining == 1 ? "HUMAN" : "HUMANS"
            return "• \(firstTwo[0]), \(firstTwo[1]) +\(remaining) \(humanText) HERE"
        }
    }
    
    // MARK: - Cleanup
    
    func stopObserving() {
        usersRef?.removeAllObservers()
        print("🔌 Stopped observing user presence")
    }
    
    deinit {
        stopObserving()
    }
}

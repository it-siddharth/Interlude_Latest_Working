//
//  FirebaseManager.swift
//  Interlude
//
//  Core Firebase integration for real-time collaborative drawing
//

import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseDatabase
import Combine
import UIKit

@Observable
class FirebaseManager {
    static let shared = FirebaseManager()
    
    // MARK: - Properties
    
    private var auth: Auth
    private var database: DatabaseReference
    private var connectedRef: DatabaseReference
    private var presenceRef: DatabaseReference?
    
    var isConnected: Bool = false
    var currentUserId: String?
    var isAuthenticated: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    private init() {
        // Configure Firebase
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        
        self.auth = Auth.auth()
        self.database = Database.database().reference()
        self.connectedRef = Database.database().reference(withPath: ".info/connected")
        
        // Check if already authenticated
        if let user = auth.currentUser {
            self.currentUserId = user.uid
            self.isAuthenticated = true
        }
        
        setupConnectionMonitoring()
    }
    
    // MARK: - Authentication
    
    func authenticateAnonymously(username: String, completion: @escaping (Result<String, Error>) -> Void) {
        auth.signInAnonymously { [weak self] authResult, error in
            guard let self = self else { return }
            
            if let error = error {
                print("❌ Firebase Auth Error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let user = authResult?.user else {
                let error = NSError(domain: "FirebaseManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "No user returned from authentication"])
                completion(.failure(error))
                return
            }
            
            self.currentUserId = user.uid
            self.isAuthenticated = true
            print("✅ Firebase Auth Success: \(user.uid)")
            
            // Save username to Firebase
            self.saveUserProfile(userId: user.uid, username: username) { result in
                switch result {
                case .success:
                    self.setupPresenceSystem(userId: user.uid)
                    completion(.success(user.uid))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - User Profile
    
    private func saveUserProfile(userId: String, username: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let userRef = database.child("interlude/users/\(userId)")
        
        let color = generateColorFromUserId(userId)
        
        let userData: [String: Any] = [
            "username": username,
            "color": color,
            "isDrawing": false,
            "lastSeen": ServerValue.timestamp()
        ]
        
        userRef.setValue(userData) { error, _ in
            if let error = error {
                print("❌ Failed to save user profile: \(error.localizedDescription)")
                completion(.failure(error))
            } else {
                print("✅ User profile saved: \(username)")
                completion(.success(()))
            }
        }
    }
    
    func updateDrawingStatus(isDrawing: Bool) {
        guard let userId = currentUserId else { return }
        let userRef = database.child("interlude/users/\(userId)")
        userRef.updateChildValues(["isDrawing": isDrawing, "lastSeen": ServerValue.timestamp()])
    }
    
    // MARK: - Presence System
    
    private func setupPresenceSystem(userId: String) {
        let userRef = database.child("interlude/users/\(userId)")
        presenceRef = userRef
        
        // When connected, update lastSeen
        connectedRef.observe(.value) { snapshot in
            guard let connected = snapshot.value as? Bool,
                  connected else { return }
            
            print("✅ Firebase connected")
            
            // Update lastSeen on connection
            userRef.updateChildValues(["lastSeen": ServerValue.timestamp()])
            
            // Set up onDisconnect to mark user as offline
            userRef.onDisconnectUpdateChildValues([
                "isDrawing": false,
                "lastSeen": ServerValue.timestamp()
            ])
        }
    }
    
    private func setupConnectionMonitoring() {
        connectedRef.observe(.value) { [weak self] snapshot in
            guard let connected = snapshot.value as? Bool else { return }
            
            // DEBUG: Add timestamp for connection tracking
            let timestamp = Date().timeIntervalSince1970
            let timeStr = Date().description
            
            DispatchQueue.main.async {
                self?.isConnected = connected
                if connected {
                    print("🟢 Firebase connection established at \(timestamp) (\(timeStr))")
                } else {
                    print("🔴 Firebase connection lost at \(timestamp) (\(timeStr))")
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func generateColorFromUserId(_ userId: String) -> String {
        // Generate consistent color from userId hash
        let hash = abs(userId.hashValue)
        let hue = hash % 360
        
        // Convert HSB to RGB, then to hex
        let color = UIColor(hue: CGFloat(hue) / 360.0, saturation: 0.7, brightness: 0.8, alpha: 1.0)
        
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
    
    // MARK: - Cleanup
    
    func disconnect() {
        connectedRef.removeAllObservers()
        presenceRef?.removeAllObservers()
        print("🔌 Firebase disconnected")
    }
    
    deinit {
        disconnect()
    }
}


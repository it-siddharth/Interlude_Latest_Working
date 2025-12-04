//
//  OnboardingManager.swift
//  Interlude
//
//  Manages onboarding state and user preferences
//

import Foundation
import UserNotifications

@Observable
class OnboardingManager {
    static let shared = OnboardingManager()
    
    private let hasCompletedKey = "hasCompletedOnboarding"
    private let usernameKey = "userUsername"
    private let dailyNotificationIdentifier = "interlude.dailyReminder"
    private let testNotificationIdentifier = "interlude.testReminder"
    
    // Array of notification messages to randomly choose from
    private let notificationMessages = [
        "What will you create that won't last?",
        "Start your day with light.",
        "Your daily pause.",
        "The canvas never sleeps.",
        "Others are drawing. Join them.",
        "Your daily invitation to be present.",
        "The canvas is waiting.",
        "Light awaits your touch.",
        "No pressure. Just presence.",
        "Make light. Make contact."
    ]
    
    var hasCompletedOnboarding: Bool {
        get {
            UserDefaults.standard.bool(forKey: hasCompletedKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hasCompletedKey)
        }
    }
    
    var username: String {
        get {
            UserDefaults.standard.string(forKey: usernameKey) ?? ""
        }
        set {
            UserDefaults.standard.set(newValue, forKey: usernameKey)
        }
    }
    
    private init() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }
    
    func completeOnboarding() {
        // Trigger Firebase authentication with username
        // IMPORTANT: Don't set hasCompletedOnboarding until auth succeeds
        // This ensures drawing works on first launch AND handles edge cases like:
        // - App killed during auth
        // - Network failures during auth
        let firebaseManager = FirebaseManager.shared
        firebaseManager.authenticateAnonymously(username: username) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let userId):
                print("✅ Firebase authenticated successfully: \(userId)")
                // Only mark onboarding complete AFTER successful auth
                // This ensures drawing will work immediately
                self.hasCompletedOnboarding = true
                
                // Notify ContentView to transition to HomeView
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: NSNotification.Name("OnboardingCompleted"), object: nil)
                }
                
            case .failure(let error):
                print("❌ Firebase authentication failed: \(error.localizedDescription)")
                // On auth failure, still mark complete but user will need to restart app
                // Firebase will retry auth on next launch via auth.currentUser check
                self.hasCompletedOnboarding = true
                
                // Still transition to HomeView - it will show fallback until auth works
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: NSNotification.Name("OnboardingCompleted"), object: nil)
                }
            }
        }
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
    }
    
    func requestNotificationPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, error in
            if let error {
                print("[Notifications] Authorization error: \(error.localizedDescription)")
            }
            if granted {
                self?.scheduleDailyReminder()
            } else {
                self?.clearDailyReminder()
            }
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    func scheduleDailyReminder() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { [weak self] settings in
            guard let self else { return }
            guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional || settings.authorizationStatus == .ephemeral else {
                return
            }
            center.removePendingNotificationRequests(withIdentifiers: [self.dailyNotificationIdentifier])
            let content = UNMutableNotificationContent()
            content.title = "Interlude"
            content.body = self.notificationMessages.randomElement() ?? "Your daily invitation to be present."
            content.sound = .default
            
            var components = DateComponents()
            components.hour = 10
            components.minute = 0
            // No timezone specified - uses user's local timezone
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: self.dailyNotificationIdentifier, content: content, trigger: trigger)
            center.add(request) { error in
                if let error {
                    print("[Notifications] Scheduling error: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func clearDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [dailyNotificationIdentifier])
    }
    
    func forceSendTestNotification() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { [weak self] settings in
            guard let self else { return }
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                break
            case .notDetermined:
                DispatchQueue.main.async {
                    self.requestNotificationPermission { granted in
                        if granted {
                            self.forceSendTestNotification()
                        }
                    }
                }
                return
            case .denied:
                print("[Notifications] Cannot send test notification without permission.")
                return
            @unknown default:
                return
            }
            center.removePendingNotificationRequests(withIdentifiers: [self.testNotificationIdentifier])
            let content = UNMutableNotificationContent()
            content.title = "Interlude (Test)"
            content.body = self.notificationMessages.randomElement() ?? "Your daily invitation to be present."
            content.sound = .default
            let request = UNNotificationRequest(identifier: self.testNotificationIdentifier, content: content, trigger: nil)
            center.add(request) { error in
                if let error {
                    print("[Notifications] Test notification error: \(error.localizedDescription)")
                }
            }
        }
    }
}

final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    private override init() {
        super.init()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}


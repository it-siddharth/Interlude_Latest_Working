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
        hasCompletedOnboarding = true
        
        // Trigger Firebase authentication with username (non-blocking)
        let firebaseManager = FirebaseManager.shared
        firebaseManager.authenticateAnonymously(username: username) { result in
            switch result {
            case .success(let userId):
                print("✅ Firebase authenticated successfully: \(userId)")
            case .failure(let error):
                print("❌ Firebase authentication failed: \(error.localizedDescription)")
                // Note: We still complete onboarding even if Firebase fails
                // User can retry on next app launch
            }
        }
        
        // Notify ContentView to transition to HomeView immediately
        // Don't wait for Firebase - HomeView will show fallback if auth isn't ready
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: NSNotification.Name("OnboardingCompleted"), object: nil)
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


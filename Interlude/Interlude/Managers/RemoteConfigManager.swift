//
//  RemoteConfigManager.swift
//  Interlude
//
//  Manages Firebase Remote Config for dynamic colors and copy
//

import Foundation
import FirebaseRemoteConfig
import SwiftUI

@Observable
class RemoteConfigManager {
    static let shared = RemoteConfigManager()
    
    private var remoteConfig: RemoteConfig
    
    // MARK: - Initialization
    
    private init() {
        remoteConfig = RemoteConfig.remoteConfig()
        
        // Configure settings
        let settings = RemoteConfigSettings()
        #if DEBUG
        // Faster fetches for development (no minimum interval)
        settings.minimumFetchInterval = 0
        #else
        // Production: fetch at most every 12 hours (temporarily set to 0 for testing)
        settings.minimumFetchInterval = 0  // TODO: Change back to 43200 after testing
        #endif
        remoteConfig.configSettings = settings
        
        // Set defaults from bundled values
        remoteConfig.setDefaults(defaultValues)
        
        // Immediately activate any previously cached values (from last fetch)
        remoteConfig.activate { changed, error in
            if let error = error {
                print("📡 Remote Config activate error: \(error.localizedDescription)")
            } else {
                print("📡 Remote Config activated cached values (changed: \(changed))")
            }
        }
        
        print("📡 RemoteConfigManager initialized")
    }
    
    // MARK: - Default Values
    
    private var defaultValues: [String: NSObject] {
        [
            // Colors (hex strings)
            "color_a": "#FF66B2" as NSObject,           // Warm pink/magenta
            "color_b": "#FF9973" as NSObject,           // Coral/peach
            "color_c": "#FFD980" as NSObject,           // Warm yellow
            "color_bg": "#FF679F" as NSObject,          // Pink background
            
            // HomeView copy
            "home_heading_alone": "You are here." as NSObject,
            "home_heading_with_others": "You are here.\nSo are others." as NSObject,
            "home_subtitle_alone": "WHILE WE WAIT FOR OTHERS, WHY NOT DRAW?" as NSObject,
            "home_subtitle_with_others": "THE CANVAS IS NOW BEING SHARED. DRAW TOGETHER." as NSObject,
            
            // Onboarding Screen 1
            "onboarding_screen1_heading": "What if connection\nrequired nothing but\nshowing up?" as NSObject,
            "onboarding_screen1_subtitle": "NO LIKES. NO FOLLOWS.\nJUST PRESENCE." as NSObject,
            
            // Onboarding Screen 2
            "onboarding_screen2_heading": "Digital spaces feel cold.\nLet's make one warm." as NSObject,
            
            // Onboarding Screen 4 (Screen3 - Draw)
            "onboarding_screen4_label": "HOW IT WORKS" as NSObject,
            "onboarding_screen4_heading": "Your screen,\na global canvas.\nDraw what you feel." as NSObject,
            
            // Onboarding Screen 5 (Screen4 - Connection)
            "onboarding_screen5_label": "HOW IT WORKS" as NSObject,
            "onboarding_screen5_heading": "When others draw near you, you'll feel a vibration. A moment of connection." as NSObject,
            
            // Onboarding Screen 6 (Screen5 - Zen)
            "onboarding_screen6_label": "HOW IT WORKS" as NSObject,
            "onboarding_screen6_heading": "& That's it.\nNothing more.\nNothing less." as NSObject,
            
            // Onboarding Screen 7 (Notifications)
            "onboarding_screen7_heading": "A single daily reminder." as NSObject,
            "onboarding_screen7_body": "A SOFT REMINDER THAT THIS SPACE IS HERE. COME WHEN YOU'RE READY. NO URGENCY. NO PRESSURE.\n\nJUST PRESENCE." as NSObject,
            "onboarding_screen7_button": "ALLOW NOTIFICATIONS" as NSObject,
            "onboarding_screen7_note": "THIS IS A MANDATORY STEP." as NSObject,
            
            // Onboarding Screen 8 (Username)
            "onboarding_screen8_heading": "Choose your display name" as NSObject,
            "onboarding_screen8_body": "CHOOSE A NAME. BE WHOEVER YOU WANT TO BE. NAMES AND LABELS DON'T MATTER.\n\nWHAT MATTERS IS YOU ARE HERE. NOW." as NSObject,
            "onboarding_screen8_button": "CONFIRM YOUR NAME" as NSObject,
            "onboarding_screen8_note": "THIS IS A MANDATORY STEP\n& IT CANNOT BE REVERSED." as NSObject,
            
            // Onboarding Screen 9 (Welcome) - uses {username} placeholder
            "onboarding_screen9_heading": "Welcome {username}.\nTake a deep breath.\n\nEverything here is temporary. Including this moment." as NSObject,
            
            // InfoSheet copy
            "info_header": "-WHAT IS THIS APP-" as NSObject,
            "info_heading": "We've forgotten what it means to be present without being seen. This is a reminder." as NSObject,
            "info_body": "This app is a personal exploration in creating digital spaces that don't demand anything from you. No profile to build. No content to create. No identity to maintain.\n\nInterlude creates a space where strangers can sense each other, intersect for a moment, and then let go. You draw light that disappears. Someone else does too. When your paths touch, you feel it. A vibration.\n\nNothing is captured. Nothing accumulates." as NSObject,
            
            // CTA labels
            "info_suggestion_title": "HAVE A SUGGESTION?" as NSObject,
            "info_suggestion_body": "I WOULD LOVE TO KNOW WHAT YOU\nTHINK ABOUT THIS PROJECT OR\nIF YOU ENCOUNTER ANY BUGS." as NSObject,
            "info_rating_title": "LIKE THE APP?" as NSObject,
            "info_rating_body": "PLS DROP A RATING.\nITS FREE." as NSObject,
            
            // Navigation prompts
            "tap_to_proceed": "TAP TO PROCEED." as NSObject,
            "tap_and_hold_to_proceed": "tap and hold to proceed." as NSObject,
        ]
    }
    
    // MARK: - Fetch & Activate
    
    /// Fetches remote config and activates it. Call on app launch.
    func fetchAndActivate(completion: ((Bool) -> Void)? = nil) {
        remoteConfig.fetchAndActivate { status, error in
            if let error = error {
                print("❌ Remote Config fetch error: \(error.localizedDescription)")
                completion?(false)
                return
            }
            
            switch status {
            case .successFetchedFromRemote:
                print("✅ Remote Config: Fetched new values from server")
            case .successUsingPreFetchedData:
                print("✅ Remote Config: Using pre-fetched/cached data")
            case .error:
                print("⚠️ Remote Config: Error status")
            @unknown default:
                print("⚠️ Remote Config: Unknown status")
            }
            
            completion?(status != .error)
        }
    }
    
    // MARK: - Color Getters
    
    func getColor(forKey key: String) -> Color {
        let hexString = remoteConfig.configValue(forKey: key).stringValue
        return Color(hexString: hexString)
    }
    
    var colorA: Color { getColor(forKey: "color_a") }
    var colorB: Color { getColor(forKey: "color_b") }
    var colorC: Color { getColor(forKey: "color_c") }
    var colorBg: Color { getColor(forKey: "color_bg") }
    
    /// Returns all four theme colors as an array (for shuffling)
    var themeColors: [Color] {
        [colorA, colorB, colorC, colorBg]
    }
    
    // MARK: - String Getters
    
    func getString(forKey key: String) -> String {
        return remoteConfig.configValue(forKey: key).stringValue
    }
    
    // HomeView strings
    var homeHeadingAlone: String { getString(forKey: "home_heading_alone") }
    var homeHeadingWithOthers: String { getString(forKey: "home_heading_with_others") }
    var homeSubtitleAlone: String { getString(forKey: "home_subtitle_alone") }
    var homeSubtitleWithOthers: String { getString(forKey: "home_subtitle_with_others") }
    
    // Onboarding strings
    var onboardingScreen1Heading: String { getString(forKey: "onboarding_screen1_heading") }
    var onboardingScreen1Subtitle: String { getString(forKey: "onboarding_screen1_subtitle") }
    var onboardingScreen2Heading: String { getString(forKey: "onboarding_screen2_heading") }
    var onboardingScreen4Label: String { getString(forKey: "onboarding_screen4_label") }
    var onboardingScreen4Heading: String { getString(forKey: "onboarding_screen4_heading") }
    var onboardingScreen5Label: String { getString(forKey: "onboarding_screen5_label") }
    var onboardingScreen5Heading: String { getString(forKey: "onboarding_screen5_heading") }
    var onboardingScreen6Label: String { getString(forKey: "onboarding_screen6_label") }
    var onboardingScreen6Heading: String { getString(forKey: "onboarding_screen6_heading") }
    var onboardingScreen7Heading: String { getString(forKey: "onboarding_screen7_heading") }
    var onboardingScreen7Body: String { getString(forKey: "onboarding_screen7_body") }
    var onboardingScreen7Button: String { getString(forKey: "onboarding_screen7_button") }
    var onboardingScreen7Note: String { getString(forKey: "onboarding_screen7_note") }
    var onboardingScreen8Heading: String { getString(forKey: "onboarding_screen8_heading") }
    var onboardingScreen8Body: String { getString(forKey: "onboarding_screen8_body") }
    var onboardingScreen8Button: String { getString(forKey: "onboarding_screen8_button") }
    var onboardingScreen8Note: String { getString(forKey: "onboarding_screen8_note") }
    var onboardingScreen9Heading: String { getString(forKey: "onboarding_screen9_heading") }
    
    /// Screen 9 heading with username substituted
    func onboardingScreen9Heading(username: String) -> String {
        return onboardingScreen9Heading.replacingOccurrences(of: "{username}", with: username)
    }
    
    // InfoSheet strings
    var infoHeader: String { getString(forKey: "info_header") }
    var infoHeading: String { getString(forKey: "info_heading") }
    var infoBody: String { getString(forKey: "info_body") }
    var infoSuggestionTitle: String { getString(forKey: "info_suggestion_title") }
    var infoSuggestionBody: String { getString(forKey: "info_suggestion_body") }
    var infoRatingTitle: String { getString(forKey: "info_rating_title") }
    var infoRatingBody: String { getString(forKey: "info_rating_body") }
    
    // Navigation prompts
    var tapToProceed: String { getString(forKey: "tap_to_proceed") }
    var tapAndHoldToProceed: String { getString(forKey: "tap_and_hold_to_proceed") }
}

// MARK: - Color Hex Extension

extension Color {
    /// Initialize Color from hex string (e.g., "#FF66B2" or "FF66B2")
    /// Returns white if parsing fails
    init(hexString: String) {
        var hexSanitized = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        guard hexSanitized.count == 6 else {
            self = .white
            return
        }
        
        var rgbValue: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgbValue) else {
            self = .white
            return
        }
        
        let red = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = Double(rgbValue & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue)
    }
}


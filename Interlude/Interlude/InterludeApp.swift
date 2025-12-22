//
//  InterludeApp.swift
//  Interlude
//
//  Created by Siddharth on 04/11/25.
//

import SwiftUI
import FirebaseCore

@main
struct InterludeApp: App {
    
    init() {
        // Configure Firebase
        FirebaseApp.configure()
        print("🔥 Firebase configured")
        
        // Fetch Remote Config (non-blocking, async)
        // First fetch populates cache, subsequent launches use cached values
        print("📡 Starting Remote Config fetch...")
        RemoteConfigManager.shared.fetchAndActivate { success in
            if success {
                print("📡 Remote Config fetched successfully!")
                // Debug: Print current values from Remote Config
                print("📡 DEBUG - home_heading_alone = '\(RemoteConfigManager.shared.homeHeadingAlone)'")
                print("📡 DEBUG - color_bg from config = checking...")
                let config = RemoteConfigManager.shared
                print("📡 DEBUG - colorA = \(config.colorA)")
                print("📡 DEBUG - colorBg = \(config.colorBg)")
            } else {
                print("📡 Remote Config fetch failed - using cached/default values")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

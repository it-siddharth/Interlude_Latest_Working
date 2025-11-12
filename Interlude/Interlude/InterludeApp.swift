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
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

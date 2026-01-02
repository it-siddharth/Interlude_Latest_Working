//
//  CopyManager.swift
//  Interlude
//
//  Provides all app copy/text strings from Remote Config
//  This is an @Observable wrapper around RemoteConfigManager for SwiftUI views
//

import SwiftUI

@Observable
class CopyManager {
    static let shared = CopyManager()
    
    private let config = RemoteConfigManager.shared
    
    private init() {}
    
    // MARK: - HomeView Copy
    
    var homeHeadingAlone: String { config.homeHeadingAlone }
    var homeHeadingWithOthers: String { config.homeHeadingWithOthers }
    var homeSubtitleAlone: String { config.homeSubtitleAlone }
    var homeSubtitleWithOthers: String { config.homeSubtitleWithOthers }
    
    /// Returns the appropriate heading based on presence
    func homeHeading(hasOthers: Bool) -> String {
        hasOthers ? homeHeadingWithOthers : homeHeadingAlone
    }
    
    /// Returns the appropriate subtitle based on presence
    func homeSubtitle(hasOthers: Bool) -> String {
        hasOthers ? homeSubtitleWithOthers : homeSubtitleAlone
    }
    
    // MARK: - Onboarding Copy
    
    // Screen 1
    var onboardingScreen1Heading: String { config.onboardingScreen1Heading }
    var onboardingScreen1Subtitle: String { config.onboardingScreen1Subtitle }
    
    // Screen 2
    var onboardingScreen2Heading: String { config.onboardingScreen2Heading }
    
    // Screen 4 (Draw)
    var onboardingScreen4Label: String { config.onboardingScreen4Label }
    var onboardingScreen4Heading: String { config.onboardingScreen4Heading }
    
    // Screen 5 (Connection)
    var onboardingScreen5Label: String { config.onboardingScreen5Label }
    var onboardingScreen5Heading: String { config.onboardingScreen5Heading }
    
    // Screen 6 (Zen)
    var onboardingScreen6Label: String { config.onboardingScreen6Label }
    var onboardingScreen6Heading: String { config.onboardingScreen6Heading }
    
    // Screen 7 (Notifications)
    var onboardingScreen7Heading: String { config.onboardingScreen7Heading }
    var onboardingScreen7Body: String { config.onboardingScreen7Body }
    var onboardingScreen7Button: String { config.onboardingScreen7Button }
    var onboardingScreen7Note: String { config.onboardingScreen7Note }
    
    // Screen 8 (Username)
    var onboardingScreen8Heading: String { config.onboardingScreen8Heading }
    var onboardingScreen8Body: String { config.onboardingScreen8Body }
    var onboardingScreen8Button: String { config.onboardingScreen8Button }
    var onboardingScreen8Note: String { config.onboardingScreen8Note }
    
    // Screen 9 (Welcome)
    func onboardingScreen9Heading(username: String) -> String {
        config.onboardingScreen9Heading(username: username)
    }
    
    // MARK: - InfoSheet Copy
    
    var infoHeader: String { config.infoHeader }
    var infoHeading: String { config.infoHeading }
    var infoBody: String { config.infoBody }
    var infoSuggestionTitle: String { config.infoSuggestionTitle }
    var infoSuggestionBody: String { config.infoSuggestionBody }
    var infoRatingTitle: String { config.infoRatingTitle }
    var infoRatingBody: String { config.infoRatingBody }
    
    // MARK: - Navigation Prompts
    
    var tapToProceed: String { config.tapToProceed }
    var tapAndHoldToProceed: String { config.tapAndHoldToProceed }
}



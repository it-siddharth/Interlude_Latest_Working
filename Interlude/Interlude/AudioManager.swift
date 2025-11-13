//
//  AudioManager.swift
//  Interlude
//
//  Background audio manager for ambient sound playback
//

import SwiftUI
import AVFoundation

@Observable
class AudioManager {
    static let shared = AudioManager()
    
    private var audioPlayer: AVAudioPlayer?
    var isMuted: Bool = false {
        didSet {
            updateAudioState()
        }
    }
    
    private init() {
        setupAudioSession()
        setupAudioPlayer()
    }
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error.localizedDescription)")
        }
    }
    
    private func setupAudioPlayer() {
        // AudioManager is a placeholder for future file-based audio
        // Currently, the app uses MeditativeAudioEngine for procedural audio generation
        // If you want to add a background audio file in the future:
        // 1. Add your audio file (e.g., "ambient.mp3") to the Xcode project
        // 2. Uncomment and update the code below
        
        /*
        guard let soundURL = Bundle.main.url(forResource: "ambient", withExtension: "mp3") else {
            print("Audio file not found.")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.numberOfLoops = -1 // Loop indefinitely
            audioPlayer?.volume = 0.3
            audioPlayer?.prepareToPlay()
        } catch {
            print("Failed to initialize audio player: \(error.localizedDescription)")
        }
        */
    }
    
    func play() {
        guard !isMuted, let player = audioPlayer else { return }
        if !player.isPlaying {
            player.play()
        }
    }
    
    func pause() {
        audioPlayer?.pause()
    }
    
    func toggleMute() {
        isMuted.toggle()
    }
    
    private func updateAudioState() {
        if isMuted {
            pause()
        } else {
            play()
        }
    }
    
    func setVolume(_ volume: Float) {
        audioPlayer?.volume = min(max(volume, 0.0), 1.0)
    }
}


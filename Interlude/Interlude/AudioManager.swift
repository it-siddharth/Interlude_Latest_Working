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
        // For now, using a system sound as placeholder
        // To add custom audio: place your audio file (e.g., "ambient.mp3") in the project
        // and update the resource name below
        
        // Using a generated ambient tone as a placeholder
        // You can replace this with: Bundle.main.url(forResource: "your-audio-file", withExtension: "mp3")
        
        // Creating a simple ambient sound using system resources
        // This is a placeholder - user should add their own ambient audio file
        guard let soundURL = Bundle.main.url(forResource: "ambient", withExtension: "mp3") else {
            print("Audio file not found. Add 'ambient.mp3' to your project to enable background music.")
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


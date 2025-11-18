//
//  MeditativeAudioEngine.swift
//  Interlude
//
//  Programmatic audio generation engine for meditative music
//

import AVFoundation
import Foundation

// MARK: - Audio Mode Enum

enum MeditativeAudioMode: String, CaseIterable {
    case pureDrone = "Pure Drone"
    case ambientPads = "Ambient Pads"
    case bellsAndDrone = "Bells & Drone"
    case binauralMeditation = "Binaural Meditation"
    case dynamicGenerative = "Dynamic Generative"
}

// MARK: - Meditative Audio Engine

@Observable
class MeditativeAudioEngine {
    
    // MARK: - Properties
    
    private let engine = AVAudioEngine()
    private let mainMixer = AVAudioMixerNode()
    
    // Audio layer nodes
    private let dronePlayerNode = AVAudioPlayerNode()
    private let padsPlayerNode = AVAudioPlayerNode()
    private let bellsPlayerNode = AVAudioPlayerNode()
    private let binauralPlayerNode = AVAudioPlayerNode()
    
    // Effects nodes
    private let reverbNode = AVAudioUnitReverb()
    private let eqNode = AVAudioUnitEQ(numberOfBands: 3)
    
    // State
    var isPlaying: Bool = false
    var currentMode: MeditativeAudioMode = .pureDrone {
        didSet {
            if isPlaying {
                updateModeConfiguration()
            }
        }
    }
    
    var masterVolume: Float = 0.6 {
        didSet {
            mainMixer.outputVolume = masterVolume
        }
    }
    
    var droneVolume: Float = 0.7 {
        didSet {
            dronePlayerNode.volume = droneVolume
        }
    }
    
    var padsVolume: Float = 0.5 {
        didSet {
            padsPlayerNode.volume = padsVolume
        }
    }
    
    var bellsVolume: Float = 0.6 {
        didSet {
            bellsPlayerNode.volume = bellsVolume
        }
    }
    
    var binauralVolume: Float = 0.4 {
        didSet {
            binauralPlayerNode.volume = binauralVolume
        }
    }
    
    var dynamicResponseEnabled: Bool = true
    
    // Audio format - optimized for lower CPU usage
    private let sampleRate: Double = 24000 // Reduced from 44100 to prevent HALC overload
    private let channelCount: AVAudioChannelCount = 2
    private var audioFormat: AVAudioFormat {
        AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: channelCount)!
    }
    
    // Wave table cache
    private var sineWaveTable: [Float] = []
    private var triangleWaveTable: [Float] = []
    private let waveTableSize = 1024
    
    // Touch response state
    private var activeBellTones: [(frequency: Float, startTime: TimeInterval, pan: Float)] = []
    private var lastDroneModulation: TimeInterval = 0
    
    // Melodic sequencer
    private var melodyTimer: Timer?
    private var melodyIndex: Int = 0
    private var rhythmPattern: [Double] = []
    private var rhythmIndex: Int = 0
    
    // MARK: - Initialization
    
    init() {
        setupAudioSession()
        generateWaveTables()
        setupAudioGraph()
    }
    
    // MARK: - Audio Session Setup
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    // MARK: - Wave Table Generation
    
    private func generateWaveTables() {
        // Generate sine wave table
        sineWaveTable = (0..<waveTableSize).map { i in
            sin(2.0 * .pi * Float(i) / Float(waveTableSize))
        }
        
        // Generate triangle wave table
        triangleWaveTable = (0..<waveTableSize).map { i in
            let phase = Float(i) / Float(waveTableSize)
            if phase < 0.25 {
                return phase * 4.0
            } else if phase < 0.75 {
                return 2.0 - phase * 4.0
            } else {
                return phase * 4.0 - 4.0
            }
        }
    }
    
    // MARK: - Audio Graph Setup
    
    private func setupAudioGraph() {
        // Attach all nodes
        engine.attach(dronePlayerNode)
        engine.attach(padsPlayerNode)
        engine.attach(bellsPlayerNode)
        engine.attach(binauralPlayerNode)
        engine.attach(mainMixer)
        engine.attach(reverbNode)
        engine.attach(eqNode)
        
        // Configure reverb for spacious, meditative quality (optimized mix ratio)
        reverbNode.loadFactoryPreset(.largeHall)
        reverbNode.wetDryMix = 20 // Reduced from 35 to lower CPU load and improve clarity
        
        // Configure EQ for warm, mellow tone
        // Low band: gentle boost for warmth
        eqNode.bands[0].filterType = .lowShelf
        eqNode.bands[0].frequency = 120
        eqNode.bands[0].gain = 2.0
        eqNode.bands[0].bypass = false
        
        // Mid band: slight cut to reduce harshness
        eqNode.bands[1].filterType = .parametric
        eqNode.bands[1].frequency = 2000
        eqNode.bands[1].bandwidth = 1.0
        eqNode.bands[1].gain = -3.0
        eqNode.bands[1].bypass = false
        
        // High band: gentle roll-off for smoothness
        eqNode.bands[2].filterType = .highShelf
        eqNode.bands[2].frequency = 8000
        eqNode.bands[2].gain = -2.0
        eqNode.bands[2].bypass = false
        
        // Connect audio graph
        // Each player -> mainMixer -> reverb -> EQ -> output
        engine.connect(dronePlayerNode, to: mainMixer, format: audioFormat)
        engine.connect(padsPlayerNode, to: mainMixer, format: audioFormat)
        engine.connect(bellsPlayerNode, to: mainMixer, format: audioFormat)
        engine.connect(binauralPlayerNode, to: mainMixer, format: audioFormat)
        engine.connect(mainMixer, to: reverbNode, format: audioFormat)
        engine.connect(reverbNode, to: eqNode, format: audioFormat)
        engine.connect(eqNode, to: engine.mainMixerNode, format: audioFormat)
        
        // Set initial volumes
        dronePlayerNode.volume = droneVolume
        padsPlayerNode.volume = padsVolume
        bellsPlayerNode.volume = bellsVolume
        binauralPlayerNode.volume = binauralVolume
        mainMixer.outputVolume = masterVolume
        
        // Prepare engine
        engine.prepare()
    }
    
    // MARK: - Playback Control
    
    func play() {
        guard !isPlaying else { return }
        
        do {
            try engine.start()
            isPlaying = true
            updateModeConfiguration()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    func pause() {
        guard isPlaying else { return }
        
        stopAllLayers()
        stopMelody()
        engine.pause()
        isPlaying = false
    }
    
    func stop() {
        pause()
        activeBellTones.removeAll()
    }
    
    private func stopAllLayers() {
        dronePlayerNode.stop()
        padsPlayerNode.stop()
        bellsPlayerNode.stop()
        binauralPlayerNode.stop()
    }
    
    // MARK: - Mode Configuration
    
    private func updateModeConfiguration() {
        stopAllLayers()
        
        switch currentMode {
        case .pureDrone:
            startPureDroneMode()
        case .ambientPads:
            startAmbientPadsMode()
        case .bellsAndDrone:
            startBellsAndDroneMode()
        case .binauralMeditation:
            startBinauralMeditationMode()
        case .dynamicGenerative:
            startDynamicGenerativeMode()
        }
    }
    
    private func startPureDroneMode() {
        // Single continuous tone with slow harmonic shifts
        let buffer = generateDroneBuffer(frequency: 80, harmonics: 1, duration: 4.0) // Reduced harmonics and duration
        scheduleContinuousBuffer(buffer, on: dronePlayerNode)
        // Add gentle melodic bells
        startMelody(scale: [80, 90, 96, 108, 120], interval: 8.0)
    }
    
    private func startAmbientPadsMode() {
        // Layered harmonics with gentle evolution
        let droneBuffer = generateDroneBuffer(frequency: 72, harmonics: 1, duration: 4.0) // Reduced harmonics
        let padsBuffer = generateHarmonicPadBuffer(baseFrequency: 144, duration: 6.0) // Further reduced
        
        scheduleContinuousBuffer(droneBuffer, on: dronePlayerNode)
        scheduleContinuousBuffer(padsBuffer, on: padsPlayerNode)
        // Add melodic sequence
        startMelody(scale: [144, 162, 192, 216, 243], interval: 6.0)
    }
    
    private func startBellsAndDroneMode() {
        // Base drone + touch-triggered bells
        let buffer = generateDroneBuffer(frequency: 90, harmonics: 1, duration: 4.0) // Reduced harmonics
        scheduleContinuousBuffer(buffer, on: dronePlayerNode)
        // Bells are triggered by touch events
        // Soft background melody
        startMelody(scale: [180, 202.5, 227, 270, 303], interval: 5.0)
    }
    
    private func startBinauralMeditationMode() {
        // Stereo binaural beats + drone + melodic pads
        let droneBuffer = generateDroneBuffer(frequency: 108, harmonics: 1, duration: 4.0) // Reduced harmonics
        let binauralBuffer = generateBinauralBuffer(baseFrequency: 200, beatFrequency: 10, duration: 4.0) // Further reduced
        // Add melodic harmonic pad for musicality
        let padsBuffer = generateMelodicPadBuffer(baseFrequency: 216, duration: 6.0) // Further reduced
        
        scheduleContinuousBuffer(droneBuffer, on: dronePlayerNode)
        scheduleContinuousBuffer(binauralBuffer, on: binauralPlayerNode)
        scheduleContinuousBuffer(padsBuffer, on: padsPlayerNode)
        // No bell notes - just smooth chord progression
    }
    
    private func startDynamicGenerativeMode() {
        // All layers active
        let droneBuffer = generateDroneBuffer(frequency: 81, harmonics: 2, duration: 4.0) // Reduced harmonics and duration
        let padsBuffer = generateHarmonicPadBuffer(baseFrequency: 162, duration: 6.0) // Further reduced
        
        scheduleContinuousBuffer(droneBuffer, on: dronePlayerNode)
        scheduleContinuousBuffer(padsBuffer, on: padsPlayerNode)
        // Rich melodic movement
        startMelody(scale: [162, 182, 203, 243, 273, 324], interval: 4.0)
    }
    
    private func scheduleContinuousBuffer(_ buffer: AVAudioPCMBuffer, on node: AVAudioPlayerNode) {
        node.stop()
        node.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        node.play()
    }
    
    // MARK: - Audio Buffer Generation
    
    private func generateDroneBuffer(frequency: Float, harmonics: Int, duration: Double) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        guard let leftChannel = buffer.floatChannelData?[0],
              let rightChannel = buffer.floatChannelData?[1] else {
            return buffer
        }
        
        let phaseIncrement = Float(waveTableSize) * frequency / Float(sampleRate)
        var phase: Float = 0
        
        for frame in 0..<Int(frameCount) {
            var sample: Float = 0
            
            // Add fundamental and harmonics
            for harmonic in 1...harmonics {
                let harmonicPhase = phase * Float(harmonic)
                let harmonicIndex = Int(harmonicPhase.truncatingRemainder(dividingBy: Float(waveTableSize)))
                let harmonicAmplitude = 1.0 / Float(harmonic) // Decreasing amplitude for higher harmonics
                sample += sineWaveTable[harmonicIndex] * harmonicAmplitude
            }
            
            // Normalize
            sample *= 0.3 / Float(harmonics)
            
            // Apply gentle amplitude envelope for smooth looping
            let loopProgress = Float(frame) / Float(frameCount)
            let envelope = 1.0 - abs(sin(loopProgress * .pi)) * 0.1
            sample *= envelope
            
            leftChannel[frame] = sample
            rightChannel[frame] = sample
            
            phase += phaseIncrement
            if phase >= Float(waveTableSize) {
                phase -= Float(waveTableSize)
            }
        }
        
        return buffer
    }
    
    private func generateHarmonicPadBuffer(baseFrequency: Float, duration: Double) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        guard let leftChannel = buffer.floatChannelData?[0],
              let rightChannel = buffer.floatChannelData?[1] else {
            return buffer
        }
        
        // Create a rich harmonic pad with multiple voices (reduced from 5 to 3 voices)
        let harmonicRatios: [Float] = [1.0, 1.5, 2.0] // Perfect intervals - reduced for performance
        var phases: [Float] = Array(repeating: 0, count: harmonicRatios.count)
        
        for frame in 0..<Int(frameCount) {
            var sample: Float = 0
            
            for (index, ratio) in harmonicRatios.enumerated() {
                let frequency = baseFrequency * ratio
                let phaseIncrement = Float(waveTableSize) * frequency / Float(sampleRate)
                
                let waveIndex = Int(phases[index].truncatingRemainder(dividingBy: Float(waveTableSize)))
                let amplitude = 0.2 / Float(harmonicRatios.count) // Increased slightly to compensate for fewer voices
                
                // Use only sine wave for cleaner, less CPU-intensive sound
                sample += sineWaveTable[waveIndex] * amplitude
                
                phases[index] += phaseIncrement
                if phases[index] >= Float(waveTableSize) {
                    phases[index] -= Float(waveTableSize)
                }
            }
            
            // Gentle modulation for organic feel
            let modulation = sin(Float(frame) * 0.0002) * 0.1 + 0.9
            sample *= modulation
            
            leftChannel[frame] = sample
            rightChannel[frame] = sample
        }
        
        return buffer
    }
    
    private func generateMelodicPadBuffer(baseFrequency: Float, duration: Double) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        guard let leftChannel = buffer.floatChannelData?[0],
              let rightChannel = buffer.floatChannelData?[1] else {
            return buffer
        }
        
        // Create melodic progression with chord changes
        // Using pentatonic-inspired intervals for meditative quality (reduced to 2 notes per chord)
        let chordProgression: [(fundamental: Float, intervals: [Float])] = [
            (baseFrequency, [1.0, 1.5]),           // Root chord - 2 notes only
            (baseFrequency * 1.125, [1.0, 1.5]),   // Second chord - 2 notes only
            (baseFrequency * 1.33, [1.0, 1.5]),    // Fifth chord - 2 notes only
            (baseFrequency, [1.0, 1.5])            // Back to root - 2 notes only
        ]
        
        let chordDuration = duration / Double(chordProgression.count)
        
        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let chordIndex = min(Int(time / chordDuration), chordProgression.count - 1)
            let chord = chordProgression[chordIndex]
            
            var sample: Float = 0
            
            // Generate each note in the chord
            for (index, interval) in chord.intervals.enumerated() {
                let frequency = chord.fundamental * interval
                let phaseIncrement = Float(waveTableSize) * frequency / Float(sampleRate)
                let phase = (Float(frame) * phaseIncrement).truncatingRemainder(dividingBy: Float(waveTableSize))
                let waveIndex = Int(phase)
                
                let amplitude = 0.12 / Float(chord.intervals.count)
                sample += sineWaveTable[waveIndex] * amplitude
            }
            
            // Smooth crossfade between chords
            let timeInChord = time.truncatingRemainder(dividingBy: chordDuration)
            let crossfadeDuration = 1.0
            var chordEnvelope: Float = 1.0
            
            if timeInChord < crossfadeDuration {
                // Fade in new chord
                chordEnvelope = Float(timeInChord / crossfadeDuration)
            } else if timeInChord > chordDuration - crossfadeDuration {
                // Fade out old chord
                chordEnvelope = Float((chordDuration - timeInChord) / crossfadeDuration)
            }
            
            // Add gentle LFO for organic movement
            let lfoRate = 0.3
            let lfo = sin(Float(time) * Float(lfoRate) * 2.0 * .pi) * 0.15 + 0.85
            
            sample *= chordEnvelope * lfo
            
            leftChannel[frame] = sample
            rightChannel[frame] = sample
        }
        
        return buffer
    }
    
    private func generateBinauralBuffer(baseFrequency: Float, beatFrequency: Float, duration: Double) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        guard let leftChannel = buffer.floatChannelData?[0],
              let rightChannel = buffer.floatChannelData?[1] else {
            return buffer
        }
        
        // Left ear: base frequency
        let leftFreq = baseFrequency
        // Right ear: base frequency + beat frequency
        let rightFreq = baseFrequency + beatFrequency
        
        let leftPhaseIncrement = Float(waveTableSize) * leftFreq / Float(sampleRate)
        let rightPhaseIncrement = Float(waveTableSize) * rightFreq / Float(sampleRate)
        
        var leftPhase: Float = 0
        var rightPhase: Float = 0
        
        for frame in 0..<Int(frameCount) {
            let leftIndex = Int(leftPhase.truncatingRemainder(dividingBy: Float(waveTableSize)))
            let rightIndex = Int(rightPhase.truncatingRemainder(dividingBy: Float(waveTableSize)))
            
            leftChannel[frame] = sineWaveTable[leftIndex] * 0.25
            rightChannel[frame] = sineWaveTable[rightIndex] * 0.25
            
            leftPhase += leftPhaseIncrement
            rightPhase += rightPhaseIncrement
            
            if leftPhase >= Float(waveTableSize) {
                leftPhase -= Float(waveTableSize)
            }
            if rightPhase >= Float(waveTableSize) {
                rightPhase -= Float(waveTableSize)
            }
        }
        
        return buffer
    }
    
    // MARK: - Melodic Sequencer
    
    private func startMelody(scale: [Float], interval: TimeInterval) {
        stopMelody()
        melodyIndex = 0
        rhythmIndex = 0
        
        // Create rhythmic pattern based on mode
        if currentMode == .binauralMeditation {
            // Rhythmic pattern for binaural: long, short, short, medium
            rhythmPattern = [interval * 1.0, interval * 0.4, interval * 0.4, interval * 0.7]
        } else {
            // Regular timing for other modes
            rhythmPattern = [interval]
        }
        
        scheduleNextNote(scale: scale, baseInterval: interval)
    }
    
    private func scheduleNextNote(scale: [Float], baseInterval: TimeInterval) {
        let currentInterval = rhythmPattern[rhythmIndex % rhythmPattern.count]
        
        melodyTimer = Timer.scheduledTimer(withTimeInterval: currentInterval, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            guard self.isPlaying && self.engine.isRunning else { return }
            
            // Play next note in scale
            let frequency = scale[self.melodyIndex % scale.count]
            let pan = Float.random(in: -0.3...0.3) // Gentle stereo variation
            
            // Generate soft melodic tone
            let melodyBuffer = self.generateMelodicTone(frequency: frequency, pan: pan)
            
            // Ensure bells node is playing
            if !self.bellsPlayerNode.isPlaying {
                self.bellsPlayerNode.play()
            }
            
            self.bellsPlayerNode.scheduleBuffer(melodyBuffer, at: nil, options: [], completionHandler: nil)
            
            // Advance to next note (with some randomness for organic feel)
            if Bool.random() || self.melodyIndex == scale.count - 1 {
                self.melodyIndex = (self.melodyIndex + 1) % scale.count
            }
            
            // Advance rhythm pattern
            self.rhythmIndex = (self.rhythmIndex + 1) % self.rhythmPattern.count
            
            // Schedule next note
            self.scheduleNextNote(scale: scale, baseInterval: baseInterval)
        }
    }
    
    private func stopMelody() {
        melodyTimer?.invalidate()
        melodyTimer = nil
    }
    
    private func generateMelodicTone(frequency: Float, pan: Float) -> AVAudioPCMBuffer {
        let duration = 2.0 // Reduced from 3.0 for better performance
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        guard let leftChannel = buffer.floatChannelData?[0],
              let rightChannel = buffer.floatChannelData?[1] else {
            return buffer
        }
        
        let phaseIncrement = Float(waveTableSize) * frequency / Float(sampleRate)
        var phase: Float = 0
        
        // Calculate stereo pan
        let leftGain = cos((pan + 1.0) * .pi / 4.0)
        let rightGain = sin((pan + 1.0) * .pi / 4.0)
        
        for frame in 0..<Int(frameCount) {
            let waveIndex = Int(phase.truncatingRemainder(dividingBy: Float(waveTableSize)))
            
            // Use pure sine for cleaner, less CPU-intensive sound
            var sample = sineWaveTable[waveIndex]
            
            // Gentle ADSR envelope
            let time = Float(frame) / Float(sampleRate)
            let durationFloat = Float(duration)
            var envelope: Float
            if time < 0.3 {
                // Attack
                envelope = time / 0.3
            } else if time < durationFloat - 0.8 {
                // Sustain
                envelope = 1.0
            } else {
                // Release
                envelope = (durationFloat - time) / 0.8
            }
            
            // Adjust volume based on mode - binaural needs more prominent melody
            let volumeMultiplier: Float = (currentMode == .binauralMeditation) ? 0.35 : 0.2
            sample *= envelope * volumeMultiplier
            
            leftChannel[frame] = sample * leftGain
            rightChannel[frame] = sample * rightGain
            
            phase += phaseIncrement
            if phase >= Float(waveTableSize) {
                phase -= Float(waveTableSize)
            }
        }
        
        return buffer
    }
    
    // MARK: - Touch-Responsive Audio
    
    func triggerBellTone(frequency: Float, pan: Float = 0.0) {
        guard isPlaying else { return }
        guard currentMode == .bellsAndDrone || currentMode == .dynamicGenerative else { return }
        guard engine.isRunning else { return }
        
        // Generate singing bowl-style bell tone with FM synthesis
        let bellBuffer = generateBellTone(frequency: frequency, pan: pan)
        
        // Ensure node is playing before scheduling
        if !bellsPlayerNode.isPlaying {
            bellsPlayerNode.play()
        }
        
        // Schedule one-shot playback
        bellsPlayerNode.scheduleBuffer(bellBuffer, at: nil, options: [], completionHandler: nil)
        
        // Track active tones
        activeBellTones.append((frequency: frequency, startTime: CACurrentMediaTime(), pan: pan))
        
        // Clean up old tones
        activeBellTones.removeAll { CACurrentMediaTime() - $0.startTime > 3.0 }
    }
    
    private func generateBellTone(frequency: Float, pan: Float) -> AVAudioPCMBuffer {
        let duration = 1.5 // Bell decay time - reduced from 2.5 for performance
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        guard let leftChannel = buffer.floatChannelData?[0],
              let rightChannel = buffer.floatChannelData?[1] else {
            return buffer
        }
        
        // FM synthesis for bell-like tone
        let carrierRatio: Float = 1.0
        let modulatorRatio: Float = 3.5 // Creates metallic, bell-like timbre
        let modulationIndex: Float = 2.0
        
        let carrierPhaseIncrement = Float(waveTableSize) * frequency * carrierRatio / Float(sampleRate)
        let modulatorPhaseIncrement = Float(waveTableSize) * frequency * modulatorRatio / Float(sampleRate)
        
        var carrierPhase: Float = 0
        var modulatorPhase: Float = 0
        
        // Calculate stereo pan
        let leftGain = cos((pan + 1.0) * .pi / 4.0)
        let rightGain = sin((pan + 1.0) * .pi / 4.0)
        
        for frame in 0..<Int(frameCount) {
            // Modulator
            let modIndex = Int(modulatorPhase.truncatingRemainder(dividingBy: Float(waveTableSize)))
            let modulator = sineWaveTable[modIndex] * modulationIndex
            
            // Carrier with FM
            let modulatedPhase = (carrierPhase + modulator * Float(waveTableSize)).truncatingRemainder(dividingBy: Float(waveTableSize))
            let carrierIndex = Int(modulatedPhase)
            var sample = sineWaveTable[carrierIndex]
            
            // Exponential decay envelope
            let time = Float(frame) / Float(sampleRate)
            let envelope = exp(-time * 1.5) // Decay rate
            sample *= envelope * 0.4
            
            leftChannel[frame] = sample * leftGain
            rightChannel[frame] = sample * rightGain
            
            carrierPhase += carrierPhaseIncrement
            modulatorPhase += modulatorPhaseIncrement
            
            if carrierPhase >= Float(waveTableSize) {
                carrierPhase -= Float(waveTableSize)
            }
            if modulatorPhase >= Float(waveTableSize) {
                modulatorPhase -= Float(waveTableSize)
            }
        }
        
        return buffer
    }
    
    func handleTouch(normalizedY: Float, normalizedX: Float, velocity: Float) {
        guard dynamicResponseEnabled && isPlaying else { return }
        
        // Map Y position to frequency (60-480 Hz range)
        let minFreq: Float = 60
        let maxFreq: Float = 480
        let frequency = minFreq + (1.0 - normalizedY) * (maxFreq - minFreq)
        
        // Map X position to stereo pan (-1 to 1)
        let pan = normalizedX * 2.0 - 1.0
        
        // Trigger bell tone
        triggerBellTone(frequency: frequency, pan: pan)
        
        // In dynamic generative mode, modulate drone subtly
        if currentMode == .dynamicGenerative {
            let currentTime = CACurrentMediaTime()
            if currentTime - lastDroneModulation > 0.5 {
                modulateDrone(intensity: velocity)
                lastDroneModulation = currentTime
            }
        }
    }
    
    private func modulateDrone(intensity: Float) {
        // Subtle volume modulation based on interaction intensity
        let targetVolume = droneVolume * (0.8 + intensity * 0.4)
        dronePlayerNode.volume = min(max(targetVolume, 0.3), 1.0)
    }
    
    // MARK: - Cleanup
    
    deinit {
        stop()
        engine.stop()
    }
}


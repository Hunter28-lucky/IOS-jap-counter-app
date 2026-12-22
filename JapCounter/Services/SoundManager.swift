import Foundation
import AVFoundation

@MainActor
public final class SoundManager {
    private var countPools: [CountSound: [AVAudioPlayer]] = [:]
    private var poolIndices: [CountSound: Int] = [:]
    private var completionPlayer: AVAudioPlayer?
    private var ambiencePlayer: AVAudioPlayer?
    private var sessionConfigured = false

    public init() {
        configureAudioSession()
        preloadSounds()
    }

    private func configureAudioSession() {
        guard !sessionConfigured else { return }
        do {
            // .ambient mixes cleanly with background music and respects Silent Mode
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true, options: [])
            sessionConfigured = true
        } catch {
            sessionConfigured = false
        }
    }

    private func preloadSounds() {
        for sound in CountSound.allCases {
            guard let name = sound.resourceName,
                  let url = findSoundURL(named: name) else { continue }
            var pool: [AVAudioPlayer] = []
            for _ in 0..<4 {
                if let player = try? AVAudioPlayer(contentsOf: url) {
                    player.prepareToPlay()
                    pool.append(player)
                }
            }
            if !pool.isEmpty {
                countPools[sound] = pool
                poolIndices[sound] = 0
            }
        }

        if let url = findSoundURL(named: "completion_singing_bowl"),
           let player = try? AVAudioPlayer(contentsOf: url) {
            player.prepareToPlay()
            completionPlayer = player
        }

        if let url = findSoundURL(named: "ambience_om_drone"),
           let player = try? AVAudioPlayer(contentsOf: url) {
            player.numberOfLoops = -1
            player.prepareToPlay()
            ambiencePlayer = player
        }
    }

    private func findSoundURL(named name: String) -> URL? {
        Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Sounds")
            ?? Bundle.main.url(forResource: name, withExtension: "wav")
    }

    public func playCount(sound: CountSound, volume: Double, enabled: Bool) {
        guard enabled, sound != .silent else { return }
        playSoundEffect(sound, volume: volume)
    }

    public func previewCount(sound: CountSound, volume: Double) {
        guard sound != .silent else { return }
        playSoundEffect(sound, volume: volume)
    }

    private func playSoundEffect(_ sound: CountSound, volume: Double) {
        guard let pool = countPools[sound], !pool.isEmpty else { return }
        let idx = poolIndices[sound] ?? 0
        let player = pool[idx % pool.count]
        poolIndices[sound] = (idx + 1) % pool.count

        player.volume = Float(min(1.0, max(0.0, volume)))
        player.currentTime = 0
        player.play()
    }

    public func playCompletion(volume: Double, enabled: Bool) {
        guard enabled, let player = completionPlayer else { return }
        player.volume = Float(min(1.0, max(0.0, volume)))
        player.currentTime = 0
        player.play()
    }

    public func previewCompletion(volume: Double) {
        guard let player = completionPlayer else { return }
        player.volume = Float(min(1.0, max(0.0, volume)))
        player.currentTime = 0
        player.play()
    }

    public func updateAmbience(enabled: Bool, volume: Double, isAppActive: Bool = true) {
        guard let player = ambiencePlayer else { return }
        let clamped = Float(min(1.0, max(0.0, volume)))
        player.volume = clamped
        if enabled && isAppActive && clamped > 0.001 {
            if !player.isPlaying {
                configureAudioSession()
                player.play()
            }
        } else {
            if player.isPlaying {
                player.pause()
            }
        }
    }

    public func stopAll() {
        ambiencePlayer?.pause()
        completionPlayer?.stop()
        for pool in countPools.values {
            for p in pool { p.stop() }
        }
    }
}

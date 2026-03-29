import AVFoundation
import Foundation

// MARK: - Sound Pack

enum SoundPack: String, CaseIterable, Identifiable {
    case none     = "None"
    case ticking  = "Classic Ticking"
    case rain     = "Rain"
    case lofi     = "Lo-fi Beats"

    var id: String { rawValue }
    var fileName: String? {
        switch self {
        case .none:    return nil
        case .ticking: return "ticking"
        case .rain:    return "rain"
        case .lofi:    return "lofi"
        }
    }
}

// MARK: - Audio Service

@MainActor
final class AudioService {
    static let shared = AudioService()
    private init() {
        configureAudioSession()
    }

    private var player: AVAudioPlayer?
    private var fadingOut = false

    var currentPack: SoundPack = .none

    // MARK: - Audio Session

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers, .duckOthers]
            )
        } catch {
            // Audio session configuration is best-effort
        }
    }

    // MARK: - Playback

    func startAmbientSound(pack: SoundPack) {
        guard pack != .none, let fileName = pack.fileName else {
            stopAmbientSound()
            return
        }

        currentPack = pack

        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            // File not bundled yet — silently skip
            return
        }

        do {
            try AVAudioSession.sharedInstance().setActive(true)
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            newPlayer.numberOfLoops = -1
            newPlayer.volume = 0
            newPlayer.play()

            player = newPlayer
            fadeIn()
        } catch {
            // Playback failure is non-fatal
        }
    }

    func stopAmbientSound() {
        fadeOut { [weak self] in
            self?.player?.stop()
            self?.player = nil
        }
    }

    func pauseAmbientSound() {
        fadeOut { [weak self] in
            self?.player?.pause()
        }
    }

    func resumeAmbientSound() {
        player?.play()
        fadeIn()
    }

    // MARK: - Fading

    private func fadeIn(duration: Double = 1.5) {
        guard let player else { return }
        let targetVolume: Float = 0.6
        let steps = 30
        let stepTime = duration / Double(steps)
        let volumeStep = targetVolume / Float(steps)

        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepTime * Double(i)) { [weak player] in
                player?.volume = min(volumeStep * Float(i), targetVolume)
            }
        }
    }

    private func fadeOut(duration: Double = 1.0, completion: @escaping () -> Void) {
        guard let player, !fadingOut else {
            completion()
            return
        }

        fadingOut = true
        let startVolume = player.volume
        let steps = 20
        let stepTime = duration / Double(steps)
        let volumeStep = startVolume / Float(steps)

        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepTime * Double(i)) { [weak self, weak player] in
                player?.volume = max(startVolume - volumeStep * Float(i), 0)
                if i == steps {
                    self?.fadingOut = false
                    completion()
                }
            }
        }
    }
}

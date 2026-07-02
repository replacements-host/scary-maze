import AVFoundation

final class AudioManager {
    private var player: AVAudioPlayer?

    func prepare() {
        guard let url = Bundle.main.url(forResource: "scare_sound", withExtension: "caf") else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
        } catch {
            // Scare plays silently if audio setup fails — acceptable fallback.
        }
    }

    func playScare() {
        player?.currentTime = 0
        player?.play()
    }
}

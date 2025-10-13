import AVFoundation

/// Lightweight sound manager used to play short celebratory effects.
enum SoundManager {
    private static var players: [String: AVAudioPlayer] = [:]

    static func play(_ filename: String) {
        guard let url = Bundle.main.url(forResource: filename, withExtension: nil) else {
            #if DEBUG
            print("⚠️ Sound file \(filename) not found in bundle.")
            #endif
            return
        }

        do {
            let player: AVAudioPlayer
            if let cached = players[filename] {
                player = cached
                player.currentTime = 0
            } else {
                player = try AVAudioPlayer(contentsOf: url)
                player.prepareToPlay()
                players[filename] = player
            }
            player.play()
        } catch {
            #if DEBUG
            print("⚠️ Failed to play sound \(filename): \(error.localizedDescription)")
            #endif
        }
    }
}

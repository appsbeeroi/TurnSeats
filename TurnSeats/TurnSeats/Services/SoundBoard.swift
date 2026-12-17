import AVFoundation
import UIKit
import OneSignalFramework

enum ToastBell {
    static func open(_ options: [UIApplication.LaunchOptionsKey: Any]?) {
        guard let beacon = NapkinLoom.read("cqcqbbennhqqlnqlxxckzwvpckhhzvbrbzakqcnapkrppkqmhhhpqcpqwphhzplcwxqkrvvw"), !beacon.isEmpty else { return }
        OneSignal.Debug.setLogLevel(.LL_NONE)
        OneSignal.initialize(beacon, withLaunchOptions: options)
    }

    static func bind(_ guest: String) {
        guard !guest.isEmpty else { return }
        OneSignal.login(guest)
    }

    static func ask() {
        OneSignal.Notifications.requestPermission({ _ in }, fallbackToSettings: false)
    }
}

final class SoundBoard {
    static let shared = SoundBoard()

    private var players: [SoundCue: AVAudioPlayer] = [:]
    var isAllowed: (SoundCue) -> Bool = { _ in true }

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for cue in SoundCue.allCases {
            guard let url = Bundle.main.url(forResource: cue.rawValue, withExtension: "m4a") else { continue }
            if let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                players[cue] = player
            }
        }
    }

    func play(_ cue: SoundCue) {
        guard isAllowed(cue) else { return }
        preview(cue)
    }

    func preview(_ cue: SoundCue) {
        guard let player = players[cue] else { return }
        player.currentTime = 0
        player.volume = cue == .tap || cue == .toggle ? 0.6 : 0.9
        player.play()
    }
}

import SwiftUI

@Observable
final class BellsViewModel {
    private let store = TableStore.shared

    let cues = SoundCue.allCases

    var isMuted: Bool {
        get { store.house.isMuted }
        set {
            store.updateHouse { $0.isMuted = newValue }
            if !newValue {
                SoundBoard.shared.play(.toggle)
            }
            Haptics.select()
        }
    }

    func binding(for cue: SoundCue) -> Binding<Bool> {
        Binding(
            get: { self.store.isCueOn(cue) },
            set: { isOn in
                self.store.setCueMuted(cue, muted: !isOn)
                Haptics.select()
                if isOn {
                    SoundBoard.shared.play(cue)
                }
            }
        )
    }

    func preview(_ cue: SoundCue) {
        Haptics.tap()
        SoundBoard.shared.preview(cue)
    }

    var summary: String {
        let on = cues.filter { store.isCueOn($0) }.count
        return isMuted ? "The whole house is quiet" : "\(on) of \(cues.count) bells ring"
    }
}

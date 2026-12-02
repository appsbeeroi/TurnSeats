import SwiftUI

@Observable
final class SlipEditorViewModel {
    private let store = TableStore.shared
    private let original: PaperSlip?

    var text: String
    var tint: SealTint
    var alert: AlertContent?

    init(slip: PaperSlip?) {
        original = slip
        text = slip?.text ?? ""
        tint = slip?.tint ?? .gold
    }

    var title: String {
        original == nil ? "New paper slip" : "Paper slip"
    }

    var canDelete: Bool {
        original != nil
    }

    func pick(_ tint: SealTint) {
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            self.tint = tint
        }
    }

    func save(onDone: () -> Void) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else {
            Haptics.warning()
            alert = AlertContent(
                title: "The slip is blank",
                message: "Write a line worth keeping: who goes on the Head next time, or which cousins to keep apart.",
                mood: .warning,
                actions: [.primary("Write a line")]
            )
            return
        }
        var slip = original ?? PaperSlip(text: clean, tint: tint, date: Date())
        slip.text = clean
        slip.tint = tint
        store.saveSlip(slip)
        SoundBoard.shared.play(.save)
        Haptics.success()
        onDone()
    }

    func askDelete(onDone: @escaping () -> Void) {
        guard let original else { return }
        alert = AlertContent(
            title: "Throw the slip away?",
            message: "This line leaves the Ledger for good.",
            mood: .warning,
            actions: [
                .destructive("Throw it away") { [weak self] in
                    self?.store.deleteSlip(original.id)
                    SoundBoard.shared.play(.delete)
                    onDone()
                },
                .quiet("Keep it"),
            ]
        )
    }
}

import SwiftUI

@Observable
final class CardEditorViewModel {
    private let store = TableStore.shared
    private let original: Guest?

    var name: String
    var manner: String
    var monogram: String
    var seal: SealTint
    var speaksFirst: Bool
    var alert: AlertContent?

    init(guest: Guest?) {
        original = guest
        name = guest?.name ?? ""
        manner = guest?.manner ?? ""
        monogram = guest?.monogram ?? ""
        seal = guest?.seal ?? .candy
        speaksFirst = guest?.speaksFirst ?? false
    }

    var isNew: Bool {
        original == nil
    }

    var isHouse: Bool {
        original?.isHouse ?? true
    }

    var eyebrow: String {
        if original?.isHost == true { return "Host card" }
        return isHouse ? "House guest" : "Table guest"
    }

    var title: String {
        isNew ? "New place card" : "Place card"
    }

    var previewLetter: String {
        let trimmed = monogram.trimmingCharacters(in: .whitespaces)
        if let first = trimmed.first { return String(first).uppercased() }
        return name.first.map { String($0).uppercased() } ?? "?"
    }

    var previewName: String {
        name.trimmingCharacters(in: .whitespaces).isEmpty ? "Guest name" : name
    }

    var previewManner: String {
        manner.trimmingCharacters(in: .whitespaces).isEmpty ? "A habit everyone at the table knows" : manner
    }

    var canRestore: Bool {
        guard let original, !original.isHouse, let source = store.originalGuest(original.id) else { return false }
        return source.name != name || source.manner != manner || source.monogram != monogram || source.seal != seal
    }

    var canDelete: Bool {
        guard let original else { return false }
        return original.isHouse && !original.isHost
    }

    func limitMonogram() {
        if monogram.count > 1 {
            monogram = String(monogram.prefix(1))
        }
    }

    func pick(_ tint: SealTint) {
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            seal = tint
        }
    }

    func restore() {
        guard let original, let source = store.originalGuest(original.id) else { return }
        SoundBoard.shared.play(.page)
        withAnimation {
            name = source.name
            manner = source.manner
            monogram = source.monogram
            seal = source.seal
        }
    }

    func save(onDone: () -> Void) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else {
            Haptics.warning()
            alert = AlertContent(
                title: "The card has no name",
                message: "Write the guest's name so it can be read across the table and inside every rule.",
                mood: .warning,
                actions: [.primary("Write a name")]
            )
            return
        }
        var guest = original ?? Guest(name: cleanName, manner: "", monogram: "", seal: seal)
        guest.name = cleanName
        guest.manner = manner.trimmingCharacters(in: .whitespacesAndNewlines)
        guest.monogram = previewLetter
        guest.seal = seal
        guest.speaksFirst = isHouse ? speaksFirst : false
        store.saveGuest(guest)
        if guest.isHost {
            store.updateHouse { $0.hostName = cleanName }
        }
        SoundBoard.shared.play(.save)
        Haptics.success()
        onDone()
    }

    func askDelete(onDone: @escaping () -> Void) {
        guard let original else { return }
        let used = store.sittingsUsing(original.id)
        if !used.isEmpty {
            let titles = used.map(\.title).joined(separator: ", ")
            alert = AlertContent(
                title: "\(original.name) is still invited",
                message: "This card sits in \(titles). Take the guest out of those House Book sittings first.",
                mood: .warning,
                actions: [.primary("Understood")]
            )
            return
        }
        alert = AlertContent(
            title: "Remove \(original.name)?",
            message: "The card and every pair remark about this guest are taken off the table.",
            mood: .warning,
            actions: [
                .destructive("Remove the card") { [weak self] in
                    self?.store.deleteGuest(original.id)
                    SoundBoard.shared.play(.delete)
                    Haptics.thud()
                    onDone()
                },
                .quiet("Keep the card"),
            ]
        )
    }
}

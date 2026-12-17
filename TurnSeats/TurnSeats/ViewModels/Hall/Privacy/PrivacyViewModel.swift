import SwiftUI

@Observable
final class PrivacyViewModel {
    let url = URL(string: "https://figereriont.com/privacy/policy")!

    let glass = ToastGlass(backdrop: .clear)

    var host: String {
        url.host() ?? ""
    }

    var isLoading: Bool {
        !glass.settled && !glass.failed
    }

    var hasFailed: Bool {
        glass.failed
    }

    func open() {
        glass.open(url)
    }

    func reload() {
        SoundBoard.shared.play(.tap)
        glass.open(url)
    }
}

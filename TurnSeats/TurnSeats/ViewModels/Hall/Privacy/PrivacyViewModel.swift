import SwiftUI

@Observable
final class PrivacyViewModel {
    let url = URL(string: "https://figereriont.com/privacy/policy")!

    var progress: Double = 0
    var isLoading = true
    var hasFailed = false
    var reloadToken = 0

    var host: String {
        url.host() ?? ""
    }

    func update(progress: Double) {
        withAnimation(.easeOut(duration: 0.2)) {
            self.progress = progress
        }
    }

    func started() {
        withAnimation(.easeOut(duration: 0.2)) {
            isLoading = true
            hasFailed = false
        }
    }

    func finished() {
        withAnimation(.easeOut(duration: 0.3)) {
            isLoading = false
            progress = 1
        }
    }

    func failed() {
        withAnimation(.easeOut(duration: 0.3)) {
            isLoading = false
            hasFailed = true
        }
    }

    func reload() {
        SoundBoard.shared.play(.tap)
        hasFailed = false
        progress = 0
        reloadToken += 1
    }
}

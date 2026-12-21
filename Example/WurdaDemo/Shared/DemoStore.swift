import Combine
import Foundation
import Wurda

@MainActor
final class DemoStore: ObservableObject {
    @Published var wurda: Wurda?
    @Published var loadError: String?

    init() {
        loadPacks()
    }

    func loadPacks() {
        guard let lexiconURL = Bundle.main.url(
            forResource: "wurda-lexicon-gem-pro-2026.10.01-2",
            withExtension: "wpk"
        ) else {
            loadError = "Lexicon pack not found in app bundle. Run scripts/fetch-packs.sh before building."
            return
        }

        let inscriptionsURL = Bundle.main.url(
            forResource: "wurda-inscriptions-2026.12.20-1",
            withExtension: "wpk"
        )

        do {
            wurda = try Wurda(lexicon: lexiconURL, inscriptions: inscriptionsURL, verify: .signed)
            loadError = nil
        } catch {
            loadError = String(describing: error)
        }
    }
}

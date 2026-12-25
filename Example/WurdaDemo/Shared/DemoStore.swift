import Combine
import Foundation
import Wurda

@MainActor
final class DemoStore: ObservableObject {
    @Published var wurda: Wurda?
    @Published var catalog: Catalog?
    @Published var loadError: String?
    @Published var hasOldNorsePreview: Bool = false

    init() {
        loadPacks()
    }

    func loadPacks() {
        guard let pgmcURL = Bundle.main.url(
            forResource: "wurda-lexicon-gem-pro-2026.10.01-3",
            withExtension: "wpk"
        ) else {
            loadError = "Lexicon pack not found in app bundle. Run scripts/fetch-packs.sh before building."
            catalog = nil
            hasOldNorsePreview = false
            return
        }

        let inscriptionsURL = Bundle.main.url(
            forResource: "wurda-inscriptions-2026.12.20-1",
            withExtension: "wpk"
        )

        #if DEBUG
        let previewURLs = Self.debugPreviewPackURLs()
        if !previewURLs.isEmpty {
            // Confirm the Proto-Germanic pack carries its signature before opening with .developmentOnly.
            let pgmcSigURL = URL(fileURLWithPath: pgmcURL.path + ".minisig")
            guard FileManager.default.fileExists(atPath: pgmcSigURL.path) else {
                loadError = "Missing signature file for the Proto-Germanic lexicon pack."
                catalog = nil
                hasOldNorsePreview = false
                return
            }
            do {
                let instance = try Wurda(
                    lexicons: [pgmcURL] + previewURLs,
                    inscriptions: inscriptionsURL,
                    verify: .developmentOnly
                )
                wurda = instance
                catalog = try instance.catalog()
                hasOldNorsePreview = (catalog?.loadedLanguages.contains(where: { $0.code == "non" }) == true)
                loadError = nil
            } catch {
                loadError = String(describing: error)
                catalog = nil
                hasOldNorsePreview = false
            }
            return
        }
        #endif

        do {
            let instance = try Wurda(lexicon: pgmcURL, inscriptions: inscriptionsURL, verify: .signed)
            wurda = instance
            catalog = try instance.catalog()
            hasOldNorsePreview = false
            loadError = nil
        } catch {
            loadError = String(describing: error)
            catalog = nil
            hasOldNorsePreview = false
        }
    }

    #if DEBUG
    /// Unsigned Old Norse, Gothic and Old English preview packs, from the environment or the Debug bundle.
    private static func debugPreviewPackURLs() -> [URL] {
        let packs = [
            ("WURDA_OLD_NORSE_PACK", "wurda-lexicon-non-2026.12.24-1"),
            ("WURDA_GOTHIC_PACK", "wurda-lexicon-got-2026.12.25-1"),
            ("WURDA_OLD_ENGLISH_PACK", "wurda-lexicon-ang-2026.12.25-1"),
        ]
        return packs.compactMap { variable, name in
            if let path = ProcessInfo.processInfo.environment[variable],
               !path.isEmpty,
               FileManager.default.fileExists(atPath: path) {
                return URL(fileURLWithPath: path)
            }
            return Bundle.main.url(forResource: name, withExtension: "wpk")
        }
    }
    #endif
}

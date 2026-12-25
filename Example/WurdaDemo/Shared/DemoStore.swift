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
        let previewURLs = [
            Self.debugPreviewPackURL(variable: "WURDA_OLD_NORSE_PACK", resource: "wurda-lexicon-non-2026.12.24-1"),
            Self.debugPreviewPackURL(variable: "WURDA_OLD_FRISIAN_PACK", resource: "wurda-lexicon-ofs-2026.12.25-1"),
        ].compactMap { $0 }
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
    /// An unsigned preview pack: the file named in the environment, or the copy in the Debug bundle.
    private static func debugPreviewPackURL(variable: String, resource: String) -> URL? {
        if let envPath = ProcessInfo.processInfo.environment[variable],
           !envPath.isEmpty,
           FileManager.default.fileExists(atPath: envPath) {
            return URL(fileURLWithPath: envPath)
        }
        return Bundle.main.url(forResource: resource, withExtension: "wpk")
    }
    #endif
}

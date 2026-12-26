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
        let optionalLexiconURLs = Self.debugOptionalLexiconURLs()
        if !optionalLexiconURLs.isEmpty {
            // Confirm the Proto-Germanic pack carries its signature before opening with .developmentOnly.
            let pgmcSigURL = URL(fileURLWithPath: pgmcURL.path + ".minisig")
            guard FileManager.default.fileExists(atPath: pgmcSigURL.path) else {
                loadError = "Missing signature file for the Proto-Germanic lexicon pack."
                catalog = nil
                hasOldNorsePreview = false
                return
            }
            do {
                var insURLs: [URL] = []
                if let inscriptionsURL { insURLs.append(inscriptionsURL) }
                if let vikingURL = Self.debugVikingAgePackURL() { insURLs.append(vikingURL) }
                if let medievalURL = Self.debugMedievalPackURL() { insURLs.append(medievalURL) }
                let instance = try Wurda(
                    lexicons: [pgmcURL] + optionalLexiconURLs,
                    inscriptions: insURLs + Self.debugInscriptionsPackURLs(),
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
    /// Every dictionary found beside Proto-Germanic. Old Gutnish is only opened together with Old Norse.
    private static func debugOptionalLexiconURLs() -> [URL] {
        var urls: [URL] = []
        if let oldNorseURL = debugOldNorsePackURL() {
            urls.append(oldNorseURL)
            urls += debugOldGutnishPackURLs()
        }
        return urls + debugGothicPackURLs() + debugOldEnglishPackURLs() + debugOldFrisianPackURLs()
    }

    /// The optional Gothic dictionary, from the environment or the Debug bundle.
    private static func debugGothicPackURLs() -> [URL] {
        if let path = ProcessInfo.processInfo.environment["WURDA_GOTHIC_PACK"],
           !path.isEmpty,
           FileManager.default.fileExists(atPath: path) {
            return [URL(fileURLWithPath: path)]
        }
        return [Bundle.main.url(forResource: "wurda-lexicon-got-2026.12.26-1", withExtension: "wpk")].compactMap { $0 }
    }

    /// The optional Old English dictionary, from the environment or the Debug bundle.
    private static func debugOldEnglishPackURLs() -> [URL] {
        if let path = ProcessInfo.processInfo.environment["WURDA_OLD_ENGLISH_PACK"],
           !path.isEmpty,
           FileManager.default.fileExists(atPath: path) {
            return [URL(fileURLWithPath: path)]
        }
        return [Bundle.main.url(forResource: "wurda-lexicon-ang-2026.12.26-1", withExtension: "wpk")].compactMap { $0 }
    }

    /// The optional Old Frisian dictionary, from the environment or the Debug bundle.
    private static func debugOldFrisianPackURLs() -> [URL] {
        if let path = ProcessInfo.processInfo.environment["WURDA_OLD_FRISIAN_PACK"],
           !path.isEmpty,
           FileManager.default.fileExists(atPath: path) {
            return [URL(fileURLWithPath: path)]
        }
        return [Bundle.main.url(forResource: "wurda-lexicon-ofs-2026.12.26-1", withExtension: "wpk")].compactMap { $0 }
    }

    /// The optional words from Gotland, shown beside Old Norse.
    private static func debugOldGutnishPackURLs() -> [URL] {
        guard let path = ProcessInfo.processInfo.environment["WURDA_OLD_GUTNISH_PACK"],
              FileManager.default.fileExists(atPath: path) else {
            return []
        }
        return [URL(fileURLWithPath: path)]
    }

    /// More inscriptions packs, such as the Viking Age and medieval Gotland ones,
    /// as paths separated by colons.
    private static func debugInscriptionsPackURLs() -> [URL] {
        let paths = ProcessInfo.processInfo.environment["WURDA_INSCRIPTIONS_PACKS"] ?? ""
        return paths.split(separator: ":")
            .map { URL(fileURLWithPath: String($0)) }
            .filter { FileManager.default.fileExists(atPath: $0.path) }
    }

    private static func debugOldNorsePackURL() -> URL? {
        if let envPath = ProcessInfo.processInfo.environment["WURDA_OLD_NORSE_PACK"],
           !envPath.isEmpty,
           FileManager.default.fileExists(atPath: envPath) {
            return URL(fileURLWithPath: envPath)
        }
        return Bundle.main.url(
            forResource: "wurda-lexicon-non-2026.12.25-4",
            withExtension: "wpk"
        )
    }

    private static func debugVikingAgePackURL() -> URL? {
        if let envPath = ProcessInfo.processInfo.environment["WURDA_VIKING_AGE_PACK"],
           !envPath.isEmpty,
           FileManager.default.fileExists(atPath: envPath) {
            return URL(fileURLWithPath: envPath)
        }
        return Bundle.main.url(
            forResource: "wurda-inscriptions-viking-age-2026.12.25-4",
            withExtension: "wpk"
        )
    }

    private static func debugMedievalPackURL() -> URL? {
        if let envPath = ProcessInfo.processInfo.environment["WURDA_MEDIEVAL_PACK"],
           !envPath.isEmpty,
           FileManager.default.fileExists(atPath: envPath) {
            return URL(fileURLWithPath: envPath)
        }
        return Bundle.main.url(
            forResource: "wurda-inscriptions-medieval-2026.12.25-4",
            withExtension: "wpk"
        )
    }
    #endif
}

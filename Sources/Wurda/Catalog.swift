import Foundation

/// A writing variant (runes or the Gothic alphabet) derived from the engine's pairings, scripts, and orthography profiles.
public struct RuneVariantInfo: Sendable, Equatable, Identifiable {
    public let pairingId: String
    public let scriptId: String
    public let scriptName: String
    public let orthographyId: String
    public let keyFamily: String?
    public let fontNote: String?
    public let basis: BasisRef

    public var id: String { pairingId }

    /// True when the engine reports that this script needs a dedicated font for display.
    public var requiresSpecialFont: Bool { fontNote != nil }

    public init(
        pairingId: String,
        scriptId: String,
        scriptName: String,
        orthographyId: String,
        keyFamily: String?,
        fontNote: String?,
        basis: BasisRef
    ) {
        self.pairingId = pairingId
        self.scriptId = scriptId
        self.scriptName = scriptName
        self.orthographyId = orthographyId
        self.keyFamily = keyFamily
        self.fontNote = fontNote
        self.basis = basis
    }
}

/// A language known to the loaded engine rules and/or loaded lexicon packs.
public struct LanguageInfo: Sendable, Equatable, Identifiable {
    public let code: String
    public let name: String
    public let hasLoadedPack: Bool
    public let variants: [RuneVariantInfo]

    public var id: String { code }

    /// Pairings that the engine uses by default for languages with several.
    private static let defaultPairings = [
        "non": "non.younger-futhark.long-branch",
        "got": "got.gothic",
    ]

    /// The variant that the engine writes this language in by default, if any.
    public var defaultVariant: RuneVariantInfo? {
        let pairing = Self.defaultPairings[code]
        return variants.first { $0.pairingId == pairing } ?? variants.first
    }

    public init(
        code: String,
        name: String,
        hasLoadedPack: Bool,
        variants: [RuneVariantInfo]
    ) {
        self.code = code
        self.name = name
        self.hasLoadedPack = hasLoadedPack
        self.variants = variants
    }
}

/// Typed summary of languages, scripts, and rune variants returned by the engine.
public struct Catalog: Sendable, Equatable {
    public let languages: [LanguageInfo]
    public let scripts: [ScriptSummary]
    public let variants: [RuneVariantInfo]

    /// Languages that currently have a lexicon pack loaded in this `Wurda` instance.
    public var loadedLanguages: [LanguageInfo] {
        languages.filter(\.hasLoadedPack)
    }

    public init(
        languages: [LanguageInfo],
        scripts: [ScriptSummary],
        variants: [RuneVariantInfo]
    ) {
        self.languages = languages
        self.scripts = scripts
        self.variants = variants
    }

    public func language(_ code: String) -> LanguageInfo? {
        languages.first(where: { $0.code == code })
    }

    public func variant(pairingId: String) -> RuneVariantInfo? {
        variants.first(where: { $0.pairingId == pairingId })
    }
}

extension Wurda {
    /// Returns a typed catalog of languages, scripts, and rune variants read directly
    /// from the engine's `profiles()`, `scripts()`, `info()`, and `languageNames()` calls.
    public func catalog() throws -> Catalog {
        let profilesResult = try profiles()
        let scriptList = try scripts()
        let infoResult = try info()
        let names = try languageNames()

        let phonologyTargets = Dictionary(
            uniqueKeysWithValues: profilesResult.phonology.map { ($0.id, $0.target) }
        )
        let orthographyById = Dictionary(
            uniqueKeysWithValues: profilesResult.orthography.map { ($0.id, $0) }
        )
        let scriptById = Dictionary(
            uniqueKeysWithValues: scriptList.map { ($0.id, $0) }
        )
        let loadedLanguageCodes = Set(infoResult.packs.flatMap(\.languages))

        var allVariants: [RuneVariantInfo] = []
        var languageOrder: [String] = []
        var variantsByLanguage: [String: [RuneVariantInfo]] = [:]

        for pairing in profilesResult.pairings {
            let ortho = orthographyById[pairing.orthography.id]
            let scriptId = ortho?.target ?? pairing.orthography.id
            let script = scriptById[scriptId]
            let variant = RuneVariantInfo(
                pairingId: pairing.id,
                scriptId: scriptId,
                scriptName: script?.name ?? scriptId,
                orthographyId: pairing.orthography.id,
                keyFamily: ortho?.keyFamily,
                fontNote: script?.fontNote,
                basis: pairing.basis
            )
            allVariants.append(variant)

            if let languageCode = phonologyTargets[pairing.phonology.id] {
                if variantsByLanguage[languageCode] == nil {
                    languageOrder.append(languageCode)
                    variantsByLanguage[languageCode] = []
                }
                variantsByLanguage[languageCode]?.append(variant)
            }
        }

        // Preserve engine order for languages with pairings, then append any pack language without pairings.
        for pack in infoResult.packs {
            for code in pack.languages where variantsByLanguage[code] == nil {
                languageOrder.append(code)
                variantsByLanguage[code] = []
            }
        }

        // The engine lists pairings by id. A language's own writing comes before spellings that are
        // only a convention, such as the Gothic alphabet before Gothic in runes, and the medieval
        // runes come after the older Younger Futhark.
        func rank(_ variant: RuneVariantInfo) -> Int {
            if variant.basis.kind == "convention" { return 2 }
            return variant.scriptId == "medieval-runes" ? 1 : 0
        }
        let languages = languageOrder.map { code in
            let variants = variantsByLanguage[code] ?? []
            let ordered = (0...2).flatMap { place in variants.filter { rank($0) == place } }
            return LanguageInfo(
                code: code,
                name: names[code] ?? code,
                hasLoadedPack: loadedLanguageCodes.contains(code),
                variants: ordered
            )
        }

        return Catalog(
            languages: languages,
            scripts: scriptList,
            variants: allVariants
        )
    }

    /// Returns the languages reported by the engine, preserving engine order.
    public func supportedLanguages() throws -> [LanguageInfo] {
        try catalog().languages
    }
}

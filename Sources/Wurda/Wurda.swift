import Foundation

/// Verification policy when opening packs from local file URLs.
public enum Verification: Sendable {
    /// Require and verify a sibling `.minisig` file against the built-in release key
    /// before opening the pack with hash checks enabled.
    case signed
    /// Allow opening an unsigned pack with a printed warning to stderr.
    /// Intended for local development only.
    case developmentOnly
}

/// Thread-safe, immutable Swift facade over the Wurda Rust core.
///
/// Every operation delegates straight to Rust. No linguistic rules, limits, labels,
/// or error codes are invented in Swift.
public final class Wurda: Sendable {
    private let core: WurdaCore
    private static let decoder = JSONDecoder()
    private static let encoder = JSONEncoder()

    /// Opens a `Wurda` instance from one lexicon pack and an optional inscriptions pack.
    ///
    /// When `verify` is `.signed` (the default), each pack must have a sibling
    /// `<filename>.minisig` file that verifies against the built-in release public key
    /// before `Core::open` runs with hash checks enabled. A missing or invalid signature
    /// throws a `WurdaError` with code `.signature`.
    ///
    /// When `verify` is `.developmentOnly`, unsigned packs may open with a warning
    /// printed to stderr. Any pack that has a sibling `.minisig` is still verified.
    public convenience init(
        lexicon: URL,
        inscriptions: URL? = nil,
        verify: Verification = .signed
    ) throws {
        try self.init(lexicons: [lexicon], inscriptions: inscriptions, verify: verify)
    }

    /// Opens a `Wurda` instance from one or more lexicon packs (one per language)
    /// and an optional inscriptions pack.
    ///
    /// Each pack is verified by its own sibling `<filename>.minisig` file when `verify`
    /// is `.signed` (the default). When `verify` is `.developmentOnly`, any pack with a
    /// sibling `.minisig` is still verified, and unsigned packs print a warning to stderr.
    /// Passing two lexicon packs that cover the same language throws a `WurdaError` with
    /// `code == .duplicateLanguage`.
    ///
    /// `Wurda` is immutable once opened. To add a second language pack downloaded at
    /// runtime, verify the new pack and create a new `Wurda` instance with all pack URLs.
    public convenience init(
        lexicons: [URL],
        inscriptions: URL? = nil,
        verify: Verification = .signed
    ) throws {
        let lexiconData = try lexicons.map { try Self.loadAndVerifyPack(at: $0, verify: verify) }
        let inscriptionsData: Data?
        if let inscriptionsURL = inscriptions {
            inscriptionsData = try Self.loadAndVerifyPack(at: inscriptionsURL, verify: verify)
        } else {
            inscriptionsData = nil
        }
        try self.init(packs: lexiconData, inscriptions: inscriptionsData)
    }

    /// Opens a `Wurda` instance from a lexicon pack URL and multiple inscriptions pack URLs.
    public convenience init(
        lexicon: URL,
        inscriptions: [URL],
        verify: Verification = .signed
    ) throws {
        try self.init(lexicons: [lexicon], inscriptions: inscriptions, verify: verify)
    }

    /// Opens a `Wurda` instance from one or more lexicon packs (one per language) and
    /// multiple inscriptions pack URLs.
    ///
    /// Signatures are checked for every pack as in the initializers above.
    public convenience init(
        lexicons: [URL],
        inscriptions: [URL],
        verify: Verification = .signed
    ) throws {
        let lexiconData = try lexicons.map { try Self.loadAndVerifyPack(at: $0, verify: verify) }
        let inscriptionsData = try inscriptions.map { try Self.loadAndVerifyPack(at: $0, verify: verify) }
        try self.init(packs: lexiconData, inscriptions: inscriptionsData)
    }

    /// Opens a `Wurda` instance from raw pack bytes.
    ///
    /// This initializer verifies internal pack hashes only. When loading packs from
    /// files or the network, callers must verify detached `.minisig` signatures first
    /// using `Wurda.verifyPack(_:signature:)` or
    /// `Wurda.verifyRelease(manifest:manifestSig:pack:packSig:)`.
    public init(packs: [Data], inscriptions: Data? = nil) throws {
        do {
            self.core = try WurdaCore.open(packs: packs, inscriptionsPack: inscriptions)
        } catch let error as WurdaFfiError {
            switch error {
            case .Envelope(let envelopeJSON):
                if let envelope = try? Self.decoder.decode(RawEnvelope<JSONValue>.self, from: Data(envelopeJSON.utf8)),
                   let wurdaError = envelope.error {
                    throw wurdaError
                }
                throw WurdaError(
                    code: .pack,
                    message: envelopeJSON,
                    details: Self.emptyDetails()
                )
            }
        }
    }

    /// Opens a `Wurda` instance from zero or more lexicon packs, zero or more inscriptions
    /// packs, and an optional rune-lore pack.
    public convenience init(
        lexicons: [URL],
        inscriptions: [URL] = [],
        runeLore: URL?,
        verify: Verification = .signed
    ) throws {
        let lexiconData = try lexicons.map { try Self.loadAndVerifyPack(at: $0, verify: verify) }
        let inscriptionsData = try inscriptions.map { try Self.loadAndVerifyPack(at: $0, verify: verify) }
        let runeLoreData = try runeLore.map { try Self.loadAndVerifyPack(at: $0, verify: verify) }
        try self.init(packs: lexiconData, inscriptions: inscriptionsData, runeLore: runeLoreData)
    }

    /// Opens a `Wurda` instance from raw lexicon pack bytes and multiple inscriptions pack buffers.
    public init(packs: [Data], inscriptions: [Data]) throws {
        do {
            self.core = try WurdaCore.openMulti(packs: packs, inscriptionsPacks: inscriptions)
        } catch let error as WurdaFfiError {
            switch error {
            case .Envelope(let envelopeJSON):
                if let envelope = try? Self.decoder.decode(RawEnvelope<JSONValue>.self, from: Data(envelopeJSON.utf8)),
                   let wurdaError = envelope.error {
                    throw wurdaError
                }
                throw WurdaError(
                    code: .pack,
                    message: envelopeJSON,
                    details: Self.emptyDetails()
                )
            }
        }
    }

    /// Opens a `Wurda` instance from raw lexicon pack bytes, inscriptions pack buffers,
    /// and an optional rune-lore pack buffer.
    public init(packs: [Data], inscriptions: [Data] = [], runeLore: Data?) throws {
        do {
            self.core = try WurdaCore.openAll(
                packs: packs,
                inscriptionsPacks: inscriptions,
                runeLorePack: runeLore
            )
        } catch let error as WurdaFfiError {
            switch error {
            case .Envelope(let envelopeJSON):
                if let envelope = try? Self.decoder.decode(RawEnvelope<JSONValue>.self, from: Data(envelopeJSON.utf8)),
                   let wurdaError = envelope.error {
                    throw wurdaError
                }
                throw WurdaError(
                    code: .pack,
                    message: envelopeJSON,
                    details: Self.emptyDetails()
                )
            }
        }
    }

    /// Invokes any Rust operation with a JSON request string and returns the raw
    /// canonical CLI `--json` envelope string.
    public func json(_ op: String, _ request: String = "{}") -> String {
        core.call(op: op, requestJson: request)
    }

    /// Returns engine versions, loaded packs, licences, attribution, and warnings.
    public func info() throws -> InfoResult {
        try callNoArg("info")
    }

    /// Lists all scripts in the loaded Alphabet rule pack.
    public func scripts() throws -> [ScriptSummary] {
        try callNoArg("scripts")
    }

    /// Lists all language-to-script pairings in the loaded Alphabet rule pack.
    public func pairings() throws -> [PairingSummary] {
        try callNoArg("pairings")
    }

    /// Lists pairings alongside phonology, orthography, and transliteration profiles.
    public func profiles() throws -> ProfilesResult {
        try callNoArg("profiles")
    }

    /// Searches headwords, inflected forms, and English glosses.
    public func search(_ request: SearchRequest) throws -> SearchResult {
        try callEncoded("search", request)
    }

    /// Looks up an entry by stable ID or headword lemma.
    public func entry(_ request: EntryRequest) throws -> EntryResult {
        try callEncoded("entry", request)
    }

    /// Walks bounded etymology, cognate, and descendant links from an entry ID.
    public func etymology(_ request: EtymologyRequest) throws -> EtymologyResult {
        try callEncoded("etymology", request)
    }

    /// Returns the merged descendant tree, full language names, and counts for an entry ID.
    public func descendants(_ request: DescendantsRequest) throws -> DescendantsResult {
        try callEncoded("descendants", request)
    }

    /// Convenience overload returning the merged descendant tree for an entry ID string.
    public func descendants(_ id: String) throws -> DescendantsResult {
        try descendants(DescendantsRequest(id: id))
    }

    /// Returns the bundled map from Wiktionary language codes to full English display names.
    public func languageNames() throws -> LanguageNamesResult {
        try callNoArg("language_names")
    }

    /// Returns stored paradigm forms in slot order for an entry ID.
    public func paradigm(_ request: ParadigmRequest) throws -> ParadigmResult {
        try callEncoded("forms", request)
    }

    /// Convenience overload returning paradigm forms for an entry ID string.
    public func paradigm(_ id: String) throws -> ParadigmResult {
        try paradigm(ParadigmRequest(id: id))
    }

    /// Analyses an inflected form using the pack form index first, then Morphology.
    public func analyse(_ request: AnalyseRequest) throws -> AnalyseResult {
        try callEncoded("analyse", request)
    }

    /// Renders text or a lexicon entry ID into runes with alternatives and trace.
    public func write(_ request: WriteRequest) throws -> WriteResult {
        try callEncoded("write", request)
    }

    /// Lists Rundata bindrune combinations and font drawing status for a script.
    public func bindrunes(_ request: BindrunesRequest) throws -> BindrunesResult {
        try callEncoded("bindrunes", request)
    }

    /// Convenience overload listing bindrune combinations for a script identifier.
    public func bindrunes(_ script: String) throws -> BindrunesResult {
        try bindrunes(BindrunesRequest(script: script))
    }

    /// Reads runes into transliteration and ranked candidate readings.
    public func read(_ request: ReadRequest) throws -> ReadResult {
        try callEncoded("read", request)
    }

    /// Transliterates between runes and Latin script notation.
    public func transliterate(_ request: TranslitRequest) throws -> TranslitResult {
        try callEncoded("translit", request)
    }

    /// Finds lexicon lemmas that alliterate with the query word.
    public func alliterate(_ request: AlliterateRequest) throws -> AlliterateResult {
        try callEncoded("alliterate", request)
    }

    /// Finds lexicon lemmas that rhyme with the query word.
    public func rhyme(_ request: RhymeRequest) throws -> RhymeResult {
        try callEncoded("rhyme", request)
    }

    /// Compares 2 to 8 words side by side.
    public func compare(_ request: CompareRequest) throws -> CompareResult {
        try callEncoded("compare", request)
    }

    /// Returns accepted attesting inscriptions for an entry ID or headword lemma.
    public func attestations(_ idOrLemma: String) throws -> AttestsResult {
        try callEncoded("attests", idOrLemma)
    }

    /// Returns accepted attesting inscriptions matching optional filters and pagination.
    public func attestations(_ request: AttestsRequest) throws -> AttestsResult {
        try callEncoded("attests", request)
    }

    /// Returns full details for an inscription by stable ID, signum, Rundata signum, or alternate signum.
    public func inscription(_ idOrSignum: String) throws -> InscriptionResult {
        try callEncoded("inscription", idOrSignum)
    }

    /// Lists summary metadata for every inscription in the loaded inscriptions pack.
    public func inscriptions() throws -> InscriptionsListResult {
        try callNoArg("inscriptions")
    }

    /// Builds a dithematic Proto-Germanic personal name from two elements.
    public func buildName(_ request: NameRequest) throws -> NameResult {
        try callEncoded("build_name", request)
    }

    /// Lists attested first and second name elements from the loaded lexicon pack.
    public func nameElements(_ language: String? = nil) throws -> NameElementsResult {
        if let language {
            return try callEncoded("name_elements", ["language": language])
        }
        return try callNoArg("name_elements")
    }

    /// Checks alliterative metre rules for a poem, words, or inscription.
    public func metre(_ request: MetreRequest) throws -> MetreResult {
        try callEncoded("metre", request)
    }

    /// Lists all supported poetic metres in the loaded Prosody rule pack.
    public func metres() throws -> MetreListResult {
        try callNoArg("metres")
    }

    /// Looks up one rune across alphabets, including meanings, poems, kennings, and links.
    public func rune(_ request: RuneRequest) throws -> RuneResult {
        try callEncoded("rune", request)
    }

    /// Convenience overload looking up a rune by sign, name, or letter ID.
    public func rune(_ query: String, script: String? = nil) throws -> RuneResult {
        try rune(RuneRequest(query: query, script: script))
    }

    /// Lists all rune poems in the loaded rune-lore pack.
    public func poems() throws -> PoemResult {
        try callEncoded("poem", PoemRequest(id: nil))
    }

    /// Fetches one rune poem by ID (`old-english`, `norwegian`, `icelandic`, `swedish`, `abecedarium`).
    public func poem(_ id: String) throws -> PoemResult {
        try callEncoded("poem", PoemRequest(id: id))
    }

    /// Looks up kennings (and optionally descriptions) for a rune.
    public func kennings(_ request: KenningsRequest) throws -> KenningsResult {
        try callEncoded("kennings", request)
    }

    /// Convenience overload looking up kennings for a rune sign, name, or letter ID.
    public func kennings(_ query: String, script: String? = nil, all: Bool = false) throws -> KenningsResult {
        try kennings(KenningsRequest(query: query, script: script, all: all))
    }

    /// Verifies a release manifest, its `.minisig`, a `.wpk` pack, and its `.minisig`
    /// against the built-in Ed25519 release public key.
    public static func verifyRelease(
        manifest: Data,
        manifestSig: String,
        pack: Data,
        packSig: String
    ) throws -> VerifyReleaseResult {
        let raw = ffiVerifyRelease(
            manifest: manifest,
            manifestSig: manifestSig,
            pack: pack,
            packSig: packSig
        )
        return try decodeEnvelope(raw)
    }

    /// Verifies a single `.wpk` pack and its detached `.minisig` signature against
    /// the built-in Ed25519 release public key.
    public static func verifyPack(_ pack: Data, signature: String) throws -> VerifyPackResult {
        let raw = ffiVerifyPack(pack: pack, packSig: signature)
        return try decodeEnvelope(raw)
    }

    // MARK: - Private helpers

    private func callNoArg<ResultType: Decodable>(_ op: String) throws -> ResultType {
        try Self.decodeEnvelope(json(op, "{}"))
    }

    private func callEncoded<Req: Encodable, ResultType: Decodable>(
        _ op: String,
        _ request: Req
    ) throws -> ResultType {
        let data = try Self.encoder.encode(request)
        guard let rawRequest = String(data: data, encoding: .utf8) else {
            throw WurdaError(
                code: .invalidInput,
                message: "failed to encode request as UTF-8",
                details: Self.emptyDetails()
            )
        }
        return try Self.decodeEnvelope(json(op, rawRequest))
    }

    private static func decodeEnvelope<ResultType: Decodable>(_ raw: String) throws -> ResultType {
        let envelope = try decoder.decode(RawEnvelope<ResultType>.self, from: Data(raw.utf8))
        if envelope.ok, let result = envelope.result {
            return result
        }
        if let err = envelope.error {
            throw err
        }
        throw WurdaError(
            code: .invalidInput,
            message: "malformed response envelope",
            details: emptyDetails()
        )
    }

    private static func loadAndVerifyPack(at url: URL, verify: Verification) throws -> Data {
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw WurdaError(
                code: .pack,
                message: "failed to read pack '\(url.path)': \(error.localizedDescription)",
                details: emptyDetails()
            )
        }

        let sigURL = URL(fileURLWithPath: url.path + ".minisig")
        let sigExists = FileManager.default.fileExists(atPath: sigURL.path)

        switch verify {
        case .signed:
            guard sigExists else {
                throw WurdaError(
                    code: .signature,
                    message: "missing signature file '\(sigURL.lastPathComponent)' for pack '\(url.lastPathComponent)'",
                    details: emptyDetails()
                )
            }
            let sigText: String
            do {
                sigText = try String(contentsOf: sigURL, encoding: .utf8)
            } catch {
                throw WurdaError(
                    code: .signature,
                    message: "failed to read signature file '\(sigURL.lastPathComponent)': \(error.localizedDescription)",
                    details: emptyDetails()
                )
            }
            _ = try verifyPack(data, signature: sigText)
        case .developmentOnly:
            if sigExists {
                let sigText: String
                do {
                    sigText = try String(contentsOf: sigURL, encoding: .utf8)
                } catch {
                    throw WurdaError(
                        code: .signature,
                        message: "failed to read signature file '\(sigURL.lastPathComponent)': \(error.localizedDescription)",
                        details: emptyDetails()
                    )
                }
                _ = try verifyPack(data, signature: sigText)
            } else {
                let message = "warning: unsigned pack '\(url.path)' loaded without .minisig signature\n"
                if let msgData = message.data(using: .utf8) {
                    FileHandle.standardError.write(msgData)
                }
            }
        }

        return data
    }

    private static func emptyDetails() -> ErrorDetails {
        ErrorDetails(
            packCode: nil,
            field: nil,
            limit: nil,
            id: nil,
            character: nil,
            sound: nil,
            profile: nil,
            span: nil,
            candidates: nil,
            detail: nil
        )
    }
}

private func ffiVerifyPack(pack: Data, packSig: String) -> String {
    verifyPack(pack: pack, packSig: packSig)
}

private func ffiVerifyRelease(
    manifest: Data,
    manifestSig: String,
    pack: Data,
    packSig: String
) -> String {
    verifyRelease(manifest: manifest, manifestSig: manifestSig, pack: pack, packSig: packSig)
}

private struct RawEnvelope<T: Decodable>: Decodable {
    let format: Int
    let wurda: String
    let command: String
    let ok: Bool
    let result: T?
    let error: WurdaError?
}

import Foundation
import XCTest
@testable import Wurda

final class WurdaTests: XCTestCase {
    private struct MissingPacksError: Error, CustomStringConvertible {
        let description: String
    }

    private struct PackManifestEntry: Decodable {
        let repo: String
        let tag: String?
        let file: String
        let sig: String
    }

    private static var repoRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private static let packManifest: [String: PackManifestEntry] = {
        let url = repoRoot.appendingPathComponent("packs.json")
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: PackManifestEntry].self, from: data) else {
            fatalError("Could not read packs.json at \(url.path)")
        }
        return decoded
    }()

    private static func packEntry(_ key: String) -> PackManifestEntry {
        guard let entry = packManifest[key] else {
            fatalError("Missing pack key '\(key)' in packs.json")
        }
        return entry
    }

    private static func packsDirectory() throws -> URL {
        let env = ProcessInfo.processInfo.environment
        let requireAll = env["WURDA_REQUIRE_ALL_PACKS"] == "1"
        let isCI = env["CI"] == "true"
        let url: URL
        if let customPath = env["WURDA_PACKS_DIR"], !customPath.isEmpty {
            url = URL(fileURLWithPath: customPath, isDirectory: true)
        } else {
            url = repoRoot.appendingPathComponent("Packs", isDirectory: true)
        }
        guard FileManager.default.fileExists(atPath: url.path) else {
            let msg = "Packs directory not found at \(url.path). Run scripts/fetch-packs.sh first."
            if isCI || requireAll {
                XCTFail(msg)
                throw MissingPacksError(description: msg)
            }
            throw XCTSkip(msg)
        }
        return url
    }

    private static func packURL(_ key: String, envOverride: String? = nil) throws -> URL {
        let env = ProcessInfo.processInfo.environment
        let entry = packEntry(key)
        let requireAll = env["WURDA_REQUIRE_ALL_PACKS"] == "1"
        let isCI = env["CI"] == "true"
        let mustExist = requireAll || (isCI && entry.tag != nil)

        let url: URL
        if let envName = envOverride, let custom = env[envName], !custom.isEmpty {
            url = URL(fileURLWithPath: custom)
        } else {
            let dir = try packsDirectory()
            url = dir.appendingPathComponent(entry.file)
        }

        guard FileManager.default.fileExists(atPath: url.path) else {
            let msg = "Required pack '\(key)' (\(entry.file)) not found at \(url.path)."
            if mustExist {
                XCTFail(msg)
                throw MissingPacksError(description: msg)
            }
            throw XCTSkip(msg)
        }
        return url
    }

    private static func packSigURL(_ key: String) throws -> URL {
        let dir = try packsDirectory()
        let entry = packEntry(key)
        let url = dir.appendingPathComponent(entry.sig)
        guard FileManager.default.fileExists(atPath: url.path) else {
            let msg = "Signature file '\(entry.sig)' not found at \(url.path)."
            XCTFail(msg)
            throw MissingPacksError(description: msg)
        }
        return url
    }

    private static func openRealPacks() throws -> Wurda {
        let lexiconURL = try packURL("gem-pro")
        let inscriptionsURL = try packURL("proto-norse")
        return try Wurda(lexicon: lexiconURL, inscriptions: inscriptionsURL, verify: .signed)
    }

    func testSearchWolf() throws {
        let wurda = try Self.openRealPacks()
        let result = try wurda.search(SearchRequest(query: "wolf", language: "gem-pro", mode: .auto, limit: 3, typos: true))
        XCTAssertTrue(result.truncated)
        XCTAssertEqual(result.hits.count, 3)

        XCTAssertEqual(result.hits[0].entryId, "gem-pro/wulfaz-1")
        XCTAssertEqual(result.hits[0].lemma, "wulfaz")
        XCTAssertEqual(result.hits[0].glossPreview, "wolf")
        XCTAssertEqual(result.hits[0].label.kind, .reconstructed)

        XCTAssertEqual(result.hits[1].entryId, "gem-pro/freko-1")
        XCTAssertEqual(result.hits[1].lemma, "frekô")
        XCTAssertEqual(result.hits[1].glossPreview, "wolf")
        XCTAssertEqual(result.hits[1].label.kind, .reconstructed)

        XCTAssertEqual(result.hits[2].entryId, "gem-pro/wargaz-1")
        XCTAssertEqual(result.hits[2].lemma, "wargaz")
        XCTAssertEqual(result.hits[2].glossPreview, "wolf")
        XCTAssertEqual(result.hits[2].label.kind, .reconstructed)
    }

    func testWriteWulfaz() throws {
        let wurda = try Self.openRealPacks()
        let result = try wurda.write(WriteRequest(textOrId: "wulfaz"))
        XCTAssertEqual(result.text, "ᚹᚢᛚᚠᚨᛉ")
        XCTAssertEqual(result.transliteration, "wulfaz")
        XCTAssertEqual(result.glyphs.first?.letter, "elder.wunjo")
    }

    func testEntryNotFoundError() throws {
        let wurda = try Self.openRealPacks()
        XCTAssertThrowsError(try wurda.entry(EntryRequest(idOrLemma: "xyzzy"))) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .notFound)
            XCTAssertEqual(wurdaError.message, "entry 'xyzzy' not found")
        }
    }

    func testParadigmWulfaz() throws {
        let wurda = try Self.openRealPacks()
        let paradigm = try wurda.paradigm("gem-pro/wulfaz-1")
        XCTAssertEqual(paradigm.entryId, "gem-pro/wulfaz-1")

        func forms(for slot: String) -> [String] {
            paradigm.rows.first(where: { $0.slot == slot })?.forms.map(\.form) ?? []
        }

        XCTAssertEqual(forms(for: "Case=Nom|Number=Sing"), ["wulfaz"])
        XCTAssertEqual(forms(for: "Case=Nom|Number=Plur"), ["wulfōz", "wulfōs"])
        XCTAssertEqual(forms(for: "Case=Gen|Number=Sing"), ["wulfas", "wulfis"])
        XCTAssertEqual(forms(for: "Case=Gen|Number=Plur"), ["wulfǫ̂"])
        XCTAssertEqual(forms(for: "Case=Dat|Number=Plur"), ["wulfamaz"])
    }

    func testTamperedPackRejectedBySignatureCheck() throws {
        let lexiconURL = try Self.packURL("gem-pro")
        let sigURL = try Self.packSigURL("gem-pro")

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("wurda-swift-tamper-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        var tamperedBytes = try Data(contentsOf: lexiconURL)
        tamperedBytes[tamperedBytes.count - 1] ^= 0xFF
        let tamperedURL = tempDir.appendingPathComponent("tampered.wpk")
        let tamperedSigURL = tempDir.appendingPathComponent("tampered.wpk.minisig")
        try tamperedBytes.write(to: tamperedURL)
        try FileManager.default.copyItem(at: sigURL, to: tamperedSigURL)

        XCTAssertThrowsError(try Wurda(lexicon: tamperedURL, verify: .signed)) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .signature)
        }

        // Missing signature must also refuse under .signed.
        let unsignedURL = tempDir.appendingPathComponent("unsigned.wpk")
        try FileManager.default.copyItem(at: lexiconURL, to: unsignedURL)
        XCTAssertThrowsError(try Wurda(lexicon: unsignedURL, verify: .signed)) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .signature)
        }

        // .developmentOnly permits opening an unsigned pack.
        let devWurda = try Wurda(lexicon: unsignedURL, verify: .developmentOnly)
        let info = try devWurda.info()
        XCTAssertEqual(info.packs.count, 1)
    }

    func testSendableConcurrentCalls() async throws {
        let wurda = try Self.openRealPacks()
        try await withThrowingTaskGroup(of: Bool.self) { group in
            for i in 0..<12 {
                group.addTask {
                    switch i % 4 {
                    case 0:
                        let res = try wurda.search(SearchRequest(query: "wolf", limit: 3))
                        return res.hits.first?.lemma == "wulfaz"
                    case 1:
                        let res = try wurda.write(WriteRequest(textOrId: "wulfaz"))
                        return res.text == "ᚹᚢᛚᚠᚨᛉ"
                    case 2:
                        let res = try wurda.paradigm("gem-pro/wulfaz-1")
                        return !res.rows.isEmpty
                    default:
                        let res = try wurda.entry(EntryRequest(idOrLemma: "gem-pro/wulfaz-1"))
                        if case .found(let detail) = res {
                            return detail.lemma == "wulfaz"
                        }
                        return false
                    }
                }
            }
            for try await ok in group {
                XCTAssertTrue(ok)
            }
        }
    }

    func testUnknownErrorCodeAndEnumFallbacks() throws {
        let rawError = """
        {"code":"future_error_code","message":"future","details":{"pack_code":null,"field":null,"limit":null,"id":null,"character":null,"sound":null,"profile":null,"span":null,"candidates":null,"detail":null}}
        """
        let decoded = try JSONDecoder().decode(WurdaError.self, from: Data(rawError.utf8))
        XCTAssertEqual(decoded.code, .unknown("future_error_code"))
        XCTAssertEqual(decoded.code.rawValue, "future_error_code")

        let reencoded = try JSONEncoder().encode(decoded)
        let redecoded = try JSONDecoder().decode(WurdaError.self, from: reencoded)
        XCTAssertEqual(redecoded.code, .unknown("future_error_code"))
    }

    func testInscriptionsListAndFullAttestations() throws {
        let wurda = try Self.openRealPacks()
        let list = try wurda.inscriptions()
        XCTAssertEqual(list.inscriptions.count, 278)

        let attests = try wurda.attestations("harjaz")
        XCTAssertFalse(attests.attestations.isEmpty)
        let dr207 = try XCTUnwrap(attests.attestations.first(where: { $0.signum == "DR 207" }))
        XCTAssertEqual(dr207.transliteration, "harja")
        XCTAssertEqual(dr207.runes, "ᚺᚨᚱᛃᚨ")
        XCTAssertNotNil(dr207.tokenSpan)
    }

    func testBuildNameAndElementsOnRealPacks() throws {
        let wurda = try Self.openRealPacks()
        let elements = try wurda.nameElements()
        XCTAssertFalse(elements.firstElements.isEmpty)
        XCTAssertFalse(elements.secondElements.isEmpty)

        let name = try wurda.buildName(NameRequest(first: "hlewaz", second: "gastiz"))
        XCTAssertEqual(name.name, "Hlewagastiz")
        XCTAssertEqual(name.carvedRunes, "ᚺᛚᛖᚹᚨᚷᚨᛊᛏᛁᛉ")
        XCTAssertEqual(name.label, .attested)
        XCTAssertTrue(name.inscriptions.contains(where: { $0.signum == "DR 12" }))

        let newName = try wurda.buildName(NameRequest(first: "wulfaz", second: "harjaz"))
        XCTAssertEqual(newName.name, "Wulfaharjaz")
        XCTAssertEqual(newName.label, .new)
    }

    func testDescendantsRomanAndLanguageNamesOnRealPacks() throws {
        let wurda = try Self.openRealPacks()
        let names = try wurda.languageNames()
        XCTAssertEqual(names.count, 405)
        XCTAssertEqual(names["gmq-pro"], "Proto-Norse")
        XCTAssertEqual(names["got"], "Gothic")
        XCTAssertEqual(names["yi"], "Yiddish")

        let tree = try wurda.descendants("gem-pro/hurna-1")
        XCTAssertEqual(tree.entryId, "gem-pro/hurna-1")
        XCTAssertEqual(tree.languageCount, 37)

        var foundRomans: [String: (term: String, roman: String)] = [:]
        func walk(_ nodes: [MergedDescendant]) {
            for node in nodes {
                for t in node.terms {
                    if let roman = t.roman {
                        foundRomans[node.lang] = (t.term, roman)
                    }
                }
                walk(node.children)
            }
        }
        walk(tree.nodes)
        XCTAssertEqual(foundRomans["gmq-pro"]?.term, "ᚺᛟᚱᚾᚨ")
        XCTAssertEqual(foundRomans["gmq-pro"]?.roman, "horna")
        XCTAssertEqual(foundRomans["got"]?.term, "𐌷𐌰𐌿𐍂𐌽")
        XCTAssertEqual(foundRomans["got"]?.roman, "haurn")
        XCTAssertEqual(foundRomans["yi"]?.term, "האָרן")
        XCTAssertEqual(foundRomans["yi"]?.roman, "horn")
    }

    func testCompareAndRemainingOperationsOnRealPacks() throws {
        let wurda = try Self.openRealPacks()
        let compared = try wurda.compare(CompareRequest(words: ["gem-pro/hurna-1", "gem-pro/swerda-1"]))
        if case .compared(let payload) = compared {
            XCTAssertEqual(payload.words.count, 2)
        } else {
            XCTFail("Expected .compared result")
        }

        let etym = try wurda.etymology(EtymologyRequest(id: "gem-pro/hurna-1", maxDepth: 2))
        XCTAssertEqual(etym.root.id, "gem-pro/hurna-1")

        let analysed = try wurda.analyse(AnalyseRequest(form: "swerdamaz"))
        XCTAssertFalse(analysed.analyses.isEmpty)

        let read = try wurda.read(ReadRequest(runes: "ᚺᚢᚱᚾᚨ"))
        XCTAssertEqual(read.transliteration, "hurna")
        let readHildiz = try wurda.read(ReadRequest(runes: "ᚺᛁᛚᛞᛁᛉ", pairing: "gem-pro.elder-futhark"))
        XCTAssertFalse(readHildiz.words.isEmpty, "readHildiz=\(readHildiz)")

        let allit = try wurda.alliterate(AlliterateRequest(word: "harjaz", limit: 5))
        XCTAssertFalse(allit.hits.isEmpty, "allit=\(allit)")

        let rhyme = try wurda.rhyme(RhymeRequest(word: "harjaz", limit: 5))
        XCTAssertFalse(rhyme.hits.isEmpty, "rhyme=\(rhyme)")

        let ins = try wurda.inscription("DR 12")
        XCTAssertEqual(ins.signum, "DR 12")
    }

    // MARK: - Old Norse, Multi-Pack, Catalog, and 0.6.0 Compatibility

    private static func oldNorsePackURL() throws -> URL {
        try packURL("non", envOverride: "WURDA_OLD_NORSE_PACK")
    }

    private static func openDualPacks() throws -> (Wurda, URL, URL, URL) {
        let pgmcURL = try packURL("gem-pro")
        let nonURL = try oldNorsePackURL()
        let inscriptionsURL = try packURL("proto-norse")
        let wurda = try Wurda(
            lexicons: [pgmcURL, nonURL],
            inscriptions: inscriptionsURL,
            verify: .developmentOnly
        )
        return (wurda, pgmcURL, nonURL, inscriptionsURL)
    }

    func testZeroSixSourceCompatibility() throws {
        // Verifies 0.6.0 initialiser signatures compile unchanged after adding optional fields.
        let label = Label(kind: .reconstructed, inscriptions: [], checkedAgainst: nil)
        let sense = SenseItem(id: "s1", glosses: [], tags: [])
        XCTAssertEqual(label.kind, .reconstructed)
        XCTAssertNil(label.dictionarySources)
        XCTAssertNil(sense.label)

        let lexiconURL = try Self.packURL("gem-pro")
        let inscriptionsURL = try Self.packURL("proto-norse")
        let wurda = try Wurda(lexicon: lexiconURL, inscriptions: inscriptionsURL, verify: .signed)
        XCTAssertEqual(try wurda.info().packs.count, 1)
    }

    func testCatalogLanguagesScriptsAndVariants() throws {
        let wurda = try Self.openRealPacks()
        let catalog = try wurda.catalog()
        let supported = try wurda.supportedLanguages()
        XCTAssertEqual(catalog.languages, supported)

        XCTAssertGreaterThanOrEqual(catalog.languages.count, 2)
        XCTAssertEqual(catalog.languages[0].code, "gem-pro")
        XCTAssertEqual(catalog.languages[0].name, "Proto-Germanic")
        XCTAssertTrue(catalog.languages[0].hasLoadedPack)
        XCTAssertEqual(catalog.languages[0].defaultVariant?.pairingId, "gem-pro.elder-futhark")

        let oldNorse = try XCTUnwrap(catalog.language("non"))
        XCTAssertEqual(oldNorse.name, "Old Norse")
        XCTAssertFalse(oldNorse.hasLoadedPack)
        XCTAssertEqual(oldNorse.defaultVariant?.pairingId, "non.younger-futhark.long-branch")
        XCTAssertEqual(
            oldNorse.variants.map(\.pairingId),
            [
                "non.younger-futhark.long-branch",
                "non.younger-futhark.short-twig",
                "non.younger-futhark.staveless",
                "non.medieval-runes",
            ]
        )
        for variant in oldNorse.variants where variant.pairingId != "non.medieval-runes" {
            XCTAssertEqual(variant.keyFamily, "younger-futhark")
        }

        let staveless = try XCTUnwrap(catalog.variant(pairingId: "non.younger-futhark.staveless"))
        XCTAssertTrue(staveless.requiresSpecialFont)
        let fontNote = try XCTUnwrap(staveless.fontNote)
        XCTAssertTrue(fontNote.contains("BabelStone Runic Staveless"), fontNote)
        XCTAssertTrue(fontNote.contains("OFL 1.1"), fontNote)

        let longBranch = try XCTUnwrap(catalog.variant(pairingId: "non.younger-futhark.long-branch"))
        XCTAssertFalse(longBranch.requiresSpecialFont)
        XCTAssertNil(longBranch.fontNote)
    }

    func testDuplicateLanguagePackThrowsClearError() throws {
        let pgmcURL = try Self.packURL("gem-pro")
        let pgmcData = try Data(contentsOf: pgmcURL)

        XCTAssertThrowsError(try Wurda(lexicons: [pgmcURL, pgmcURL], verify: .signed)) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .duplicateLanguage)
            XCTAssertTrue(wurdaError.message.contains("gem-pro"), wurdaError.message)
        }

        XCTAssertThrowsError(try Wurda(packs: [pgmcData, pgmcData])) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .duplicateLanguage)
            XCTAssertTrue(wurdaError.message.contains("gem-pro"), wurdaError.message)
        }
    }

    func testMultiLexiconSignatureVerification() throws {
        let pgmcURL = try Self.packURL("gem-pro")
        let sigURL = try Self.packSigURL("gem-pro")

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("wurda-swift-multi-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let unsignedURL = tempDir.appendingPathComponent("second-unsigned.wpk")
        try FileManager.default.copyItem(at: pgmcURL, to: unsignedURL)

        // Signed mode refuses if any pack in the list lacks a signature.
        XCTAssertThrowsError(try Wurda(lexicons: [pgmcURL, unsignedURL], verify: .signed)) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .signature)
        }

        // Tampering the first pack still fails even under .developmentOnly because its .minisig exists.
        var tamperedBytes = try Data(contentsOf: pgmcURL)
        tamperedBytes[tamperedBytes.count - 1] ^= 0xFF
        let tamperedURL = tempDir.appendingPathComponent("tampered.wpk")
        let tamperedSigURL = tempDir.appendingPathComponent("tampered.wpk.minisig")
        try tamperedBytes.write(to: tamperedURL)
        try FileManager.default.copyItem(at: sigURL, to: tamperedSigURL)

        XCTAssertThrowsError(try Wurda(lexicons: [tamperedURL], verify: .developmentOnly)) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .signature)
        }
    }

    func testPacklessOldNorseWriteReadAndMetre() throws {
        let wurda = try Wurda(packs: [])

        let lb = try wurda.write(WriteRequest(textOrId: "konungʀ", pairing: "non.younger-futhark.long-branch"))
        XCTAssertEqual(lb.text, "ᚴᚢᚾᚢᚴᛦ")
        XCTAssertEqual(lb.transliteration, "kunukR")

        let st = try wurda.write(WriteRequest(textOrId: "konungʀ", pairing: "non.younger-futhark.short-twig"))
        XCTAssertEqual(st.text, "ᚴᚢᚿᚢᚴᛧ")
        XCTAssertEqual(st.transliteration, "kunukR")

        let sl = try wurda.write(WriteRequest(textOrId: "konungʀ", pairing: "non.younger-futhark.staveless"))
        XCTAssertEqual(sl.text, "ᚴᚢᚿᚢᚴᛦ")
        XCTAssertEqual(sl.transliteration, "kunukR")
        XCTAssertTrue(sl.warnings.contains(where: { $0.kind == "font_required" }))

        let med = try wurda.write(WriteRequest(textOrId: "konungr", pairing: "non.medieval-runes"))
        XCTAssertEqual(med.text, "ᚴᚮᚿᚢᚿᚵᚱ")
        XCTAssertEqual(med.transliteration, "konungr")

        let readMed = try wurda.read(ReadRequest(runes: "ᚴᚮᚿᚢᚿᚵᚱ", pairing: "non.medieval-runes", maxCandidates: 5))
        XCTAssertEqual(readMed.transliteration, "konungr")

        let read = try wurda.read(ReadRequest(runes: "ᚴᚢᚾᚢᚴᛦ", pairing: "non.younger-futhark.long-branch", maxCandidates: 5))
        XCTAssertEqual(read.transliteration, "kunukR")
        XCTAssertFalse(read.words.isEmpty)

        let metres = try wurda.metres()
        XCTAssertFalse(metres.metres.isEmpty)
        let havamal = try wurda.metre(MetreRequest(
            language: "non",
            metre: "ljodahattr",
            text: "Deyr fé\ndeyja frændr\ndeyr sjálfr it sama\nek veit einn\nat aldri deyr\ndómr um dauðan hvern"
        ))
        XCTAssertEqual(havamal.language, "non")
        XCTAssertFalse(havamal.metres.isEmpty)
    }

    // MARK: - Old Frisian

    func testPacklessOldFrisianWritesTheFuthorcAsAConvention() throws {
        let wurda = try Wurda(packs: [])
        let oldFrisian = try XCTUnwrap(try wurda.catalog().language("ofs"))
        XCTAssertEqual(oldFrisian.name, "Old Frisian")
        XCTAssertFalse(oldFrisian.hasLoadedPack)
        XCTAssertEqual(oldFrisian.variants.map(\.pairingId), ["ofs.anglo-frisian-futhorc"])

        let written = try wurda.write(WriteRequest(textOrId: "kening", pairing: "ofs.anglo-frisian-futhorc"))
        XCTAssertEqual(written.text, "ᚳᛖᚾᛁᛝ")
        XCTAssertEqual(written.transliteration, "ceniŋ")
        XCTAssertEqual(written.label.kind, .reconstructed)
    }

    func testOtherSpellingsAreOptionalOnEntries() throws {
        let wurda = try Self.openRealPacks()
        guard case .found(let entry) = try wurda.entry(EntryRequest(idOrLemma: "gem-pro/kuningaz-1")) else {
            XCTFail("Expected .found for gem-pro/kuningaz-1")
            return
        }
        XCTAssertNil(entry.otherSpellings)

        let encoded = try JSONEncoder().encode(entry)
        var object = try XCTUnwrap(try JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        XCTAssertNil(object["other_spellings"])
        object["other_spellings"] = ["kining", "koning"]
        let decoded = try JSONDecoder().decode(EntryDetail.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(decoded.otherSpellings, ["kining", "koning"])
    }

    func testOldFrisianPack() throws {
        let dir = try Self.packsDirectory()
        let entry = Self.packEntry("ofs")
        let path = dir.appendingPathComponent(entry.file)
        guard FileManager.default.fileExists(atPath: path.path) else {
            let msg = "Required signed pack 'ofs' (\(entry.file)) not found at \(path.path). Run scripts/fetch-packs.sh first."
            XCTFail(msg)
            throw MissingPacksError(description: msg)
        }
        let pgmc = Self.packEntry("gem-pro")
        let lexicon = dir.appendingPathComponent(pgmc.file)
        guard FileManager.default.fileExists(atPath: lexicon.path) else {
            let msg = "Required signed pack 'gem-pro' (\(pgmc.file)) not found at \(lexicon.path). Run scripts/fetch-packs.sh first."
            XCTFail(msg)
            throw MissingPacksError(description: msg)
        }
        let wurda = try Wurda(lexicons: [lexicon, path], verify: .signed)

        let german = try wurda.search(SearchRequest(query: "schwert", language: "ofs", limit: 5))
        let swerd = try XCTUnwrap(german.hits.first(where: { $0.entryId == "ofs/swerd-1" }))
        XCTAssertEqual(swerd.lemma, "swerd")

        guard case .found(let kening) = try wurda.entry(EntryRequest(idOrLemma: "ofs/kening-1", withRunes: true)) else {
            XCTFail("Expected .found for ofs/kening-1")
            return
        }
        XCTAssertTrue(try XCTUnwrap(kening.otherSpellings).contains("koning"))
        XCTAssertTrue(kening.senses.flatMap(\.glosses).contains(where: { $0.lang == "de" && $0.text == "könig" }))
        XCTAssertEqual(kening.runes?.text, "ᚳᛖᚾᛁᛝ")
        XCTAssertTrue((kening.crossLinks ?? []).contains(where: { $0.entryId == "gem-pro/kuningaz-1" }))

        let forms = try wurda.paradigm("ofs/kening-1")
        XCTAssertTrue(forms.rows.contains(where: { $0.forms.contains(where: { $0.form == "keninges" }) }))

        // There are no verse rules for Old Frisian.
        XCTAssertThrowsError(try wurda.alliterate(AlliterateRequest(word: "kening", language: "ofs")))
    }

    func testDualPackOpenAndReopenLater() throws {
        let pgmcURL = try Self.packURL("gem-pro")
        let nonURL = try Self.oldNorsePackURL()
        let inscriptionsURL = try Self.packURL("proto-norse")

        // Start with Proto-Germanic only.
        let single = try Wurda(lexicon: pgmcURL, inscriptions: inscriptionsURL, verify: .signed)
        XCTAssertEqual(try single.info().packs.count, 1)
        XCTAssertEqual(try single.catalog().loadedLanguages.map(\.code), ["gem-pro"])

        // Add the Old Norse pack later by opening a new immutable instance with both URLs.
        let dual = try Wurda(lexicons: [pgmcURL, nonURL], inscriptions: inscriptionsURL, verify: .developmentOnly)
        let info = try dual.info()
        XCTAssertEqual(info.packs.count, 2)
        XCTAssertEqual(try dual.catalog().loadedLanguages.map(\.code), ["gem-pro", "non"])
    }

    func testDualPackSearchSwordAndWolf() throws {
        let (wurda, _, _, _) = try Self.openDualPacks()

        for query in ["sword", "wolf"] {
            let pgmcHits = try wurda.search(SearchRequest(query: query, language: "gem-pro", limit: 10))
            XCTAssertFalse(pgmcHits.hits.isEmpty, "gem-pro search '\(query)' returned no hits")
            XCTAssertTrue(pgmcHits.hits.allSatisfy { $0.language == "gem-pro" })

            let nonHits = try wurda.search(SearchRequest(query: query, language: "non", limit: 10))
            XCTAssertFalse(nonHits.hits.isEmpty, "non search '\(query)' returned no hits")
            XCTAssertTrue(nonHits.hits.allSatisfy { $0.language == "non" })
            XCTAssertTrue(nonHits.hits.allSatisfy { $0.label.kind == .attested })
            let firstSources = nonHits.hits.first?.label.dictionarySources ?? []
            XCTAssertFalse(firstSources.isEmpty, "non '\(query)' missing dictionary_sources")
        }

        let nonWolf = try wurda.search(SearchRequest(query: "wolf", language: "non", limit: 10))
        XCTAssertTrue(nonWolf.hits.contains(where: { $0.entryId == "non/ulfr-1" }))
        let nonSword = try wurda.search(SearchRequest(query: "sword", language: "non", limit: 10))
        XCTAssertTrue(nonSword.hits.contains(where: { $0.entryId == "non/sverd-1" }))
    }

    func testOldNorseTablesAndOptionalFields() throws {
        let (wurda, _, _, _) = try Self.openDualPacks()

        // dagr: entry label is attested with dictionary sources; table form degi is reconstructed (Wiktionary origin) with Definite=Def forms present.
        let dagr = try wurda.paradigm("non/dagr-1")
        XCTAssertEqual(dagr.label.kind, .attested)
        XCTAssertFalse((dagr.label.dictionarySources ?? []).isEmpty)
        XCTAssertNil(dagr.noTableReason)
        let dagrDatSg = dagr.rows
            .first(where: { $0.slot.contains("Case=Dat") && $0.slot.contains("Number=Sing") && $0.slot.contains("Definite=Ind") })?
            .forms ?? []
        XCTAssertTrue(dagrDatSg.contains(where: { $0.form == "degi" && $0.origin == "wiktionary" && $0.label.kind == .reconstructed }), "dagrDatSg=\(dagrDatSg)")
        let dagrDefNomSg = dagr.rows
            .first(where: { $0.slot.contains("Case=Nom") && $0.slot.contains("Number=Sing") && $0.slot.contains("Definite=Def") })?
            .forms ?? []
        XCTAssertTrue(dagrDefNomSg.contains(where: { $0.form == "dagrinn" }), "dagrDefNomSg=\(dagrDefNomSg)")

        // kona: genitive plural kvenna.
        let kona = try wurda.paradigm("non/kona-1")
        let konaGenPl = kona.rows
            .first(where: { $0.slot.contains("Case=Gen") && $0.slot.contains("Number=Plur") && $0.slot.contains("Definite=Ind") })?
            .forms.map(\.form) ?? []
        XCTAssertTrue(konaGenPl.contains("kvenna"), "konaGenPl=\(konaGenPl)")

        // bera: mediopassive -sk forms (Voice=Mid).
        let bera = try wurda.paradigm("non/bera-2")
        let midRows = bera.rows.filter { $0.slot.contains("Voice=Mid") }
        XCTAssertFalse(midRows.isEmpty, "expected Voice=Mid rows on non/bera-2")
        let allMidForms = midRows.flatMap { $0.forms.map(\.form) }
        XCTAssertTrue(allMidForms.contains("berask"), "allMidForms=\(allMidForms)")
        XCTAssertTrue(allMidForms.contains("barsk"), "allMidForms=\(allMidForms)")

        // stubbr: no safe table reason on both entry and paradigm.
        let stubbrParadigm = try wurda.paradigm("non/stubbr-1")
        XCTAssertTrue(stubbrParadigm.rows.isEmpty)
        XCTAssertNotNil(stubbrParadigm.noTableReason)

        let stubbrEntry = try wurda.entry(EntryRequest(idOrLemma: "non/stubbr-1", withRunes: true))
        guard case .found(let stubbrDetail) = stubbrEntry else {
            XCTFail("Expected .found for non/stubbr-1")
            return
        }
        XCTAssertNotNil(stubbrDetail.noTableReason)
        XCTAssertEqual(stubbrDetail.label.kind, .attested)
        XCTAssertFalse((stubbrDetail.label.dictionarySources ?? []).isEmpty)

        // ulfr: word label carries dictionary sources; senses list Wiktionary first and Zoega below via gloss source.
        let ulfrEntry = try wurda.entry(EntryRequest(idOrLemma: "non/ulfr-1", withRunes: true))
        guard case .found(let ulfrDetail) = ulfrEntry else {
            XCTFail("Expected .found for non/ulfr-1")
            return
        }
        XCTAssertEqual(ulfrDetail.label.kind, .attested)
        XCTAssertEqual(ulfrDetail.label.dictionarySources, ["English Wiktionary", "Zoega (1910)"])
        XCTAssertGreaterThanOrEqual(ulfrDetail.senses.count, 2)
        XCTAssertEqual(ulfrDetail.senses[0].glosses.first?.source.kind, "wiktionary")
        XCTAssertEqual(ulfrDetail.senses[1].glosses.first?.source.kind, "work")
        XCTAssertEqual(ulfrDetail.senses[1].glosses.first?.source.work, "zoega-1910")

        // Verify optional SenseItem.label decodes when present in JSON.
        let senseJSON = """
        {"id":"s1","glosses":[],"tags":[],"label":{"kind":"attested","inscriptions":[],"checked_against":null,"dictionary_sources":["Zoega (1910)"]}}
        """
        let decodedSense = try JSONDecoder().decode(SenseItem.self, from: Data(senseJSON.utf8))
        XCTAssertEqual(decodedSense.label?.kind, .attested)
        XCTAssertEqual(decodedSense.label?.dictionarySources, ["Zoega (1910)"])
    }

    func testOldNorseKonungrThreeVariants() throws {
        let (wurda, _, _, _) = try Self.openDualPacks()

        let byId = try wurda.write(WriteRequest(textOrId: "non/konungr-1"))
        let variants = try XCTUnwrap(byId.variants)
        XCTAssertEqual(variants.count, 4)

        let expected: [(pairingId: String, runes: String, translit: String)] = [
            ("non.younger-futhark.long-branch", "ᚴᚢᚾᚢᚴᛦ", "kunukR"),
            ("non.younger-futhark.short-twig", "ᚴᚢᚿᚢᚴᛧ", "kunukR"),
            ("non.younger-futhark.staveless", "ᚴᚢᚿᚢᚴᛦ", "kunukR"),
            ("non.medieval-runes", "ᚴᚮᚿᚢᚿᚵᚱ", "konungr"),
        ]

        for exp in expected {
            let v = try XCTUnwrap(variants.first(where: { $0.pairingId == exp.pairingId }))
            XCTAssertEqual(v.text, exp.runes)
            XCTAssertEqual(v.transliteration, exp.translit)
            if exp.pairingId == "non.medieval-runes" {
                XCTAssertTrue(v.text.hasSuffix("ᚱ"), "expected plain r-rune suffix on \(v.text)")
            } else {
                XCTAssertTrue(v.text.hasSuffix("ᛦ") || v.text.hasSuffix("ᛧ"), "expected yr-rune suffix on \(v.text)")
            }

            let direct = try wurda.write(WriteRequest(textOrId: "non/konungr-1", pairing: exp.pairingId))
            XCTAssertEqual(direct.text, exp.runes)
            XCTAssertEqual(direct.transliteration, exp.translit)
            if exp.pairingId.hasSuffix("staveless") {
                XCTAssertTrue(direct.warnings.contains(where: { $0.kind == "font_required" }))
            }
        }
    }

    func testCrossLinksUlfrAndWulfaz() throws {
        let (wurda, _, _, _) = try Self.openDualPacks()

        guard case .found(let ulfr) = try wurda.entry(EntryRequest(idOrLemma: "non/ulfr-1", withRunes: true)) else {
            XCTFail("Expected .found for non/ulfr-1")
            return
        }
        let ulfrLinks = ulfr.crossLinks ?? []
        XCTAssertTrue(
            ulfrLinks.contains(where: { $0.entryId == "gem-pro/wulfaz-1" && $0.language == "gem-pro" }),
            "ulfrLinks=\(ulfrLinks)"
        )

        guard case .found(let wulfaz) = try wurda.entry(EntryRequest(idOrLemma: "gem-pro/wulfaz-1", withRunes: true)) else {
            XCTFail("Expected .found for gem-pro/wulfaz-1")
            return
        }
        let wulfazLinks = wulfaz.crossLinks ?? []
        XCTAssertTrue(
            wulfazLinks.contains(where: { $0.entryId == "non/ulfr-1" && $0.language == "non" }),
            "wulfazLinks=\(wulfazLinks)"
        )
    }

    func testDecodesWordsFromGotland() throws {
        // Real output of `wurda --lang non entry non/steinn-1 --json`.
        let json = #"""
        {
          "language": "gmq-ogt",
          "language_name": "Old Gutnish",
          "place_label": "On Gotland",
          "words": [
            {
              "entry": {
                "id": "gmq-ogt/stain-1",
                "language": "gmq-ogt",
                "lemma": "stain",
                "pos": "noun",
                "gender": "masc",
                "class": null,
                "gloss_preview": "stone",
                "label": {
                  "kind": "attested",
                  "inscriptions": [],
                  "checked_against": null,
                  "dictionary_sources": [
                    "Pipping (1905-1907)"
                  ]
                }
              },
              "senses": [
                {
                  "id": "s1",
                  "glosses": [
                    {
                      "lang": "en",
                      "text": "stone",
                      "source": {
                        "kind": "work",
                        "work": "pipping-1905",
                        "locator": "p. 74"
                      },
                      "review": {
                        "status": "imported",
                        "by": null,
                        "date": null
                      }
                    },
                    {
                      "lang": "sv",
                      "text": "sten",
                      "source": {
                        "kind": "work",
                        "work": "pipping-1905",
                        "locator": "p. 74"
                      },
                      "review": {
                        "status": "imported",
                        "by": null,
                        "date": null
                      }
                    }
                  ],
                  "tags": []
                }
              ],
              "reason": "Wiktionary gives the two words as a pair: ei as ai (Noreen 1904, § 124)",
              "evidence": {
                "language_name": "Old Gutnish",
                "headword_attested": false,
                "uncertain": false,
                "grammar": "m.",
                "forms": [
                  {
                    "form": "staini",
                    "slot": "Case=Dat|Number=Sing",
                    "text": "guta-lag",
                    "places": [
                      "23:19"
                    ],
                    "count": 1
                  },
                  {
                    "form": "[scur]stainum",
                    "slot": "Case=Dat|Number=Plur",
                    "text": "guta-lag",
                    "places": [
                      "56:7"
                    ],
                    "count": 1
                  }
                ],
                "texts": [
                  {
                    "id": "guta-lag",
                    "name": "Guta lag",
                    "description": "The law of Gotland, main text: manuscript Holm. B 64 in the National Library of Sweden, Stockholm (Pipping's codex A)",
                    "source": "Hugo Pipping, Guta lag och Guta saga jämte ordbok (Copenhagen, 1905-1907)"
                  }
                ]
              }
            }
          ],
          "carved_on": {
            "count": 45,
            "count_note": "Count of linked inscriptions in the loaded corpus.",
            "sample": [
              {
                "inscription_id": "g-1",
                "signum": "G 1",
                "find_place": "Sundre kyrka, Hoburgs ting, SE",
                "country": "SE",
                "dating": "M andra hälften av 1200-t",
                "token_raw": "(s)(t)(a)(i)[n]"
              },
              {
                "inscription_id": "g-102",
                "signum": "G 102",
                "find_place": "Lye kyrka, Garda ting, SE",
                "country": "SE",
                "dating": "M 1400-t",
                "token_raw": "stain"
              }
            ],
            "carved_spellings": [
              {
                "spelling": "stain",
                "count": 34,
                "origin": "carved"
              },
              {
                "spelling": "stan",
                "count": 3,
                "origin": "carved"
              },
              {
                "spelling": "sain",
                "count": 2,
                "origin": "carved"
              },
              {
                "spelling": "stainin",
                "count": 2,
                "origin": "carved"
              },
              {
                "spelling": "satain",
                "count": 1,
                "origin": "carved"
              },
              {
                "spelling": "staen",
                "count": 1,
                "origin": "carved"
              },
              {
                "spelling": "staina",
                "count": 1,
                "origin": "carved"
              },
              {
                "spelling": "stin",
                "count": 1,
                "origin": "carved"
              },
              {
                "spelling": "sþan",
                "count": 1,
                "origin": "carved"
              }
            ]
          }
        }
        """#
        let regional = try JSONDecoder().decode(RegionalEvidence.self, from: Data(json.utf8))
        XCTAssertEqual(regional.language, "gmq-ogt")
        XCTAssertEqual(regional.placeLabel, "On Gotland")
        let word = try XCTUnwrap(regional.words.first)
        XCTAssertEqual(word.entry.id, "gmq-ogt/stain-1")
        XCTAssertEqual(word.senses.first?.glosses.first?.text, "stone")
        XCTAssertFalse(word.evidence.forms.isEmpty)
        XCTAssertTrue(word.evidence.forms.allSatisfy { !$0.places.isEmpty })
        let carved = try XCTUnwrap(regional.carvedOn)
        XCTAssertEqual(carved.count, 45)
        XCTAssertEqual(carved.sample.map(\.signum), ["G 1", "G 102"])
        XCTAssertEqual(carved.carvedSpellings?.first?.spelling, "stain")
        XCTAssertEqual(carved.carvedSpellings?.first?.count, 34)
    }

    func testSeveralInscriptionsPacks() throws {
        let (single, pgmcURL, nonURL, inscriptionsURL) = try Self.openDualPacks()
        let several = try Wurda(
            lexicons: [pgmcURL, nonURL],
            inscriptions: [inscriptionsURL],
            verify: .developmentOnly
        )
        XCTAssertEqual(try several.info(), try single.info())

        let none: [URL] = []
        XCTAssertNoThrow(try Wurda(lexicons: [pgmcURL], inscriptions: none))

        // The same collection twice is an error, so both packs did reach the engine.
        XCTAssertThrowsError(
            try Wurda(
                lexicons: [pgmcURL],
                inscriptions: [inscriptionsURL, inscriptionsURL],
                verify: .developmentOnly
            )
        )
    }

    func testWordsFromGotlandBesideOldNorse() throws {
        let ogtURL = try Self.packURL("gmq-ogt", envOverride: "WURDA_OLD_GUTNISH_PACK")
        let (_, pgmcURL, nonURL, inscriptionsURL) = try Self.openDualPacks()
        let wurda = try Wurda(
            lexicons: [pgmcURL, nonURL, ogtURL],
            inscriptions: inscriptionsURL,
            verify: .developmentOnly
        )

        guard case .found(let lamb) = try wurda.entry(EntryRequest(idOrLemma: "non/lamb-1")) else {
            return XCTFail("Expected .found for non/lamb-1")
        }
        let word = try XCTUnwrap(lamb.regional?.first?.words.first)
        XCTAssertEqual(word.entry.id, "gmq-ogt/lamb-1")
        XCTAssertEqual(word.senses.first?.glosses.first?.text, "sheep")

        guard case .found(let kexi) = try wurda.entry(EntryRequest(idOrLemma: "gmq-ogt/kexi-1")) else {
            return XCTFail("Expected .found for gmq-ogt/kexi-1")
        }
        XCTAssertEqual(kexi.textEvidence?.forms.first?.places, ["56:2"])

        guard case .found(let wulfaz) = try wurda.entry(EntryRequest(idOrLemma: "gem-pro/wulfaz-1")) else {
            return XCTFail("Expected .found for gem-pro/wulfaz-1")
        }
        XCTAssertNil(wulfaz.regional)
    }

    func testDualPackConcurrentCalls() async throws {
        let (wurda, _, _, _) = try Self.openDualPacks()
        try await withThrowingTaskGroup(of: Bool.self) { group in
            for i in 0..<24 {
                group.addTask {
                    switch i % 8 {
                    case 0:
                        return try wurda.search(SearchRequest(query: "wolf", language: "gem-pro", limit: 3)).hits.first?.entryId == "gem-pro/wulfaz-1"
                    case 1:
                        return try wurda.search(SearchRequest(query: "wolf", language: "non", limit: 10)).hits.contains(where: { $0.entryId == "non/ulfr-1" })
                    case 2:
                        return try wurda.paradigm("non/dagr-1").rows.contains(where: { $0.forms.contains(where: { $0.form == "degi" }) })
                    case 3:
                        return try wurda.paradigm("gem-pro/wulfaz-1").rows.contains(where: { $0.forms.contains(where: { $0.form == "wulfamaz" }) })
                    case 4:
                        return try wurda.write(WriteRequest(textOrId: "non/konungr-1")).variants?.count == 4
                    case 5:
                        return try wurda.read(ReadRequest(runes: "ᚴᚢᚾᚢᚴᛦ", pairing: "non.younger-futhark.long-branch")).transliteration == "kunukR"
                    case 6:
                        return try wurda.catalog().loadedLanguages.count == 2
                    default:
                        if case .found(let detail) = try wurda.entry(EntryRequest(idOrLemma: "non/ulfr-1", withRunes: true)) {
                            return (detail.crossLinks ?? []).contains(where: { $0.entryId == "gem-pro/wulfaz-1" })
                        }
                        return false
                    }
                }
            }
            for try await ok in group {
                XCTAssertTrue(ok)
            }
        }
    }

    func testMultiInscriptionsPacksOrderAndAttribution() throws {
        let lexURL = try Self.packURL("gem-pro")
        let rundataURL = try Self.packURL("proto-norse")
        let contURL = try Self.packURL("continental")

        let oldOnly = try Wurda(lexicon: lexURL, inscriptions: [rundataURL], verify: .signed)
        XCTAssertEqual(try oldOnly.inscriptions().inscriptions.count, 278)

        let newOnly = try Wurda(lexicon: lexURL, inscriptions: [contURL], verify: .signed)
        XCTAssertEqual(try newOnly.inscriptions().inscriptions.count, 155)
        let sg97 = try newOnly.inscription("SG-97")
        XCTAssertEqual(sg97.signum, "SG-97")
        XCTAssertTrue(sg97.source.database.lowercased().contains("runesdb"))
        XCTAssertFalse(sg97.source.database.lowercased().contains("rundata"))

        let bothFwd = try Wurda(lexicon: lexURL, inscriptions: [rundataURL, contURL], verify: .signed)
        let bothRev = try Wurda(lexicon: lexURL, inscriptions: [contURL, rundataURL], verify: .signed)
        XCTAssertEqual(try bothFwd.inscriptions().inscriptions.count, 433)
        XCTAssertEqual(try bothRev.inscriptions().inscriptions.count, 433)
        XCTAssertEqual(
            try bothFwd.inscriptions().inscriptions.map(\.id),
            try bothRev.inscriptions().inscriptions.map(\.id)
        )

        let kambazFwd = try bothFwd.attestations("kambaz")
        let kambazRev = try bothRev.attestations("kambaz")
        XCTAssertEqual(kambazFwd.attestations.map(\.inscriptionId), ["erofris-nl-4", "sg-36"])
        XCTAssertEqual(kambazFwd.attestations.map(\.inscriptionId), kambazRev.attestations.map(\.inscriptionId))
        XCTAssertTrue(kambazFwd.source.database.lowercased().contains("runesdb"))
        XCTAssertFalse(kambazFwd.source.database.lowercased().contains("rundata"))

        let harjaz = try bothFwd.attestations("harjaz")
        XCTAssertEqual(harjaz.attestations.map(\.inscriptionId), ["sg-134-c", "dr-207", "bo-kj73"])
        XCTAssertTrue(harjaz.attestations[0].source?.database.lowercased().contains("runesdb") == true)
        XCTAssertFalse(harjaz.attestations[0].source?.version.lowercased().contains("rundata") == true)
        for att in harjaz.attestations.dropFirst() {
            XCTAssertTrue(att.source?.version.lowercased().contains("rundata") == true)
            XCTAssertFalse(att.source?.database.lowercased().contains("runesdb") == true)
        }
    }

    func testOldNorseHeadwordAndTableFormRuneParityAllVariants() throws {
        let nonURL = try Self.packURL("non", envOverride: "WURDA_NON_PREVIEW_PACK")

        let wurda = try Wurda(lexicon: nonURL, verify: .developmentOnly)
        let variants = [
            "non.younger-futhark.long-branch",
            "non.younger-futhark.short-twig",
            "non.younger-futhark.staveless",
            "non.medieval-runes",
        ]
        for (entryId, lemma) in [("non/ulfr-1", "ulfr"), ("non/konungr-1", "konungr")] {
            let paradigm = try wurda.paradigm(entryId)
            guard let nomRow = paradigm.rows.first(where: { row in
                row.forms.contains(where: { $0.form == lemma })
            }), let nomForm = nomRow.forms.first(where: { $0.form == lemma }) else {
                XCTFail("Missing lemma form for \(entryId)")
                continue
            }
            for pairing in variants {
                let head = try wurda.write(WriteRequest(textOrId: entryId, pairing: pairing)).text
                let textInput = pairing == "non.medieval-runes" ? nomForm.form : (nomForm.runicText ?? nomForm.form)
                let byRunicText = try wurda.write(
                    WriteRequest(textOrId: textInput, pairing: pairing)
                ).text
                let bySlot = try wurda.write(
                    WriteRequest(textOrId: entryId, slot: nomRow.slot, pairing: pairing)
                ).text
                XCTAssertEqual(head, byRunicText, "\(entryId) \(pairing) text mismatch")
                XCTAssertEqual(head, bySlot, "\(entryId) \(pairing) slot mismatch")
            }
        }
    }

    func testAttestsPeriodFilterAndDualCounts() throws {
        let pgmcURL = try Self.packURL("gem-pro")
        let nonURL = try Self.oldNorsePackURL()
        let vikingURL = try Self.packURL("viking-age", envOverride: "WURDA_VIKING_AGE_PACK")
        let medievalURL = try Self.packURL("medieval", envOverride: "WURDA_MEDIEVAL_PACK")
        let gotlandURL = try Self.packURL("gotland-medieval", envOverride: "WURDA_GOTLAND_PACK")

        let wurdaNoGot = try Wurda(
            lexicons: [pgmcURL, nonURL],
            inscriptions: [vikingURL, medievalURL],
            verify: .developmentOnly
        )

        let allNoGot = try wurdaNoGot.attestations(AttestsRequest(idOrLemma: "non/steinn-1", language: "non", limit: 0))
        XCTAssertEqual(allNoGot.totalInscriptions, 952)
        XCTAssertEqual(allNoGot.vikingAgeInscriptions, 928)
        XCTAssertEqual(allNoGot.medievalInscriptions, 24)

        let wurda = try Wurda(
            lexicons: [pgmcURL, nonURL],
            inscriptions: [vikingURL, medievalURL, gotlandURL],
            verify: .developmentOnly
        )

        let all = try wurda.attestations(AttestsRequest(idOrLemma: "non/steinn-1", language: "non", limit: 0))
        XCTAssertEqual(all.totalInscriptions, 980)
        XCTAssertEqual(all.vikingAgeInscriptions, 928)
        XCTAssertEqual(all.medievalInscriptions, 52)

        let med = try wurda.attestations(AttestsRequest(idOrLemma: "non/steinn-1", language: "non", period: "medieval"))
        XCTAssertEqual(med.totalInscriptions, 52)
        XCTAssertEqual(med.vikingAgeInscriptions, 928)
        XCTAssertEqual(med.medievalInscriptions, 52)
        XCTAssertTrue(med.attestations.allSatisfy { $0.period == "medieval" })

        if case .found(let detail) = try wurda.entry(EntryRequest(idOrLemma: "non/steinn-1", withRunes: true)) {
            XCTAssertEqual(detail.carvedOn?.vikingAgeCount, 928)
            XCTAssertEqual(detail.carvedOn?.medievalCount, 52)
        } else {
            XCTFail("Expected non/steinn-1")
        }
    }

    // MARK: - Gothic

    private static func openGothicPack() throws -> Wurda {
        let dir = try packsDirectory()
        let entry = packEntry("got")
        let url = dir.appendingPathComponent(entry.file)
        guard FileManager.default.fileExists(atPath: url.path) else {
            let msg = "Required signed pack 'got' (\(entry.file)) not found at \(url.path). Run scripts/fetch-packs.sh first."
            XCTFail(msg)
            throw MissingPacksError(description: msg)
        }
        return try Wurda(lexicons: [url], verify: .signed)
    }

    func testCatalogPutsTheGothicAlphabetFirst() throws {
        let gothic = try XCTUnwrap(Self.openGothicPack().catalog().language("got"))
        XCTAssertEqual(gothic.name, "Gothic")
        XCTAssertTrue(gothic.hasLoadedPack)
        XCTAssertEqual(gothic.variants.map(\.pairingId), ["got.gothic", "got.elder-futhark"])
        XCTAssertEqual(gothic.defaultVariant?.scriptId, "gothic")
        XCTAssertEqual(gothic.variants.map(\.basis.kind), ["inscriptions", "convention"])
        XCTAssertNotNil(gothic.defaultVariant?.fontNote)
    }

    func testGothicEntryHasBothScripts() throws {
        let wurda = try Self.openGothicPack()
        guard case .found(let wulfs) = try wurda.entry(EntryRequest(idOrLemma: "got/wulfs-1", withRunes: true)) else {
            XCTFail("Expected .found for got/wulfs-1")
            return
        }
        let runes = try XCTUnwrap(wulfs.runes)
        XCTAssertEqual(runes.text, "𐍅𐌿𐌻𐍆𐍃")
        XCTAssertEqual(runes.variants?.map(\.text), ["𐍅𐌿𐌻𐍆𐍃", "ᚹᚢᛚᚠᛊ"])

        // Spans count letters of the Latin text, and each Gothic letter is outside the basic plane.
        let written = try wurda.write(WriteRequest(textOrId: "wulfs", pairing: "got.gothic"))
        XCTAssertEqual(written.glyphs.compactMap(\.char).joined(), written.text)
        XCTAssertEqual(written.glyphs.last?.inputSpan.start, 4)
        XCTAssertEqual(written.glyphs.last?.inputSpan.end, 5)

        let read = try wurda.read(ReadRequest(runes: "𐍅𐌿𐌻𐍆𐍃", pairing: "got.gothic"))
        XCTAssertEqual(read.transliteration, "wulfs")
    }

    func testGothicReleasedPackHasNoVerses() throws {
        let wurda = try Self.openGothicPack()
        let dags = try wurda.paradigm("got/dags-1")
        XCTAssertNil(dags.text)

        func form(_ slot: String) throws -> ParadigmForm {
            try XCTUnwrap(dags.rows.first(where: { $0.slot == slot })?.forms.first, slot)
        }
        let genitive = try form("Case=Gen|Number=Sing")
        XCTAssertEqual(genitive.form, "dagis")
        XCTAssertEqual(genitive.label.kind, .reconstructed)
        XCTAssertNil(genitive.inText)

        let hits = try wurda.search(SearchRequest(query: "wolf", language: "got", limit: 5))
        XCTAssertEqual(hits.hits.first?.entryId, "got/wulfs-1")
        let analysed = try wurda.analyse(AnalyseRequest(form: "dagis", language: "got"))
        XCTAssertNil(analysed.analyses.first?.inText)
    }

    // MARK: - Old English

    func testOldEnglishWithoutItsPack() throws {
        let wurda = try Self.openRealPacks()
        let oldEnglish = try XCTUnwrap(wurda.catalog().language("ang"))
        XCTAssertEqual(oldEnglish.name, "Old English")
        XCTAssertFalse(oldEnglish.hasLoadedPack)
        XCTAssertEqual(oldEnglish.variants.map(\.pairingId), ["ang.futhorc"])
        XCTAssertEqual(oldEnglish.defaultVariant?.scriptId, "anglo-frisian-futhorc")

        let written = try wurda.write(WriteRequest(textOrId: "cyning", pairing: "ang.futhorc"))
        XCTAssertEqual(written.text, "ᚳᚣᚾᛁᛝ")
        XCTAssertEqual(written.label.kind, .reconstructed)
        let read = try wurda.read(ReadRequest(runes: "ᚳᚣᚾᛁᛝ", pairing: "ang.futhorc"))
        XCTAssertEqual(read.transliteration, "cyniŋ")
    }

    func testOldEnglishWithItsPack() throws {
        let dir = try Self.packsDirectory()
        let entry = Self.packEntry("ang")
        let path = dir.appendingPathComponent(entry.file)
        guard FileManager.default.fileExists(atPath: path.path) else {
            let msg = "Required signed pack 'ang' (\(entry.file)) not found at \(path.path). Run scripts/fetch-packs.sh first."
            XCTFail(msg)
            throw MissingPacksError(description: msg)
        }
        let pgmc = Self.packEntry("gem-pro")
        let lexicon = dir.appendingPathComponent(pgmc.file)
        guard FileManager.default.fileExists(atPath: lexicon.path) else {
            let msg = "Required signed pack 'gem-pro' (\(pgmc.file)) not found at \(lexicon.path). Run scripts/fetch-packs.sh first."
            XCTFail(msg)
            throw MissingPacksError(description: msg)
        }
        let wurda = try Wurda(
            lexicons: [lexicon, path],
            verify: .signed
        )
        XCTAssertEqual(try wurda.catalog().loadedLanguages.map(\.code), ["gem-pro", "ang"])

        guard case .found(let cyning) = try wurda.entry(EntryRequest(idOrLemma: "ang/cyning-1", withRunes: true)) else {
            XCTFail("Expected .found for ang/cyning-1")
            return
        }
        XCTAssertEqual(cyning.label.kind, .attested)
        XCTAssertEqual(cyning.runes?.text, "ᚳᚣᚾᛁᛝ")
        XCTAssertTrue(cyning.otherSpellings?.contains("cyng") == true)
        XCTAssertTrue(cyning.senses.contains { $0.glosses.contains { $0.text.contains("king, ruler") } })

        let wulf = try wurda.paradigm("ang/wulf-1")
        let dative = wulf.rows.first { $0.slot == "Case=Dat|Number=Plur" }
        XCTAssertEqual(dative?.forms.map(\.form), ["wulfum"])

        guard case .found(let entry) = try wurda.entry(EntryRequest(idOrLemma: "ang/wulf-1")) else {
            XCTFail("Expected .found for ang/wulf-1")
            return
        }
        XCTAssertTrue(entry.etymology.links.contains { $0.targetId == "gem-pro/wulfaz-1" })

        let hits = try wurda.search(SearchRequest(query: "king", language: "ang", limit: 5)).hits
        XCTAssertTrue(hits.contains { $0.entryId == "ang/cyning-1" })
        XCTAssertTrue(hits.allSatisfy { $0.language == "ang" })

        // Beowulf 199, as quoted by Schipper (1910). The dictionary knows that "cwæð" is a verb.
        let verse = try wurda.metre(
            MetreRequest(language: "ang", metre: "germanic_long_line", text: "gōdne gegyrwan / cwæð hē gūðcyning")
        )
        XCTAssertEqual(verse.language, "ang")
        XCTAssertEqual(verse.metres.first?.verdict, .fits)
    }

    // MARK: - Old Norse Search Order and Spelling Variants

    func testHeadwordVariantMatchKindRoundTrip() throws {
        let json = #"{"kind":"headword_variant"}"#
        let decoded = try JSONDecoder().decode(SearchMatchKind.self, from: Data(json.utf8))
        XCTAssertEqual(decoded.kind, .headwordVariant)
        XCTAssertEqual(decoded.kind.rawValue, "headword_variant")
        let encoded = try JSONEncoder().encode(decoded)
        let roundTrip = try JSONDecoder().decode(SearchMatchKind.self, from: encoded)
        XCTAssertEqual(roundTrip.kind, .headwordVariant)

        let unknownJson = #"{"kind":"future_match_kind"}"#
        let unknown = try JSONDecoder().decode(SearchMatchKind.self, from: Data(unknownJson.utf8))
        XCTAssertEqual(unknown.kind, .unknown("future_match_kind"))
    }

    func testOldNorseSearchOrderAndSpellingVariants() throws {
        let nonURL = try Self.oldNorsePackURL()
        let ogtURL = try Self.packURL("gmq-ogt")
        let wurda = try Wurda(lexicons: [nonURL, ogtURL], verify: .signed)

        let king = try wurda.search(SearchRequest(query: "king", language: "non", limit: 5))
        XCTAssertEqual(king.hits.first?.lemma, "konungr")
        XCTAssertEqual(king.hits.first?.language, "non")

        let sword = try wurda.search(SearchRequest(query: "sword", language: "non", limit: 3))
        XCTAssertEqual(sword.hits.first?.lemma, "sverð")

        let die = try wurda.search(SearchRequest(query: "die", language: "non", limit: 3))
        XCTAssertEqual(die.hits.first?.lemma, "deyja")

        let ulikr = try wurda.search(SearchRequest(query: "ólíkr", language: "non", limit: 3, typos: false))
        XCTAssertEqual(ulikr.hits.first?.lemma, "úlíkr")
        XCTAssertEqual(ulikr.hits.first?.matched.kind, .headwordVariant)

        let lopt = try wurda.search(SearchRequest(query: "loft", language: "non", limit: 3, typos: false))
        XCTAssertEqual(lopt.hits.first?.lemma, "lopt")
        XCTAssertEqual(lopt.hits.first?.matched.kind, .headwordVariant)

        let doemi = try wurda.search(SearchRequest(query: "dœmi", language: "non", limit: 3, typos: false))
        XCTAssertEqual(doemi.hits.first?.lemma, "dǿmi")
        XCTAssertEqual(doemi.hits.first?.matched.kind, .headwordVariant)

        let doemiAscii = try wurda.search(SearchRequest(query: "doemi", language: "non", limit: 3, typos: false))
        XCTAssertEqual(doemiAscii.hits.first?.lemma, "dǿmi")
        XCTAssertEqual(doemiAscii.hits.first?.matched.kind, .headwordVariant)

        let obygd = try wurda.search(SearchRequest(query: "óbyggð", language: "non", limit: 3))
        XCTAssertEqual(obygd.hits.first?.lemma, "úbygð")
        XCTAssertEqual(obygd.hits.first?.matched.kind, .headwordTypo)
    }

    // MARK: - Rune-Lore

    func testRuneLorePacklessQueriesAndMissingPackNotice() throws {
        let wurda = try Wurda(packs: [], inscriptions: [], runeLore: nil)
        let res = try wurda.rune("fehu", script: "elder-futhark")
        XCTAssertFalse(res.packInstalled)
        XCTAssertNotNil(res.packMissingNotice)
        XCTAssertEqual(res.blocks.count, 1)
        XCTAssertEqual(res.blocks.first?.letterId, "elder.fehu")
        XCTAssertFalse(res.blocks[0].names.isEmpty)

        XCTAssertThrowsError(try wurda.poems()) { error in
            XCTAssertEqual((error as? WurdaError)?.code, .notAvailable)
        }
        XCTAssertThrowsError(try wurda.kennings("fe")) { error in
            XCTAssertEqual((error as? WurdaError)?.code, .notAvailable)
        }

        let scripts = try wurda.scripts()
        XCTAssertTrue(scripts.contains { $0.id == "elder-futhark" && !($0.letters.first?.names ?? []).isEmpty })
    }

    func testRuneLoreWithPackWhenConfigured() throws {
        let packURL = try Self.packURL("rune-lore", envOverride: "WURDA_RUNE_LORE_PACK")
        let data = try Data(contentsOf: packURL)
        let wurda = try Wurda(packs: [], inscriptions: [], runeLore: data)

        let info = try wurda.info()
        XCTAssertNotNil(info.runeLorePack)
        XCTAssertTrue(info.licences.contains { $0.contains("Nordic Animism") })

        let fehu = try wurda.rune("ᚠ")
        XCTAssertTrue(fehu.packInstalled)
        XCTAssertNil(fehu.packMissingNotice)
        XCTAssertTrue(fehu.blocks.contains { $0.letterId == "elder.fehu" })
        XCTAssertTrue(fehu.blocks.contains { $0.letterId == "yf-lb.fe" && !$0.kennings.isEmpty })

        let pertho = try wurda.rune("ᛈ", script: "elder-futhark")
        XCTAssertEqual(pertho.blocks.first?.meaning?.status, "disputed")

        let list = try wurda.poems()
        XCTAssertEqual(list.poems.count, 5)
        let swedish = try wurda.poem("swedish")
        XCTAssertEqual(swedish.poem?.id, "swedish")
        XCTAssertEqual(
            swedish.poem?.stanzas.first?.translations["en"]?.credit,
            "Nordic Animism (Rune Hjarnø Rasmussen)"
        )

        let k = try wurda.kennings("fé")
        XCTAssertEqual(k.items.map(\.normalised), ["frænda róg", "flæðar viti", "grafseiðs gata"])
    }

    func testRunesReasonDecodingOnEmptyInscriptionModels() throws {
        let summaryJSON = """
        {
          "id": "n-b459",
          "signum": "N B459",
          "find_place": { "place": null, "parish": null, "district": null, "province": null, "country": "NO", "region": null, "raw": null, "coords": null },
          "object_type_sv": null,
          "object_type_en": null,
          "dating": { "text": "medieval", "period": "medieval", "year_from": null, "year_to": null },
          "transliteration": "{BIOM^N}",
          "runes": null,
          "runes_reason": "contains_latin_letters",
          "attests_count": 0,
          "corpus": "medieval",
          "corpus_label": "Medieval"
        }
        """
        let summary = try JSONDecoder().decode(InscriptionSummary.self, from: Data(summaryJSON.utf8))
        XCTAssertNil(summary.runes)
        XCTAssertEqual(summary.runesReason, "contains_latin_letters")

        let legacySummaryJSON = summaryJSON.replacingOccurrences(of: "\n  \"runes_reason\": \"contains_latin_letters\",", with: "")
        let legacySummary = try JSONDecoder().decode(InscriptionSummary.self, from: Data(legacySummaryJSON.utf8))
        XCTAssertNil(legacySummary.runesReason)
    }

    func testFullRundataRunesWhenVikingPackConfigured() throws {
        let nonURL = try Self.oldNorsePackURL()
        let vikingURL = try Self.packURL("viking-age", envOverride: "WURDA_VIKING_PACK")
        let wurda = try Wurda(lexicons: [nonURL], inscriptions: [vikingURL], verify: .developmentOnly)

        let u19 = try wurda.inscription("u-19")
        XCTAssertEqual(
            u19.runes,
            "᛬ ᚠᚱᛂᚤᛋᛏᛁᚾ ᛬ ᚱᛂᛁᛋᛏᛁ ᛬ ᛋᛏᛂᛁᚾ ᛬ ᚦᛂᚾᛋᛅ ᛬ ᛂᚠᛏᛁᛦ ᛬ ᚼᛅᚦᛋᚴᛅ ᛬ ᚠᛅᚦᚢᚱ ᛋᛁᚾ ᛬"
        )
        XCTAssertNil(u19.runesReason)
        XCTAssertTrue(u19.runesNote?.contains("dotted runes") == true)

        let ir1 = try wurda.inscription("ir-1")
        XCTAssertEqual(ir1.runes, "ᛏᚬᛘᚾᛅᛚ ᛋᛂᛚᛋᚼᚬᚠᚬᚦ ᛅ ᛋᚬᛂᚱᚦ ᚦᛂᛏᛅ")

        let list = try wurda.inscriptions()
        let emptyRows = list.inscriptions.filter { $0.runes == nil }
        XCTAssertFalse(emptyRows.isEmpty)
        XCTAssertTrue(emptyRows.allSatisfy { $0.runesReason == "no_certain_runes" || $0.runesReason == "contains_latin_letters" })
    }

    func testBindrunesListWriteReadAndRefusal() throws {
        let wurda = try Self.openRealPacks()

        let ef = try wurda.bindrunes("elder-futhark")
        XCTAssertEqual(ef.script, "elder-futhark")
        XCTAssertEqual(ef.combinations.count, 29)
        XCTAssertEqual(ef.source.database, "Samnordisk runtextdatabas (Rundata)")
        XCTAssertEqual(ef.source.licence, "ODbL 1.0")

        let med = try wurda.bindrunes(BindrunesRequest(script: "medieval-runes"))
        XCTAssertEqual(med.script, "medieval-runes")
        XCTAssertEqual(med.combinations.count, 295)
        XCTAssertTrue(med.combinations.contains(where: { $0.runes == "ᛆᚱ" && $0.drawn }))

        XCTAssertThrowsError(try wurda.bindrunes("unknown-script")) { error in
            guard let wurdaError = error as? WurdaError else {
                XCTFail("Expected WurdaError, got \(error)")
                return
            }
            XCTAssertEqual(wurdaError.code, .unknownScript)
        }

        let written = try wurda.write(
            WriteRequest(
                textOrId: "Sigurðr ok Arnar",
                pairing: "non.medieval-runes",
                separator: .space,
                bindrunes: true
            )
        )
        XCTAssertEqual(written.text, "ᛌᛁᚵᚢᚱᚦᚱ ᚮ\u{200D}ᚴ ᛆ\u{200D}ᚱᚿᛆ\u{200D}ᚱ")
        XCTAssertEqual(written.label.kind, .reconstructed)

        let unsupported = ["non.younger-futhark.staveless", "ang.futhorc", "ofs.anglo-frisian-futhorc", "got.gothic"]
        for pairing in unsupported {
            XCTAssertThrowsError(
                try wurda.write(WriteRequest(textOrId: "a", pairing: pairing, bindrunes: true)),
                "Expected pairing \(pairing) to refuse bindrunes"
            ) { error in
                guard let wurdaError = error as? WurdaError else {
                    XCTFail("Expected WurdaError for \(pairing), got \(error)")
                    return
                }
                XCTAssertEqual(wurdaError.code, .invalidInput)
            }
        }

        let plainRead = try wurda.read(ReadRequest(runes: "ᛆᚱ", pairing: "non.medieval-runes"))
        let joinedRead = try wurda.read(ReadRequest(runes: "ᛆ\u{200D}ᚱ", pairing: "non.medieval-runes"))
        XCTAssertEqual(joinedRead.transliteration, plainRead.transliteration)

        let plainTranslit = try wurda.transliterate(TranslitRequest(text: "ᛆᚱ", script: "medieval-runes"))
        let joinedTranslit = try wurda.transliterate(TranslitRequest(text: "ᛆ\u{200D}ᚱ", script: "medieval-runes"))
        XCTAssertEqual(joinedTranslit.output, plainTranslit.output)
    }
}

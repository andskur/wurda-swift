import Foundation
import XCTest
@testable import Wurda

final class WurdaTests: XCTestCase {
    private struct MissingPacksError: Error, CustomStringConvertible {
        let description: String
    }

    private static func packsDirectory() throws -> URL {
        let env = ProcessInfo.processInfo.environment
        let isCI = env["CI"] == "true"
        let url: URL
        if let customPath = env["WURDA_PACKS_DIR"], !customPath.isEmpty {
            url = URL(fileURLWithPath: customPath, isDirectory: true)
        } else {
            let repoRoot = URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
            url = repoRoot.appendingPathComponent("Packs", isDirectory: true)
        }
        guard FileManager.default.fileExists(atPath: url.path) else {
            let msg = "Signed packs not found at \(url.path). Run scripts/fetch-packs.sh first."
            if isCI {
                XCTFail(msg)
                throw MissingPacksError(description: msg)
            }
            throw XCTSkip(msg)
        }
        return url
    }

    private static func openRealPacks() throws -> Wurda {
        let dir = try packsDirectory()
        let lexiconURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let inscriptionsURL = dir.appendingPathComponent("wurda-inscriptions-2026.12.20-1.wpk")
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
        let dir = try Self.packsDirectory()
        let lexiconURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let sigURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk.minisig")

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
        let env = ProcessInfo.processInfo.environment
        let requirePack = env["WURDA_REQUIRE_OLD_NORSE_PACK"] == "1"
        let url: URL
        if let customPath = env["WURDA_OLD_NORSE_PACK"], !customPath.isEmpty {
            url = URL(fileURLWithPath: customPath)
        } else {
            let repoRoot = URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .deletingLastPathComponent()
            url = repoRoot
                .appendingPathComponent("Packs", isDirectory: true)
                .appendingPathComponent("wurda-lexicon-non-2026.12.24-1.wpk")
        }
        guard FileManager.default.fileExists(atPath: url.path) else {
            let msg = "Old Norse preview pack not found at \(url.path). Set WURDA_OLD_NORSE_PACK to run dual-pack tests."
            if requirePack {
                XCTFail(msg)
                throw MissingPacksError(description: msg)
            }
            throw XCTSkip(msg)
        }
        return url
    }

    private static func openDualPacks() throws -> (Wurda, URL, URL, URL) {
        let dir = try packsDirectory()
        let pgmcURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let nonURL = try oldNorsePackURL()
        let inscriptionsURL = dir.appendingPathComponent("wurda-inscriptions-2026.12.20-1.wpk")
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

        let dir = try Self.packsDirectory()
        let lexiconURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let inscriptionsURL = dir.appendingPathComponent("wurda-inscriptions-2026.12.20-1.wpk")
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
        XCTAssertEqual(
            oldNorse.variants.map(\.pairingId),
            [
                "non.younger-futhark.long-branch",
                "non.younger-futhark.short-twig",
                "non.younger-futhark.staveless",
            ]
        )
        for variant in oldNorse.variants {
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
        let dir = try Self.packsDirectory()
        let pgmcURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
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
        let dir = try Self.packsDirectory()
        let pgmcURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let sigURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk.minisig")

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

    func testDualPackOpenAndReopenLater() throws {
        let dir = try Self.packsDirectory()
        let pgmcURL = dir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let nonURL = try Self.oldNorsePackURL()
        let inscriptionsURL = dir.appendingPathComponent("wurda-inscriptions-2026.12.20-1.wpk")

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
        XCTAssertEqual(variants.count, 3)

        let expected: [(pairingId: String, runes: String, translit: String)] = [
            ("non.younger-futhark.long-branch", "ᚴᚢᚾᚢᚴᛦ", "kunukR"),
            ("non.younger-futhark.short-twig", "ᚴᚢᚿᚢᚴᛧ", "kunukR"),
            ("non.younger-futhark.staveless", "ᚴᚢᚿᚢᚴᛦ", "kunukR"),
        ]

        for exp in expected {
            let v = try XCTUnwrap(variants.first(where: { $0.pairingId == exp.pairingId }))
            XCTAssertEqual(v.text, exp.runes)
            XCTAssertEqual(v.transliteration, exp.translit)
            XCTAssertTrue(v.text.hasSuffix("ᛦ") || v.text.hasSuffix("ᛧ"), "expected yr-rune suffix on \(v.text)")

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
                        return try wurda.write(WriteRequest(textOrId: "non/konungr-1")).variants?.count == 3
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
        let packsDir = URL(fileURLWithPath: ProcessInfo.processInfo.environment["WURDA_PACKS_DIR"] ?? "Packs")
        let lexURL = packsDir.appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let rundataURL = packsDir.appendingPathComponent("wurda-inscriptions-2026.12.20-1.wpk")
        let contURL = packsDir.appendingPathComponent("wurda-inscriptions-continental-2026.12.24-2.wpk")
        guard FileManager.default.fileExists(atPath: lexURL.path),
              FileManager.default.fileExists(atPath: rundataURL.path),
              FileManager.default.fileExists(atPath: contURL.path) else {
            throw XCTSkip("Signed multi-corpus packs not found in \(packsDir.path)")
        }

        let oldOnly = try Wurda(lexicon: lexURL, inscriptions: [rundataURL], verify: .signed)
        XCTAssertEqual(try oldOnly.inscriptions().inscriptions.count, 278)

        let newOnly = try Wurda(lexicon: lexURL, inscriptions: [contURL], verify: .signed)
        XCTAssertEqual(try newOnly.inscriptions().inscriptions.count, 151)
        let sg97 = try newOnly.inscription("SG-97")
        XCTAssertEqual(sg97.signum, "SG-97")
        XCTAssertTrue(sg97.source.database.lowercased().contains("runesdb"))
        XCTAssertFalse(sg97.source.database.lowercased().contains("rundata"))

        let bothFwd = try Wurda(lexicon: lexURL, inscriptions: [rundataURL, contURL], verify: .signed)
        let bothRev = try Wurda(lexicon: lexURL, inscriptions: [contURL, rundataURL], verify: .signed)
        XCTAssertEqual(try bothFwd.inscriptions().inscriptions.count, 429)
        XCTAssertEqual(try bothRev.inscriptions().inscriptions.count, 429)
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
        XCTAssertFalse(harjaz.attestations.isEmpty)
        XCTAssertTrue(harjaz.source.version.lowercased().contains("rundata"))
        XCTAssertFalse(harjaz.source.database.lowercased().contains("runesdb"))
    }

    // MARK: - Gothic

    /// The small pack that `wasm/tests/build-gothic-fixture.mjs` in wurda builds.
    private static func openGothicFixture() throws -> Wurda {
        let env = ProcessInfo.processInfo.environment
        guard let path = env["WURDA_GOTHIC_FIXTURE_PACK"], !path.isEmpty else {
            let msg = "Set WURDA_GOTHIC_FIXTURE_PACK to the built Gothic fixture .wpk path."
            if env["CI"] == "true" {
                XCTFail(msg)
                throw MissingPacksError(description: msg)
            }
            throw XCTSkip(msg)
        }
        return try Wurda(packs: [Data(contentsOf: URL(fileURLWithPath: path))])
    }

    func testCatalogPutsTheGothicAlphabetFirst() throws {
        let gothic = try XCTUnwrap(Self.openGothicFixture().catalog().language("got"))
        XCTAssertEqual(gothic.name, "Gothic")
        XCTAssertTrue(gothic.hasLoadedPack)
        XCTAssertEqual(gothic.variants.map(\.pairingId), ["got.gothic", "got.elder-futhark"])
        XCTAssertEqual(gothic.defaultVariant?.scriptId, "gothic")
        XCTAssertEqual(gothic.variants.map(\.basis.kind), ["inscriptions", "convention"])
        XCTAssertNotNil(gothic.defaultVariant?.fontNote)
    }

    func testGothicEntryHasBothScripts() throws {
        let wurda = try Self.openGothicFixture()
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

    func testGothicFormsCarryTheirVerse() throws {
        let wurda = try Self.openGothicFixture()
        let dags = try wurda.paradigm("got/dags-1")
        XCTAssertEqual(dags.text?.name, "Gothic Bible")
        XCTAssertEqual(dags.text?.url, "https://www.wulfila.be/gothic/")

        func form(_ slot: String) throws -> ParadigmForm {
            try XCTUnwrap(dags.rows.first(where: { $0.slot == slot })?.forms.first, slot)
        }
        let genitive = try form("Case=Gen|Number=Sing")
        XCTAssertEqual(genitive.form, "dagis")
        XCTAssertEqual(genitive.label.kind, .attested)
        XCTAssertEqual(genitive.inText?.verses, ["John 11:9"])
        XCTAssertEqual(genitive.inText?.fit, .exact)

        // One spelling for several cells: attested, but the text does not tell the cells apart.
        XCTAssertEqual(try form("Case=Acc|Number=Sing").inText?.fit, .severalCells)

        let hits = try wurda.search(SearchRequest(query: "wolf", language: "got", limit: 5))
        XCTAssertEqual(hits.hits.first?.entryId, "got/wulfs-1")
        let analysed = try wurda.analyse(AnalyseRequest(form: "dagis", language: "got"))
        XCTAssertEqual(analysed.analyses.first?.inText?.verses, ["John 11:9"])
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
        guard let path = ProcessInfo.processInfo.environment["WURDA_OLD_ENGLISH_PACK"], !path.isEmpty else {
            throw XCTSkip("Set WURDA_OLD_ENGLISH_PACK to a wurda-lexicon-ang .wpk path.")
        }
        let lexicon = try Self.packsDirectory()
            .appendingPathComponent("wurda-lexicon-gem-pro-2026.10.01-3.wpk")
        let wurda = try Wurda(
            lexicons: [lexicon, URL(fileURLWithPath: path)],
            verify: .developmentOnly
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
}

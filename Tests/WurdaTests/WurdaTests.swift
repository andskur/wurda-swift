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
}

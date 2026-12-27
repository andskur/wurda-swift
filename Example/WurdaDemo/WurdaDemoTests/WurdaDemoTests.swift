import Darwin
import Foundation
import XCTest
@testable import Wurda

final class WurdaDemoTests: XCTestCase {
    private func bundledPackURLs() throws -> (pgmc: URL, inscriptions: URL?, oldNorse: URL?) {
        guard let pgmcURL = Bundle.main.url(
            forResource: "wurda-lexicon-gem-pro-2026.10.01-3",
            withExtension: "wpk"
        ) else {
            throw XCTSkip("Lexicon pack missing from app bundle; run scripts/fetch-packs.sh first.")
        }
        let inscriptionsURL = Bundle.main.url(
            forResource: "wurda-inscriptions-2026.12.20-1",
            withExtension: "wpk"
        )
        #if DEBUG
        let oldNorseURL = Bundle.main.url(
            forResource: "wurda-lexicon-non-2026.12.25-4",
            withExtension: "wpk"
        )
        #else
        let oldNorseURL: URL? = nil
        #endif
        return (pgmcURL, inscriptionsURL, oldNorseURL)
    }

    private func openBundledWurda() throws -> Wurda {
        let urls = try bundledPackURLs()
        return try Wurda(lexicon: urls.pgmc, inscriptions: urls.inscriptions, verify: .signed)
    }

    func testBundledSearchWriteAndForms() throws {
        let wurda = try openBundledWurda()
        let info = try wurda.info()
        // Confirms Xcode linked the pinned XCFramework rather than an older release.
        XCTAssertEqual(info.alphabetRulePackVersion, "2026.12.12")

        let hits = try wurda.search(SearchRequest(query: "wolf", language: "gem-pro", mode: .auto, limit: 3, typos: true))
        XCTAssertEqual(hits.hits.count, 3)
        XCTAssertEqual(hits.hits[0].entryId, "gem-pro/wulfaz-1")
        XCTAssertEqual(hits.hits[0].lemma, "wulfaz")

        let written = try wurda.write(WriteRequest(textOrId: "wulfaz"))
        XCTAssertEqual(written.text, "ᚹᚢᛚᚠᚨᛉ")
        XCTAssertEqual(written.glyphs.first?.letter, "elder.wunjo")

        let paradigm = try wurda.paradigm("gem-pro/wulfaz-1")
        let datPl = paradigm.rows.first(where: { $0.slot == "Case=Dat|Number=Plur" })?.forms.map(\.form) ?? []
        XCTAssertEqual(datPl, ["wulfamaz"])

        let name = try wurda.buildName(NameRequest(first: "hlewaz", second: "gastiz"))
        XCTAssertEqual(name.name, "Hlewagastiz")
        XCTAssertEqual(name.carvedRunes, "ᚺᛚᛖᚹᚨᚷᚨᛊᛏᛁᛉ")
        XCTAssertEqual(name.label, .attested)
    }

    func testCatalogListsLanguagesAndVariants() throws {
        let wurda = try openBundledWurda()
        let catalog = try wurda.catalog()
        XCTAssertEqual(Set(catalog.languages.map(\.code)), ["gem-pro", "non", "got", "ang", "ofs"])

        let oldNorse = try XCTUnwrap(catalog.language("non"))
        XCTAssertEqual(oldNorse.defaultVariant?.pairingId, "non.younger-futhark.long-branch")
        XCTAssertEqual(oldNorse.variants.count, 4)
        let staveless = try XCTUnwrap(catalog.variant(pairingId: "non.younger-futhark.staveless"))
        XCTAssertTrue(staveless.requiresSpecialFont)
        XCTAssertTrue(staveless.fontNote?.contains("BabelStone Runic Staveless") == true)
    }

    #if DEBUG
    func testDebugOldNorseDualPackFlows() throws {
        let urls = try bundledPackURLs()
        guard let oldNorseURL = urls.oldNorse else {
            throw XCTSkip("Old Norse preview pack not present in Debug bundle.")
        }

        let wurda = try Wurda(
            lexicons: [urls.pgmc, oldNorseURL],
            inscriptions: urls.inscriptions,
            verify: .developmentOnly
        )
        XCTAssertEqual(try wurda.catalog().loadedLanguages.map(\.code), ["gem-pro", "non"])

        let wolfHits = try wurda.search(SearchRequest(query: "wolf", language: "non", limit: 10))
        XCTAssertTrue(wolfHits.hits.contains(where: { $0.entryId == "non/ulfr-1" }))
        let swordHits = try wurda.search(SearchRequest(query: "sword", language: "non", limit: 10))
        XCTAssertTrue(swordHits.hits.contains(where: { $0.entryId == "non/sverd-1" }))

        guard case .found(let ulfr) = try wurda.entry(EntryRequest(idOrLemma: "non/ulfr-1", withRunes: true)) else {
            XCTFail("Expected non/ulfr-1")
            return
        }
        XCTAssertTrue((ulfr.crossLinks ?? []).contains(where: { $0.entryId == "gem-pro/wulfaz-1" }))

        guard case .found(let wulfaz) = try wurda.entry(EntryRequest(idOrLemma: "gem-pro/wulfaz-1", withRunes: true)) else {
            XCTFail("Expected gem-pro/wulfaz-1")
            return
        }
        XCTAssertTrue((wulfaz.crossLinks ?? []).contains(where: { $0.entryId == "non/ulfr-1" }))

        let dagr = try wurda.paradigm("non/dagr-1")
        XCTAssertTrue(dagr.rows.contains(where: { $0.forms.contains(where: { $0.form == "degi" }) }))
        let kona = try wurda.paradigm("non/kona-1")
        XCTAssertTrue(kona.rows.contains(where: { $0.forms.contains(where: { $0.form == "kvenna" }) }))
        let bera = try wurda.paradigm("non/bera-2")
        XCTAssertTrue(bera.rows.contains(where: { $0.slot.contains("Voice=Mid") && $0.forms.contains(where: { $0.form == "berask" }) }))

        let konungr = try wurda.write(WriteRequest(textOrId: "non/konungr-1"))
        XCTAssertEqual(konungr.variants?.count, 4)
    }
    #endif

    func testMeasureOpenTimeAndMemory() throws {
        guard ProcessInfo.processInfo.environment["WURDA_BENCH"] == "1" else {
            throw XCTSkip("Set WURDA_BENCH=1 to measure pack open time and memory footprint.")
        }
        let urls = try bundledPackURLs()
        guard let oldNorseURL = urls.oldNorse else {
            throw XCTSkip("Old Norse preview pack required for 1-pack vs 2-pack benchmark.")
        }

        let clock = ContinuousClock()

        func ms(_ duration: Duration) -> Double {
            let comps = duration.components
            return Double(comps.seconds) * 1000.0 + Double(comps.attoseconds) / 1e15
        }
        func mb(_ bytes: UInt64) -> Double {
            Double(bytes) / (1024.0 * 1024.0)
        }

        // Measure 1-pack (signed Proto-Germanic + inscriptions) across 5 runs for median open time.
        var onePackTimes: [Double] = []
        var onePackBase: UInt64 = 0
        var onePackAfter: UInt64 = 0
        var onePackCount = 0
        for i in 0..<5 {
            var instance: Wurda?
            let before = Self.physicalFootprintBytes()
            let tStart = clock.now
            instance = try Wurda(lexicon: urls.pgmc, inscriptions: urls.inscriptions, verify: .signed)
            let elapsed = ms(clock.now - tStart)
            let after = Self.physicalFootprintBytes()
            if i == 0 {
                onePackBase = before
                onePackAfter = after
                onePackCount = try instance!.info().packs.count
            }
            onePackTimes.append(elapsed)
            instance = nil
        }

        // Measure 2-pack (signed Proto-Germanic + unsigned Old Norse preview + inscriptions) across 5 runs.
        var twoPackTimes: [Double] = []
        var twoPackBase: UInt64 = 0
        var twoPackAfter: UInt64 = 0
        var twoPackCount = 0
        for i in 0..<5 {
            var instance: Wurda?
            let before = Self.physicalFootprintBytes()
            let tStart = clock.now
            instance = try Wurda(
                lexicons: [urls.pgmc, oldNorseURL],
                inscriptions: urls.inscriptions,
                verify: .developmentOnly
            )
            let elapsed = ms(clock.now - tStart)
            let after = Self.physicalFootprintBytes()
            if i == 0 {
                twoPackBase = before
                twoPackAfter = after
                twoPackCount = try instance!.info().packs.count
            }
            twoPackTimes.append(elapsed)
            instance = nil
        }

        let oneSorted = onePackTimes.sorted()
        let twoSorted = twoPackTimes.sorted()
        print(String(
            format: "WURDA_BENCH one_pack(%d): first=%.2fms median=%.2fms base=%.2fMiB after=%.2fMiB delta=%.2fMiB",
            onePackCount, onePackTimes[0], oneSorted[oneSorted.count / 2],
            mb(onePackBase), mb(onePackAfter),
            mb(onePackAfter > onePackBase ? onePackAfter - onePackBase : 0)
        ))
        print(String(
            format: "WURDA_BENCH two_pack(%d): first=%.2fms median=%.2fms base=%.2fMiB after=%.2fMiB delta=%.2fMiB",
            twoPackCount, twoPackTimes[0], twoSorted[twoSorted.count / 2],
            mb(twoPackBase), mb(twoPackAfter),
            mb(twoPackAfter > twoPackBase ? twoPackAfter - twoPackBase : 0)
        ))
    }

    private static func physicalFootprintBytes() -> UInt64 {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPtr in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), intPtr, &count)
            }
        }
        guard kerr == KERN_SUCCESS else { return 0 }
        return info.phys_footprint
    }
}

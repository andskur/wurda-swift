import Foundation
import XCTest
@testable import Wurda

final class WurdaDemoTests: XCTestCase {
    private func openBundledWurda() throws -> Wurda {
        guard let lexiconURL = Bundle.main.url(
            forResource: "wurda-lexicon-gem-pro-2026.10.01-3",
            withExtension: "wpk"
        ) else {
            throw XCTSkip("Lexicon pack missing from app bundle; run scripts/fetch-packs.sh first.")
        }
        let inscriptionsURL = Bundle.main.url(
            forResource: "wurda-inscriptions-2026.12.20-1",
            withExtension: "wpk"
        )
        return try Wurda(lexicon: lexiconURL, inscriptions: inscriptionsURL, verify: .signed)
    }

    func testBundledSearchWriteAndForms() throws {
        let wurda = try openBundledWurda()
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
}

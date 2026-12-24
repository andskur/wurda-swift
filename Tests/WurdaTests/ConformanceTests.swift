import Foundation
import XCTest
@testable import Wurda

final class ConformanceTests: XCTestCase {
    private static let decoder = JSONDecoder()
    private static let encoder: JSONEncoder = {
        let enc = JSONEncoder()
        enc.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return enc
    }()

    func testConformanceVectorsByteForByteAndRoundTrip() throws {
        let env = ProcessInfo.processInfo.environment
        let isCI = env["CI"] == "true"
        guard let vectorsDirPath = env["WURDA_VECTORS_DIR"], !vectorsDirPath.isEmpty else {
            let msg = "Set WURDA_VECTORS_DIR to wurda/tests/vectors to run the conformance suite."
            if isCI { XCTFail(msg); return }
            throw XCTSkip(msg)
        }
        guard let fixturePackPath = env["WURDA_FIXTURE_PACK"], !fixturePackPath.isEmpty else {
            let msg = "Set WURDA_FIXTURE_PACK to the built fixture lexicon .wpk path."
            if isCI { XCTFail(msg); return }
            throw XCTSkip(msg)
        }

        let vectorsDir = URL(fileURLWithPath: vectorsDirPath, isDirectory: true)
        let fixtureData = try Data(contentsOf: URL(fileURLWithPath: fixturePackPath))
        let sdkWurda = try Wurda(packs: [fixtureData])
        let packlessWurda = try Wurda(packs: [])

        let suites: [(file: String, instance: Wurda)] = [
            ("sdk.json", sdkWurda),
            ("alphabet.json", packlessWurda),
            ("morphology.json", packlessWurda),
        ]

        var totalCases = 0
        for (fileName, instance) in suites {
            let fileURL = vectorsDir.appendingPathComponent(fileName)
            let rawData = try Data(contentsOf: fileURL)
            let vectorFile = try Self.decoder.decode(VectorFile.self, from: rawData)

            for testCase in vectorFile.cases {
                totalCases += 1
                let requestData = try Self.encoder.encode(testCase.request)
                let requestJSON = String(decoding: requestData, as: UTF8.self)
                let envelopeRaw = instance.json(testCase.op, requestJSON)
                let envelopeObj = try XCTUnwrap(
                    try JSONSerialization.jsonObject(with: Data(envelopeRaw.utf8)) as? [String: Any],
                    "\(fileName) \(testCase.id): envelope must be JSON object"
                )

                let ok = try XCTUnwrap(envelopeObj["ok"] as? Bool, "\(fileName) \(testCase.id): missing ok")
                var actualResponseDict: [String: Any] = ["ok": ok]
                if ok {
                    actualResponseDict["result"] = envelopeObj["result"]
                } else {
                    actualResponseDict["error"] = envelopeObj["error"]
                }

                let actualCanonical = try Self.canonicalJSONString(actualResponseDict)
                let expectedCanonical = try Self.canonicalJSONString(
                    try JSONSerialization.jsonObject(with: Self.encoder.encode(testCase.response))
                )
                XCTAssertEqual(
                    actualCanonical,
                    expectedCanonical,
                    "\(fileName) case '\(testCase.id)' (op: \(testCase.op)) byte mismatch"
                )

                // Decode into Swift model types, encode back, and compare JSON values.
                if ok {
                    let resultObj = try XCTUnwrap(envelopeObj["result"])
                    let resultData = try JSONSerialization.data(withJSONObject: resultObj, options: [.sortedKeys, .withoutEscapingSlashes])
                    let roundTrippedData = try Self.roundTripResult(op: testCase.op, data: resultData)
                    let rtCanonical = try Self.canonicalJSONString(try JSONSerialization.jsonObject(with: roundTrippedData))
                    let origCanonical = try Self.canonicalJSONString(resultObj)
                    XCTAssertEqual(
                        rtCanonical,
                        origCanonical,
                        "\(fileName) case '\(testCase.id)' (op: \(testCase.op)) Swift Codable round-trip mismatch"
                    )
                } else {
                    let errorObj = try XCTUnwrap(envelopeObj["error"])
                    let errorData = try JSONSerialization.data(withJSONObject: errorObj, options: [.sortedKeys, .withoutEscapingSlashes])
                    let decodedErr = try Self.decoder.decode(WurdaError.self, from: errorData)
                    let reencodedErr = try Self.encoder.encode(decodedErr)
                    let rtCanonical = try Self.canonicalJSONString(try JSONSerialization.jsonObject(with: reencodedErr))
                    let origCanonical = try Self.canonicalJSONString(errorObj)
                    XCTAssertEqual(
                        rtCanonical,
                        origCanonical,
                        "\(fileName) case '\(testCase.id)' error round-trip mismatch"
                    )
                }
            }
        }

        print("Conformance passed: \(totalCases) case(s) across \(suites.count) suites (byte-for-byte + Codable round-trip).")
        XCTAssertGreaterThan(totalCases, 0)
    }

    private static func roundTripResult(op: String, data: Data) throws -> Data {
        func rt<T: Codable>(_ type: T.Type) throws -> Data {
            let decoded = try decoder.decode(type, from: data)
            return try encoder.encode(decoded)
        }
        switch op {
        case "search": return try rt(SearchResult.self)
        case "entry": return try rt(EntryResult.self)
        case "etymology": return try rt(EtymologyResult.self)
        case "paradigm", "forms": return try rt(ParadigmResult.self)
        case "analyse": return try rt(AnalyseResult.self)
        case "alliterate": return try rt(AlliterateResult.self)
        case "rhyme": return try rt(RhymeResult.self)
        case "write", "alphabet.write": return try rt(WriteResult.self)
        case "read", "alphabet.read": return try rt(ReadResult.self)
        case "transliterate", "translit", "alphabet.transliterate": return try rt(TranslitResult.self)
        case "scripts": return try rt([ScriptSummary].self)
        case "pairings": return try rt([PairingSummary].self)
        case "profiles": return try rt(ProfilesResult.self)
        case "info": return try rt(InfoResult.self)
        case "attests", "attestations": return try rt(AttestsResult.self)
        case "inscription": return try rt(InscriptionResult.self)
        case "inscriptions": return try rt(InscriptionsListResult.self)
        case "name", "build_name": return try rt(NameResult.self)
        case "name_elements": return try rt(NameElementsResult.self)
        case "compare": return try rt(CompareResult.self)
        case "descendants": return try rt(DescendantsResult.self)
        case "language_names": return try rt(LanguageNamesResult.self)
        case "metre": return try rt(MetreResult.self)
        case "metres": return try rt(MetreListResult.self)
        case "morphology.classes": return try rt(JSONValue.self)
        case "morphology.generate": return try rt(JSONValue.self)
        case "morphology.analyse": return try rt(JSONValue.self)
        case "morphology.compound_name": return try rt(JSONValue.self)
        default:
            return try rt(JSONValue.self)
        }
    }

    private static func canonicalJSONString(_ object: Any) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .withoutEscapingSlashes])
        return String(decoding: data, as: UTF8.self)
    }
}

private struct VectorFile: Decodable {
    let vectorFormat: Int
    let suite: String
    let wurda: String
    let cases: [VectorCase]

    enum CodingKeys: String, CodingKey {
        case vectorFormat = "vector_format"
        case suite
        case wurda
        case cases
    }
}

private struct VectorCase: Decodable {
    let id: String
    let op: String
    let request: JSONValue
    let response: JSONValue
}

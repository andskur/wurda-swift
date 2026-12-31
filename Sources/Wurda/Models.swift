// GENERATED FILE - DO NOT EDIT.
// Run `node scripts/generate-models.mjs` after updating schemas/cli/*.schema.json.

import Foundation

/// Arbitrary JSON value used for forward-compatible union fallbacks and untyped payloads.
public enum JSONValue: Codable, Sendable, Equatable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case array([JSONValue])
    case object([String: JSONValue])
    case null

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Int.self) {
            self = .int(value)
        } else if let value = try? container.decode(Double.self) {
            self = .double(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
        } else if let value = try? container.decode([String: JSONValue].self) {
            self = .object(value)
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported JSON value")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value): try container.encode(value)
        case .int(let value): try container.encode(value)
        case .double(let value): try container.encode(value)
        case .bool(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        case .null: try container.encodeNil()
        }
    }
}

public enum LabelInscription: Codable, Sendable, Equatable {
    case id(String)
    case ref(InscriptionRef)

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let raw = try? container.decode(String.self) {
            self = .id(raw)
        } else {
            self = .ref(try container.decode(InscriptionRef.self))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .id(let raw):
            try container.encode(raw)
        case .ref(let ref):
            try container.encode(ref)
        }
    }
}

// MARK: - Envelope and Response Models

public enum ErrorCode: Codable, Sendable, Equatable, Hashable {
    case invalidInput
    case inputTooLong
    case notFound
    case retired
    case unknownLanguage
    case unknownPairing
    case unknownScript
    case unmappedInput
    case unmappedSound
    case unknownCharacter
    case lemmaClassMismatch
    case missingStems
    case pack
    case rulePack
    case tablePack
    case duplicateLanguage
    case notAvailable
    case signature
    case manifest
    case incompatible
    case packHash
    case buildFailed
    case validationFailed
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .invalidInput: return "invalid_input"
        case .inputTooLong: return "input_too_long"
        case .notFound: return "not_found"
        case .retired: return "retired"
        case .unknownLanguage: return "unknown_language"
        case .unknownPairing: return "unknown_pairing"
        case .unknownScript: return "unknown_script"
        case .unmappedInput: return "unmapped_input"
        case .unmappedSound: return "unmapped_sound"
        case .unknownCharacter: return "unknown_character"
        case .lemmaClassMismatch: return "lemma_class_mismatch"
        case .missingStems: return "missing_stems"
        case .pack: return "pack"
        case .rulePack: return "rule_pack"
        case .tablePack: return "table_pack"
        case .duplicateLanguage: return "duplicate_language"
        case .notAvailable: return "not_available"
        case .signature: return "signature"
        case .manifest: return "manifest"
        case .incompatible: return "incompatible"
        case .packHash: return "pack_hash"
        case .buildFailed: return "build_failed"
        case .validationFailed: return "validation_failed"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "invalid_input": self = .invalidInput
        case "input_too_long": self = .inputTooLong
        case "not_found": self = .notFound
        case "retired": self = .retired
        case "unknown_language": self = .unknownLanguage
        case "unknown_pairing": self = .unknownPairing
        case "unknown_script": self = .unknownScript
        case "unmapped_input": self = .unmappedInput
        case "unmapped_sound": self = .unmappedSound
        case "unknown_character": self = .unknownCharacter
        case "lemma_class_mismatch": self = .lemmaClassMismatch
        case "missing_stems": self = .missingStems
        case "pack": self = .pack
        case "rule_pack": self = .rulePack
        case "table_pack": self = .tablePack
        case "duplicate_language": self = .duplicateLanguage
        case "not_available": self = .notAvailable
        case "signature": self = .signature
        case "manifest": self = .manifest
        case "incompatible": self = .incompatible
        case "pack_hash": self = .packHash
        case "build_failed": self = .buildFailed
        case "validation_failed": self = .validationFailed
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct Span: Codable, Sendable, Equatable {
    public let start: Int
    public let end: Int

    public init(start: Int, end: Int) {
        self.start = start
        self.end = end
    }

    public enum CodingKeys: String, CodingKey {
        case start
        case end
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.start = try container.decode(Int.self, forKey: .start)
        self.end = try container.decode(Int.self, forKey: .end)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(start, forKey: .start)
        try container.encode(end, forKey: .end)
    }
}

public struct ErrorDetails: Codable, Sendable, Equatable {
    public let packCode: String?
    public let field: String?
    public let limit: Int?
    public let id: String?
    public let character: String?
    public let sound: String?
    public let profile: String?
    public let span: Span?
    public let candidates: [String]?
    public let detail: String?

    public init(
        packCode: String?,
        field: String?,
        limit: Int?,
        id: String?,
        character: String?,
        sound: String?,
        profile: String?,
        span: Span?,
        candidates: [String]?,
        detail: String?
    ) {
        self.packCode = packCode
        self.field = field
        self.limit = limit
        self.id = id
        self.character = character
        self.sound = sound
        self.profile = profile
        self.span = span
        self.candidates = candidates
        self.detail = detail
    }

    public enum CodingKeys: String, CodingKey {
        case packCode = "pack_code"
        case field
        case limit
        case id
        case character
        case sound
        case profile
        case span
        case candidates
        case detail
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.packCode = try container.decodeIfPresent(String.self, forKey: .packCode)
        self.field = try container.decodeIfPresent(String.self, forKey: .field)
        self.limit = try container.decodeIfPresent(Int.self, forKey: .limit)
        self.id = try container.decodeIfPresent(String.self, forKey: .id)
        self.character = try container.decodeIfPresent(String.self, forKey: .character)
        self.sound = try container.decodeIfPresent(String.self, forKey: .sound)
        self.profile = try container.decodeIfPresent(String.self, forKey: .profile)
        self.span = try container.decodeIfPresent(Span.self, forKey: .span)
        self.candidates = try container.decodeIfPresent([String].self, forKey: .candidates)
        self.detail = try container.decodeIfPresent(String.self, forKey: .detail)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(packCode, forKey: .packCode)
        try container.encode(field, forKey: .field)
        try container.encode(limit, forKey: .limit)
        try container.encode(id, forKey: .id)
        try container.encode(character, forKey: .character)
        try container.encode(sound, forKey: .sound)
        try container.encode(profile, forKey: .profile)
        try container.encode(span, forKey: .span)
        try container.encode(candidates, forKey: .candidates)
        try container.encode(detail, forKey: .detail)
    }
}

public struct WurdaError: Error, Codable, Sendable, Equatable {
    public let code: ErrorCode
    public let message: String
    public let details: ErrorDetails

    public init(
        code: ErrorCode,
        message: String,
        details: ErrorDetails
    ) {
        self.code = code
        self.message = message
        self.details = details
    }

    public enum CodingKeys: String, CodingKey {
        case code
        case message
        case details
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.code = try container.decode(ErrorCode.self, forKey: .code)
        self.message = try container.decode(String.self, forKey: .message)
        self.details = try container.decode(ErrorDetails.self, forKey: .details)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(code, forKey: .code)
        try container.encode(message, forKey: .message)
        try container.encode(details, forKey: .details)
    }
}

public struct InscriptionRef: Codable, Sendable, Equatable {
    public let id: String
    public let readingId: String?

    public init(id: String, readingId: String?) {
        self.id = id
        self.readingId = readingId
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case readingId = "reading_id"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.readingId = try container.decodeIfPresent(String.self, forKey: .readingId)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(readingId, forKey: .readingId)
    }
}

public enum LabelKind: Codable, Sendable, Equatable, Hashable {
    case reconstructed
    case attested
    case mixed
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .reconstructed: return "reconstructed"
        case .attested: return "attested"
        case .mixed: return "mixed"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "reconstructed": self = .reconstructed
        case "attested": self = .attested
        case "mixed": self = .mixed
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct Label: Codable, Sendable, Equatable {
    public let kind: LabelKind
    public let inscriptions: [LabelInscription]
    public let checkedAgainst: String?
    public let dictionarySources: [String]?

    public init(
        kind: LabelKind,
        inscriptions: [LabelInscription],
        checkedAgainst: String?,
        dictionarySources: [String]? = nil
    ) {
        self.kind = kind
        self.inscriptions = inscriptions
        self.checkedAgainst = checkedAgainst
        self.dictionarySources = dictionarySources
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case inscriptions
        case checkedAgainst = "checked_against"
        case dictionarySources = "dictionary_sources"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(LabelKind.self, forKey: .kind)
        self.inscriptions = try container.decode([LabelInscription].self, forKey: .inscriptions)
        self.checkedAgainst = try container.decodeIfPresent(String.self, forKey: .checkedAgainst)
        self.dictionarySources = try container.decodeIfPresent([String].self, forKey: .dictionarySources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(inscriptions, forKey: .inscriptions)
        try container.encode(checkedAgainst, forKey: .checkedAgainst)
        try container.encodeIfPresent(dictionarySources, forKey: .dictionarySources)
    }
}

public struct SourceInfo: Codable, Sendable, Equatable {
    public let kind: String
    public let page: String?
    public let url: String?
    public let dumpDate: String?
    public let work: String?
    public let locator: String?
    public let citation: String?
    public let inscription: String?

    public init(
        kind: String,
        page: String? = nil,
        url: String? = nil,
        dumpDate: String? = nil,
        work: String? = nil,
        locator: String? = nil,
        citation: String? = nil,
        inscription: String? = nil
    ) {
        self.kind = kind
        self.page = page
        self.url = url
        self.dumpDate = dumpDate
        self.work = work
        self.locator = locator
        self.citation = citation
        self.inscription = inscription
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case page
        case url
        case dumpDate = "dump_date"
        case work
        case locator
        case citation
        case inscription
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.page = try container.decodeIfPresent(String.self, forKey: .page)
        self.url = try container.decodeIfPresent(String.self, forKey: .url)
        self.dumpDate = try container.decodeIfPresent(String.self, forKey: .dumpDate)
        self.work = try container.decodeIfPresent(String.self, forKey: .work)
        self.locator = try container.decodeIfPresent(String.self, forKey: .locator)
        self.citation = try container.decodeIfPresent(String.self, forKey: .citation)
        self.inscription = try container.decodeIfPresent(String.self, forKey: .inscription)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encodeIfPresent(page, forKey: .page)
        try container.encodeIfPresent(url, forKey: .url)
        try container.encodeIfPresent(dumpDate, forKey: .dumpDate)
        try container.encodeIfPresent(work, forKey: .work)
        try container.encodeIfPresent(locator, forKey: .locator)
        try container.encodeIfPresent(citation, forKey: .citation)
        try container.encodeIfPresent(inscription, forKey: .inscription)
    }
}

public struct ReviewInfo: Codable, Sendable, Equatable {
    public let status: String
    public let by: String?
    public let date: String?

    public init(
        status: String,
        by: String?,
        date: String?
    ) {
        self.status = status
        self.by = by
        self.date = date
    }

    public enum CodingKeys: String, CodingKey {
        case status
        case by
        case date
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.status = try container.decode(String.self, forKey: .status)
        self.by = try container.decodeIfPresent(String.self, forKey: .by)
        self.date = try container.decodeIfPresent(String.self, forKey: .date)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(status, forKey: .status)
        try container.encode(by, forKey: .by)
        try container.encode(date, forKey: .date)
    }
}

public enum SearchMatchKindKind: Codable, Sendable, Equatable, Hashable {
    case headword
    case headwordExact
    case headwordVariant
    case headwordPrefix
    case headwordTypo
    case gloss
    case form
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .headword: return "headword"
        case .headwordExact: return "headword_exact"
        case .headwordVariant: return "headword_variant"
        case .headwordPrefix: return "headword_prefix"
        case .headwordTypo: return "headword_typo"
        case .gloss: return "gloss"
        case .form: return "form"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "headword": self = .headword
        case "headword_exact": self = .headwordExact
        case "headword_variant": self = .headwordVariant
        case "headword_prefix": self = .headwordPrefix
        case "headword_typo": self = .headwordTypo
        case "gloss": self = .gloss
        case "form": self = .form
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct SearchMatchKind: Codable, Sendable, Equatable {
    public let kind: SearchMatchKindKind
    public let edits: Int?
    public let sense: String?
    public let slot: String?

    public init(
        kind: SearchMatchKindKind,
        edits: Int? = nil,
        sense: String? = nil,
        slot: String? = nil
    ) {
        self.kind = kind
        self.edits = edits
        self.sense = sense
        self.slot = slot
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case edits
        case sense
        case slot
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(SearchMatchKindKind.self, forKey: .kind)
        self.edits = try container.decodeIfPresent(Int.self, forKey: .edits)
        self.sense = try container.decodeIfPresent(String.self, forKey: .sense)
        self.slot = try container.decodeIfPresent(String.self, forKey: .slot)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encodeIfPresent(edits, forKey: .edits)
        try container.encodeIfPresent(sense, forKey: .sense)
        try container.encodeIfPresent(slot, forKey: .slot)
    }
}

public struct SearchHit: Codable, Sendable, Equatable {
    public let entryId: String
    public let language: String
    public let lemma: String
    public let pos: String
    public let gender: String?
    public let `class`: String?
    public let glossPreview: String
    public let matched: SearchMatchKind
    public let score: Int
    public let label: Label

    public init(
        entryId: String,
        language: String,
        lemma: String,
        pos: String,
        gender: String?,
        `class`: String?,
        glossPreview: String,
        matched: SearchMatchKind,
        score: Int,
        label: Label
    ) {
        self.entryId = entryId
        self.language = language
        self.lemma = lemma
        self.pos = pos
        self.gender = gender
        self.`class` = `class`
        self.glossPreview = glossPreview
        self.matched = matched
        self.score = score
        self.label = label
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case language
        case lemma
        case pos
        case gender
        case `class`
        case glossPreview = "gloss_preview"
        case matched
        case score
        case label
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.language = try container.decode(String.self, forKey: .language)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.gender = try container.decodeIfPresent(String.self, forKey: .gender)
        self.`class` = try container.decodeIfPresent(String.self, forKey: .`class`)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.matched = try container.decode(SearchMatchKind.self, forKey: .matched)
        self.score = try container.decode(Int.self, forKey: .score)
        self.label = try container.decode(Label.self, forKey: .label)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(language, forKey: .language)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(pos, forKey: .pos)
        try container.encode(gender, forKey: .gender)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(matched, forKey: .matched)
        try container.encode(score, forKey: .score)
        try container.encode(label, forKey: .label)
    }
}

public struct SearchResult: Codable, Sendable, Equatable {
    public let hits: [SearchHit]
    public let truncated: Bool

    public init(hits: [SearchHit], truncated: Bool) {
        self.hits = hits
        self.truncated = truncated
    }

    public enum CodingKeys: String, CodingKey {
        case hits
        case truncated
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.hits = try container.decode([SearchHit].self, forKey: .hits)
        self.truncated = try container.decode(Bool.self, forKey: .truncated)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(hits, forKey: .hits)
        try container.encode(truncated, forKey: .truncated)
    }
}

public enum StaveInfoKind: Codable, Sendable, Equatable, Hashable {
    case vowel
    case consonant
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .vowel: return "vowel"
        case .consonant: return "consonant"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "vowel": self = .vowel
        case "consonant": self = .consonant
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct StaveInfo: Codable, Sendable, Equatable {
    public let kind: StaveInfoKind
    public let value: String

    public init(kind: StaveInfoKind, value: String) {
        self.kind = kind
        self.value = value
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case value
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(StaveInfoKind.self, forKey: .kind)
        self.value = try container.decode(String.self, forKey: .value)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(value, forKey: .value)
    }
}

public struct RimeInfo: Codable, Sendable, Equatable {
    public let nucleus: String
    public let coda: String

    public init(nucleus: String, coda: String) {
        self.nucleus = nucleus
        self.coda = coda
    }

    public enum CodingKeys: String, CodingKey {
        case nucleus
        case coda
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.nucleus = try container.decode(String.self, forKey: .nucleus)
        self.coda = try container.decode(String.self, forKey: .coda)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(nucleus, forKey: .nucleus)
        try container.encode(coda, forKey: .coda)
    }
}

public enum RhymeKindInfo: Codable, Sendable, Equatable, Hashable {
    case full
    case half
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .full: return "full"
        case .half: return "half"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "full": self = .full
        case "half": self = .half
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct ProsodyHit: Codable, Sendable, Equatable {
    public let entryId: String
    public let language: String
    public let lemma: String
    public let pos: String
    public let gender: String?
    public let `class`: String?
    public let skippedPrefix: String?
    public let glossPreview: String
    public let label: Label

    public init(
        entryId: String,
        language: String,
        lemma: String,
        pos: String,
        gender: String?,
        `class`: String?,
        skippedPrefix: String?,
        glossPreview: String,
        label: Label
    ) {
        self.entryId = entryId
        self.language = language
        self.lemma = lemma
        self.pos = pos
        self.gender = gender
        self.`class` = `class`
        self.skippedPrefix = skippedPrefix
        self.glossPreview = glossPreview
        self.label = label
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case language
        case lemma
        case pos
        case gender
        case `class`
        case skippedPrefix = "skipped_prefix"
        case glossPreview = "gloss_preview"
        case label
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.language = try container.decode(String.self, forKey: .language)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.gender = try container.decodeIfPresent(String.self, forKey: .gender)
        self.`class` = try container.decodeIfPresent(String.self, forKey: .`class`)
        self.skippedPrefix = try container.decodeIfPresent(String.self, forKey: .skippedPrefix)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.label = try container.decode(Label.self, forKey: .label)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(language, forKey: .language)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(pos, forKey: .pos)
        try container.encode(gender, forKey: .gender)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(skippedPrefix, forKey: .skippedPrefix)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(label, forKey: .label)
    }
}

public struct AlliterateResult: Codable, Sendable, Equatable {
    public let language: String
    public let stressed: String
    public let skippedPrefix: String?
    public let stave: StaveInfo
    public let hits: [ProsodyHit]
    public let total: Int
    public let truncated: Bool
    public let sameRootHidden: Int

    public init(
        language: String,
        stressed: String,
        skippedPrefix: String?,
        stave: StaveInfo,
        hits: [ProsodyHit],
        total: Int,
        truncated: Bool,
        sameRootHidden: Int
    ) {
        self.language = language
        self.stressed = stressed
        self.skippedPrefix = skippedPrefix
        self.stave = stave
        self.hits = hits
        self.total = total
        self.truncated = truncated
        self.sameRootHidden = sameRootHidden
    }

    public enum CodingKeys: String, CodingKey {
        case language
        case stressed
        case skippedPrefix = "skipped_prefix"
        case stave
        case hits
        case total
        case truncated
        case sameRootHidden = "same_root_hidden"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decode(String.self, forKey: .language)
        self.stressed = try container.decode(String.self, forKey: .stressed)
        self.skippedPrefix = try container.decodeIfPresent(String.self, forKey: .skippedPrefix)
        self.stave = try container.decode(StaveInfo.self, forKey: .stave)
        self.hits = try container.decode([ProsodyHit].self, forKey: .hits)
        self.total = try container.decode(Int.self, forKey: .total)
        self.truncated = try container.decode(Bool.self, forKey: .truncated)
        self.sameRootHidden = try container.decode(Int.self, forKey: .sameRootHidden)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(language, forKey: .language)
        try container.encode(stressed, forKey: .stressed)
        try container.encode(skippedPrefix, forKey: .skippedPrefix)
        try container.encode(stave, forKey: .stave)
        try container.encode(hits, forKey: .hits)
        try container.encode(total, forKey: .total)
        try container.encode(truncated, forKey: .truncated)
        try container.encode(sameRootHidden, forKey: .sameRootHidden)
    }
}

public struct RhymeResult: Codable, Sendable, Equatable {
    public let language: String
    public let stressed: String
    public let skippedPrefix: String?
    public let rime: RimeInfo
    public let kind: RhymeKindInfo
    public let loose: Bool
    public let hits: [ProsodyHit]
    public let total: Int
    public let truncated: Bool
    public let sameRootHidden: Int

    public init(
        language: String,
        stressed: String,
        skippedPrefix: String?,
        rime: RimeInfo,
        kind: RhymeKindInfo,
        loose: Bool,
        hits: [ProsodyHit],
        total: Int,
        truncated: Bool,
        sameRootHidden: Int
    ) {
        self.language = language
        self.stressed = stressed
        self.skippedPrefix = skippedPrefix
        self.rime = rime
        self.kind = kind
        self.loose = loose
        self.hits = hits
        self.total = total
        self.truncated = truncated
        self.sameRootHidden = sameRootHidden
    }

    public enum CodingKeys: String, CodingKey {
        case language
        case stressed
        case skippedPrefix = "skipped_prefix"
        case rime
        case kind
        case loose
        case hits
        case total
        case truncated
        case sameRootHidden = "same_root_hidden"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decode(String.self, forKey: .language)
        self.stressed = try container.decode(String.self, forKey: .stressed)
        self.skippedPrefix = try container.decodeIfPresent(String.self, forKey: .skippedPrefix)
        self.rime = try container.decode(RimeInfo.self, forKey: .rime)
        self.kind = try container.decode(RhymeKindInfo.self, forKey: .kind)
        self.loose = try container.decode(Bool.self, forKey: .loose)
        self.hits = try container.decode([ProsodyHit].self, forKey: .hits)
        self.total = try container.decode(Int.self, forKey: .total)
        self.truncated = try container.decode(Bool.self, forKey: .truncated)
        self.sameRootHidden = try container.decode(Int.self, forKey: .sameRootHidden)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(language, forKey: .language)
        try container.encode(stressed, forKey: .stressed)
        try container.encode(skippedPrefix, forKey: .skippedPrefix)
        try container.encode(rime, forKey: .rime)
        try container.encode(kind, forKey: .kind)
        try container.encode(loose, forKey: .loose)
        try container.encode(hits, forKey: .hits)
        try container.encode(total, forKey: .total)
        try container.encode(truncated, forKey: .truncated)
        try container.encode(sameRootHidden, forKey: .sameRootHidden)
    }
}

public struct EntrySummary: Codable, Sendable, Equatable {
    public let id: String
    public let language: String
    public let lemma: String
    public let pos: String
    public let gender: String?
    public let `class`: String?
    public let glossPreview: String
    public let label: Label

    public init(
        id: String,
        language: String,
        lemma: String,
        pos: String,
        gender: String?,
        `class`: String?,
        glossPreview: String,
        label: Label
    ) {
        self.id = id
        self.language = language
        self.lemma = lemma
        self.pos = pos
        self.gender = gender
        self.`class` = `class`
        self.glossPreview = glossPreview
        self.label = label
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case language
        case lemma
        case pos
        case gender
        case `class`
        case glossPreview = "gloss_preview"
        case label
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.language = try container.decode(String.self, forKey: .language)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.gender = try container.decodeIfPresent(String.self, forKey: .gender)
        self.`class` = try container.decodeIfPresent(String.self, forKey: .`class`)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.label = try container.decode(Label.self, forKey: .label)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(language, forKey: .language)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(pos, forKey: .pos)
        try container.encode(gender, forKey: .gender)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(label, forKey: .label)
    }
}

public struct GlossItem: Codable, Sendable, Equatable {
    public let lang: String
    public let text: String
    public let source: SourceInfo
    public let review: ReviewInfo

    public init(
        lang: String,
        text: String,
        source: SourceInfo,
        review: ReviewInfo
    ) {
        self.lang = lang
        self.text = text
        self.source = source
        self.review = review
    }

    public enum CodingKeys: String, CodingKey {
        case lang
        case text
        case source
        case review
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.lang = try container.decode(String.self, forKey: .lang)
        self.text = try container.decode(String.self, forKey: .text)
        self.source = try container.decode(SourceInfo.self, forKey: .source)
        self.review = try container.decode(ReviewInfo.self, forKey: .review)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lang, forKey: .lang)
        try container.encode(text, forKey: .text)
        try container.encode(source, forKey: .source)
        try container.encode(review, forKey: .review)
    }
}

public struct SenseItem: Codable, Sendable, Equatable {
    public let id: String
    public let glosses: [GlossItem]
    public let tags: [String]
    public let label: Label?

    public init(
        id: String,
        glosses: [GlossItem],
        tags: [String],
        label: Label? = nil
    ) {
        self.id = id
        self.glosses = glosses
        self.tags = tags
        self.label = label
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case glosses
        case tags
        case label
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.glosses = try container.decode([GlossItem].self, forKey: .glosses)
        self.tags = try container.decode([String].self, forKey: .tags)
        self.label = try container.decodeIfPresent(Label.self, forKey: .label)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(glosses, forKey: .glosses)
        try container.encode(tags, forKey: .tags)
        try container.encodeIfPresent(label, forKey: .label)
    }
}

public struct EtymologyLink: Codable, Sendable, Equatable {
    public let relation: String
    public let lang: String
    public let term: String?
    public let gloss: String?
    public let targetId: String?
    public let source: SourceInfo
    public let review: ReviewInfo

    public init(
        relation: String,
        lang: String,
        term: String?,
        gloss: String?,
        targetId: String?,
        source: SourceInfo,
        review: ReviewInfo
    ) {
        self.relation = relation
        self.lang = lang
        self.term = term
        self.gloss = gloss
        self.targetId = targetId
        self.source = source
        self.review = review
    }

    public enum CodingKeys: String, CodingKey {
        case relation
        case lang
        case term
        case gloss
        case targetId = "target_id"
        case source
        case review
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.relation = try container.decode(String.self, forKey: .relation)
        self.lang = try container.decode(String.self, forKey: .lang)
        self.term = try container.decodeIfPresent(String.self, forKey: .term)
        self.gloss = try container.decodeIfPresent(String.self, forKey: .gloss)
        self.targetId = try container.decodeIfPresent(String.self, forKey: .targetId)
        self.source = try container.decode(SourceInfo.self, forKey: .source)
        self.review = try container.decode(ReviewInfo.self, forKey: .review)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(relation, forKey: .relation)
        try container.encode(lang, forKey: .lang)
        try container.encode(term, forKey: .term)
        try container.encode(gloss, forKey: .gloss)
        try container.encode(targetId, forKey: .targetId)
        try container.encode(source, forKey: .source)
        try container.encode(review, forKey: .review)
    }
}

public struct DescendantNode: Codable, Sendable, Equatable {
    public let lang: String
    public let term: String
    public let roman: String?
    public let targetId: String?
    public let uncertain: Bool
    public let source: SourceInfo
    public let review: ReviewInfo
    public let children: [DescendantNode]

    public init(
        lang: String,
        term: String,
        roman: String? = nil,
        targetId: String?,
        uncertain: Bool,
        source: SourceInfo,
        review: ReviewInfo,
        children: [DescendantNode]
    ) {
        self.lang = lang
        self.term = term
        self.roman = roman
        self.targetId = targetId
        self.uncertain = uncertain
        self.source = source
        self.review = review
        self.children = children
    }

    public enum CodingKeys: String, CodingKey {
        case lang
        case term
        case roman
        case targetId = "target_id"
        case uncertain
        case source
        case review
        case children
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.lang = try container.decode(String.self, forKey: .lang)
        self.term = try container.decode(String.self, forKey: .term)
        self.roman = try container.decodeIfPresent(String.self, forKey: .roman)
        self.targetId = try container.decodeIfPresent(String.self, forKey: .targetId)
        self.uncertain = try container.decode(Bool.self, forKey: .uncertain)
        self.source = try container.decode(SourceInfo.self, forKey: .source)
        self.review = try container.decode(ReviewInfo.self, forKey: .review)
        self.children = try container.decode([DescendantNode].self, forKey: .children)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lang, forKey: .lang)
        try container.encode(term, forKey: .term)
        try container.encodeIfPresent(roman, forKey: .roman)
        try container.encode(targetId, forKey: .targetId)
        try container.encode(uncertain, forKey: .uncertain)
        try container.encode(source, forKey: .source)
        try container.encode(review, forKey: .review)
        try container.encode(children, forKey: .children)
    }
}

public struct DescendantTerm: Codable, Sendable, Equatable {
    public let term: String
    public let roman: String?

    public init(term: String, roman: String? = nil) {
        self.term = term
        self.roman = roman
    }

    public enum CodingKeys: String, CodingKey {
        case term
        case roman
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.term = try container.decode(String.self, forKey: .term)
        self.roman = try container.decodeIfPresent(String.self, forKey: .roman)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(term, forKey: .term)
        try container.encodeIfPresent(roman, forKey: .roman)
    }
}

public struct MergedDescendant: Codable, Sendable, Equatable {
    public let lang: String
    public let langName: String?
    public let terms: [DescendantTerm]
    public let uncertain: Bool
    public let children: [MergedDescendant]

    public init(
        lang: String,
        langName: String? = nil,
        terms: [DescendantTerm],
        uncertain: Bool,
        children: [MergedDescendant]
    ) {
        self.lang = lang
        self.langName = langName
        self.terms = terms
        self.uncertain = uncertain
        self.children = children
    }

    public enum CodingKeys: String, CodingKey {
        case lang
        case langName = "lang_name"
        case terms
        case uncertain
        case children
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.lang = try container.decode(String.self, forKey: .lang)
        self.langName = try container.decodeIfPresent(String.self, forKey: .langName)
        self.terms = try container.decode([DescendantTerm].self, forKey: .terms)
        self.uncertain = try container.decode(Bool.self, forKey: .uncertain)
        self.children = try container.decode([MergedDescendant].self, forKey: .children)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lang, forKey: .lang)
        try container.encodeIfPresent(langName, forKey: .langName)
        try container.encode(terms, forKey: .terms)
        try container.encode(uncertain, forKey: .uncertain)
        try container.encode(children, forKey: .children)
    }
}

public struct DescendantsResult: Codable, Sendable, Equatable {
    public let entryId: String
    public let nodes: [MergedDescendant]
    public let totalNodes: Int
    public let languageCount: Int

    public init(
        entryId: String,
        nodes: [MergedDescendant],
        totalNodes: Int,
        languageCount: Int
    ) {
        self.entryId = entryId
        self.nodes = nodes
        self.totalNodes = totalNodes
        self.languageCount = languageCount
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case nodes
        case totalNodes = "total_nodes"
        case languageCount = "language_count"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.nodes = try container.decode([MergedDescendant].self, forKey: .nodes)
        self.totalNodes = try container.decode(Int.self, forKey: .totalNodes)
        self.languageCount = try container.decode(Int.self, forKey: .languageCount)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(nodes, forKey: .nodes)
        try container.encode(totalNodes, forKey: .totalNodes)
        try container.encode(languageCount, forKey: .languageCount)
    }
}

public typealias LanguageNamesResult = [String: String]

public struct EntryEtymology: Codable, Sendable, Equatable {
    public let text: String?
    public let links: [EtymologyLink]
    public let descendants: [DescendantNode]

    public init(
        text: String?,
        links: [EtymologyLink],
        descendants: [DescendantNode]
    ) {
        self.text = text
        self.links = links
        self.descendants = descendants
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case links
        case descendants
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decodeIfPresent(String.self, forKey: .text)
        self.links = try container.decode([EtymologyLink].self, forKey: .links)
        self.descendants = try container.decode([DescendantNode].self, forKey: .descendants)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(links, forKey: .links)
        try container.encode(descendants, forKey: .descendants)
    }
}

public struct TextInfo: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let source: String

    public init(
        id: String,
        name: String,
        description: String,
        source: String
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.source = source
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case source
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.description = try container.decode(String.self, forKey: .description)
        self.source = try container.decode(String.self, forKey: .source)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(description, forKey: .description)
        try container.encode(source, forKey: .source)
    }
}

public struct TextForm: Codable, Sendable, Equatable {
    public let form: String
    public let text: String
    public let places: [String]
    public let count: Int
    public let slot: String?
    public let note: String?

    public init(
        form: String,
        text: String,
        places: [String],
        count: Int,
        slot: String? = nil,
        note: String? = nil
    ) {
        self.form = form
        self.text = text
        self.places = places
        self.count = count
        self.slot = slot
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case form
        case text
        case places
        case count
        case slot
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.form = try container.decode(String.self, forKey: .form)
        self.text = try container.decode(String.self, forKey: .text)
        self.places = try container.decode([String].self, forKey: .places)
        self.count = try container.decode(Int.self, forKey: .count)
        self.slot = try container.decodeIfPresent(String.self, forKey: .slot)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(form, forKey: .form)
        try container.encode(text, forKey: .text)
        try container.encode(places, forKey: .places)
        try container.encode(count, forKey: .count)
        try container.encodeIfPresent(slot, forKey: .slot)
        try container.encodeIfPresent(note, forKey: .note)
    }
}

public struct TextWordRef: Codable, Sendable, Equatable {
    public let entryId: String
    public let lemma: String

    public init(entryId: String, lemma: String) {
        self.entryId = entryId
        self.lemma = lemma
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case lemma
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.lemma = try container.decode(String.self, forKey: .lemma)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(lemma, forKey: .lemma)
    }
}

public struct TextEvidence: Codable, Sendable, Equatable {
    public let languageName: String
    public let headwordAttested: Bool
    public let uncertain: Bool
    public let forms: [TextForm]
    public let texts: [TextInfo]
    public let printed: String?
    public let otherHeadwords: [String]?
    public let grammar: String?
    public let placesUnder: [TextWordRef]?

    public init(
        languageName: String,
        headwordAttested: Bool,
        uncertain: Bool,
        forms: [TextForm],
        texts: [TextInfo],
        printed: String? = nil,
        otherHeadwords: [String]? = nil,
        grammar: String? = nil,
        placesUnder: [TextWordRef]? = nil
    ) {
        self.languageName = languageName
        self.headwordAttested = headwordAttested
        self.uncertain = uncertain
        self.forms = forms
        self.texts = texts
        self.printed = printed
        self.otherHeadwords = otherHeadwords
        self.grammar = grammar
        self.placesUnder = placesUnder
    }

    public enum CodingKeys: String, CodingKey {
        case languageName = "language_name"
        case headwordAttested = "headword_attested"
        case uncertain
        case forms
        case texts
        case printed
        case otherHeadwords = "other_headwords"
        case grammar
        case placesUnder = "places_under"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.languageName = try container.decode(String.self, forKey: .languageName)
        self.headwordAttested = try container.decode(Bool.self, forKey: .headwordAttested)
        self.uncertain = try container.decode(Bool.self, forKey: .uncertain)
        self.forms = try container.decode([TextForm].self, forKey: .forms)
        self.texts = try container.decode([TextInfo].self, forKey: .texts)
        self.printed = try container.decodeIfPresent(String.self, forKey: .printed)
        self.otherHeadwords = try container.decodeIfPresent([String].self, forKey: .otherHeadwords)
        self.grammar = try container.decodeIfPresent(String.self, forKey: .grammar)
        self.placesUnder = try container.decodeIfPresent([TextWordRef].self, forKey: .placesUnder)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(languageName, forKey: .languageName)
        try container.encode(headwordAttested, forKey: .headwordAttested)
        try container.encode(uncertain, forKey: .uncertain)
        try container.encode(forms, forKey: .forms)
        try container.encode(texts, forKey: .texts)
        try container.encodeIfPresent(printed, forKey: .printed)
        try container.encodeIfPresent(otherHeadwords, forKey: .otherHeadwords)
        try container.encodeIfPresent(grammar, forKey: .grammar)
        try container.encodeIfPresent(placesUnder, forKey: .placesUnder)
    }
}

public struct RegionalWord: Codable, Sendable, Equatable {
    public let entry: EntrySummary
    public let senses: [SenseItem]
    public let evidence: TextEvidence
    public let reason: String?
    public let runes: WriteResult?

    public init(
        entry: EntrySummary,
        senses: [SenseItem],
        evidence: TextEvidence,
        reason: String? = nil,
        runes: WriteResult? = nil
    ) {
        self.entry = entry
        self.senses = senses
        self.evidence = evidence
        self.reason = reason
        self.runes = runes
    }

    public enum CodingKeys: String, CodingKey {
        case entry
        case senses
        case evidence
        case reason
        case runes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entry = try container.decode(EntrySummary.self, forKey: .entry)
        self.senses = try container.decode([SenseItem].self, forKey: .senses)
        self.evidence = try container.decode(TextEvidence.self, forKey: .evidence)
        self.reason = try container.decodeIfPresent(String.self, forKey: .reason)
        self.runes = try container.decodeIfPresent(WriteResult.self, forKey: .runes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entry, forKey: .entry)
        try container.encode(senses, forKey: .senses)
        try container.encode(evidence, forKey: .evidence)
        try container.encodeIfPresent(reason, forKey: .reason)
        try container.encodeIfPresent(runes, forKey: .runes)
    }
}

public struct RegionalEvidence: Codable, Sendable, Equatable {
    public let language: String
    public let languageName: String
    public let placeLabel: String
    public let words: [RegionalWord]
    public let carvedOn: CarvedOnSummary?

    public init(
        language: String,
        languageName: String,
        placeLabel: String,
        words: [RegionalWord],
        carvedOn: CarvedOnSummary? = nil
    ) {
        self.language = language
        self.languageName = languageName
        self.placeLabel = placeLabel
        self.words = words
        self.carvedOn = carvedOn
    }

    public enum CodingKeys: String, CodingKey {
        case language
        case languageName = "language_name"
        case placeLabel = "place_label"
        case words
        case carvedOn = "carved_on"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decode(String.self, forKey: .language)
        self.languageName = try container.decode(String.self, forKey: .languageName)
        self.placeLabel = try container.decode(String.self, forKey: .placeLabel)
        self.words = try container.decode([RegionalWord].self, forKey: .words)
        self.carvedOn = try container.decodeIfPresent(CarvedOnSummary.self, forKey: .carvedOn)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(language, forKey: .language)
        try container.encode(languageName, forKey: .languageName)
        try container.encode(placeLabel, forKey: .placeLabel)
        try container.encode(words, forKey: .words)
        try container.encodeIfPresent(carvedOn, forKey: .carvedOn)
    }
}

public struct RunicSpellingInfo: Codable, Sendable, Equatable {
    public let runes: String
    public let source: SourceInfo

    public init(runes: String, source: SourceInfo) {
        self.runes = runes
        self.source = source
    }

    public enum CodingKeys: String, CodingKey {
        case runes
        case source
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.runes = try container.decode(String.self, forKey: .runes)
        self.source = try container.decode(SourceInfo.self, forKey: .source)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(runes, forKey: .runes)
        try container.encode(source, forKey: .source)
    }
}

public struct EntryDetail: Codable, Sendable, Equatable {
    public let id: String
    public let language: String
    public let lemma: String
    public let pos: String
    public let affix: String?
    public let gender: String?
    public let `class`: String?
    public let senses: [SenseItem]
    public let sources: [SourceInfo]
    public let review: ReviewInfo
    public let etymology: EntryEtymology
    public let runes: WriteResult?
    public let label: Label
    public let attestations: [Attestation]?
    public let carvedOn: CarvedOnSummary?
    public let noTableReason: String?
    public let otherSpellings: [String]?
    public let crossLinks: [CrossLinkInfo]?
    public let inText: TextOccurrence?
    public let regional: [RegionalEvidence]?
    public let textEvidence: TextEvidence?
    public let runicSpellings: [RunicSpellingInfo]?

    public init(
        id: String,
        language: String,
        lemma: String,
        pos: String,
        affix: String?,
        gender: String?,
        `class`: String?,
        senses: [SenseItem],
        sources: [SourceInfo],
        review: ReviewInfo,
        etymology: EntryEtymology,
        runes: WriteResult?,
        label: Label,
        attestations: [Attestation]? = nil,
        carvedOn: CarvedOnSummary? = nil,
        noTableReason: String? = nil,
        otherSpellings: [String]? = nil,
        crossLinks: [CrossLinkInfo]? = nil,
        inText: TextOccurrence? = nil,
        regional: [RegionalEvidence]? = nil,
        textEvidence: TextEvidence? = nil,
        runicSpellings: [RunicSpellingInfo]? = nil
    ) {
        self.id = id
        self.language = language
        self.lemma = lemma
        self.pos = pos
        self.affix = affix
        self.gender = gender
        self.`class` = `class`
        self.senses = senses
        self.sources = sources
        self.review = review
        self.etymology = etymology
        self.runes = runes
        self.label = label
        self.attestations = attestations
        self.carvedOn = carvedOn
        self.noTableReason = noTableReason
        self.otherSpellings = otherSpellings
        self.crossLinks = crossLinks
        self.inText = inText
        self.regional = regional
        self.textEvidence = textEvidence
        self.runicSpellings = runicSpellings
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case language
        case lemma
        case pos
        case affix
        case gender
        case `class`
        case senses
        case sources
        case review
        case etymology
        case runes
        case label
        case attestations
        case carvedOn = "carved_on"
        case noTableReason = "no_table_reason"
        case otherSpellings = "other_spellings"
        case crossLinks = "cross_links"
        case inText = "in_text"
        case regional
        case textEvidence = "text_evidence"
        case runicSpellings = "runic_spellings"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.language = try container.decode(String.self, forKey: .language)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.affix = try container.decodeIfPresent(String.self, forKey: .affix)
        self.gender = try container.decodeIfPresent(String.self, forKey: .gender)
        self.`class` = try container.decodeIfPresent(String.self, forKey: .`class`)
        self.senses = try container.decode([SenseItem].self, forKey: .senses)
        self.sources = try container.decode([SourceInfo].self, forKey: .sources)
        self.review = try container.decode(ReviewInfo.self, forKey: .review)
        self.etymology = try container.decode(EntryEtymology.self, forKey: .etymology)
        self.runes = try container.decodeIfPresent(WriteResult.self, forKey: .runes)
        self.label = try container.decode(Label.self, forKey: .label)
        self.attestations = try container.decodeIfPresent([Attestation].self, forKey: .attestations)
        self.carvedOn = try container.decodeIfPresent(CarvedOnSummary.self, forKey: .carvedOn)
        self.noTableReason = try container.decodeIfPresent(String.self, forKey: .noTableReason)
        self.otherSpellings = try container.decodeIfPresent([String].self, forKey: .otherSpellings)
        self.crossLinks = try container.decodeIfPresent([CrossLinkInfo].self, forKey: .crossLinks)
        self.inText = try container.decodeIfPresent(TextOccurrence.self, forKey: .inText)
        self.regional = try container.decodeIfPresent([RegionalEvidence].self, forKey: .regional)
        self.textEvidence = try container.decodeIfPresent(TextEvidence.self, forKey: .textEvidence)
        self.runicSpellings = try container.decodeIfPresent([RunicSpellingInfo].self, forKey: .runicSpellings)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(language, forKey: .language)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(pos, forKey: .pos)
        try container.encode(affix, forKey: .affix)
        try container.encode(gender, forKey: .gender)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(senses, forKey: .senses)
        try container.encode(sources, forKey: .sources)
        try container.encode(review, forKey: .review)
        try container.encode(etymology, forKey: .etymology)
        try container.encode(runes, forKey: .runes)
        try container.encode(label, forKey: .label)
        try container.encodeIfPresent(attestations, forKey: .attestations)
        try container.encodeIfPresent(carvedOn, forKey: .carvedOn)
        try container.encodeIfPresent(noTableReason, forKey: .noTableReason)
        try container.encodeIfPresent(otherSpellings, forKey: .otherSpellings)
        try container.encodeIfPresent(crossLinks, forKey: .crossLinks)
        try container.encodeIfPresent(inText, forKey: .inText)
        try container.encodeIfPresent(regional, forKey: .regional)
        try container.encodeIfPresent(textEvidence, forKey: .textEvidence)
        try container.encodeIfPresent(runicSpellings, forKey: .runicSpellings)
    }
}

public enum EntryResult: Codable, Sendable, Equatable {
    case found(EntryDetail)
    case ambiguous([EntrySummary])
    case unknown(JSONValue)

    private enum CodingKeys: String, CodingKey {
        case found
        case ambiguous
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let detail = try container.decodeIfPresent(EntryDetail.self, forKey: .found) {
            self = .found(detail)
        } else if let summaries = try container.decodeIfPresent([EntrySummary].self, forKey: .ambiguous) {
            self = .ambiguous(summaries)
        } else {
            self = .unknown(try JSONValue(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .found(let detail):
            try container.encode(detail, forKey: .found)
        case .ambiguous(let summaries):
            try container.encode(summaries, forKey: .ambiguous)
        case .unknown(let raw):
            try raw.encode(to: encoder)
        }
    }
}

public struct ParadigmForm: Codable, Sendable, Equatable {
    public let form: String
    public let origin: String
    public let runeKeys: [String]
    public let label: Label
    public let inText: TextOccurrence?
    public let runicText: String?

    public init(
        form: String,
        origin: String,
        runeKeys: [String],
        label: Label,
        inText: TextOccurrence? = nil,
        runicText: String? = nil
    ) {
        self.form = form
        self.origin = origin
        self.runeKeys = runeKeys
        self.label = label
        self.inText = inText
        self.runicText = runicText
    }

    public enum CodingKeys: String, CodingKey {
        case form
        case origin
        case runeKeys = "rune_keys"
        case label
        case inText = "in_text"
        case runicText = "runic_text"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.form = try container.decode(String.self, forKey: .form)
        self.origin = try container.decode(String.self, forKey: .origin)
        self.runeKeys = try container.decode([String].self, forKey: .runeKeys)
        self.label = try container.decode(Label.self, forKey: .label)
        self.inText = try container.decodeIfPresent(TextOccurrence.self, forKey: .inText)
        self.runicText = try container.decodeIfPresent(String.self, forKey: .runicText)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(form, forKey: .form)
        try container.encode(origin, forKey: .origin)
        try container.encode(runeKeys, forKey: .runeKeys)
        try container.encode(label, forKey: .label)
        try container.encodeIfPresent(inText, forKey: .inText)
        try container.encodeIfPresent(runicText, forKey: .runicText)
    }
}

public struct ParadigmRow: Codable, Sendable, Equatable {
    public let slot: String
    public let forms: [ParadigmForm]

    public init(slot: String, forms: [ParadigmForm]) {
        self.slot = slot
        self.forms = forms
    }

    public enum CodingKeys: String, CodingKey {
        case slot
        case forms
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.slot = try container.decode(String.self, forKey: .slot)
        self.forms = try container.decode([ParadigmForm].self, forKey: .forms)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(slot, forKey: .slot)
        try container.encode(forms, forKey: .forms)
    }
}

public struct ParadigmResult: Codable, Sendable, Equatable {
    public let entryId: String
    public let language: String
    public let lemma: String
    public let pos: String
    public let gender: String?
    public let `class`: String?
    public let rows: [ParadigmRow]
    public let label: Label
    public let noTableReason: String?
    public let otherForms: [ParadigmForm]?
    public let text: TextSource?
    public let textEvidence: TextEvidence?

    public init(
        entryId: String,
        language: String,
        lemma: String,
        pos: String,
        gender: String?,
        `class`: String?,
        rows: [ParadigmRow],
        label: Label,
        noTableReason: String? = nil,
        otherForms: [ParadigmForm]? = nil,
        text: TextSource? = nil,
        textEvidence: TextEvidence? = nil
    ) {
        self.entryId = entryId
        self.language = language
        self.lemma = lemma
        self.pos = pos
        self.gender = gender
        self.`class` = `class`
        self.rows = rows
        self.label = label
        self.noTableReason = noTableReason
        self.otherForms = otherForms
        self.text = text
        self.textEvidence = textEvidence
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case language
        case lemma
        case pos
        case gender
        case `class`
        case rows
        case label
        case noTableReason = "no_table_reason"
        case otherForms = "other_forms"
        case text
        case textEvidence = "text_evidence"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.language = try container.decode(String.self, forKey: .language)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.gender = try container.decodeIfPresent(String.self, forKey: .gender)
        self.`class` = try container.decodeIfPresent(String.self, forKey: .`class`)
        self.rows = try container.decode([ParadigmRow].self, forKey: .rows)
        self.label = try container.decode(Label.self, forKey: .label)
        self.noTableReason = try container.decodeIfPresent(String.self, forKey: .noTableReason)
        self.otherForms = try container.decodeIfPresent([ParadigmForm].self, forKey: .otherForms)
        self.text = try container.decodeIfPresent(TextSource.self, forKey: .text)
        self.textEvidence = try container.decodeIfPresent(TextEvidence.self, forKey: .textEvidence)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(language, forKey: .language)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(pos, forKey: .pos)
        try container.encode(gender, forKey: .gender)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(rows, forKey: .rows)
        try container.encode(label, forKey: .label)
        try container.encodeIfPresent(noTableReason, forKey: .noTableReason)
        try container.encodeIfPresent(otherForms, forKey: .otherForms)
        try container.encodeIfPresent(text, forKey: .text)
        try container.encodeIfPresent(textEvidence, forKey: .textEvidence)
    }
}

public struct AnalysisHit: Codable, Sendable, Equatable {
    public let entryId: String?
    public let lemma: String
    public let `class`: String?
    public let slot: String
    public let source: String
    public let score: Int
    public let undoneRules: [String]
    public let label: Label
    public let inText: TextOccurrence?

    public init(
        entryId: String?,
        lemma: String,
        `class`: String?,
        slot: String,
        source: String,
        score: Int,
        undoneRules: [String],
        label: Label,
        inText: TextOccurrence? = nil
    ) {
        self.entryId = entryId
        self.lemma = lemma
        self.`class` = `class`
        self.slot = slot
        self.source = source
        self.score = score
        self.undoneRules = undoneRules
        self.label = label
        self.inText = inText
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case lemma
        case `class`
        case slot
        case source
        case score
        case undoneRules = "undone_rules"
        case label
        case inText = "in_text"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decodeIfPresent(String.self, forKey: .entryId)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.`class` = try container.decodeIfPresent(String.self, forKey: .`class`)
        self.slot = try container.decode(String.self, forKey: .slot)
        self.source = try container.decode(String.self, forKey: .source)
        self.score = try container.decode(Int.self, forKey: .score)
        self.undoneRules = try container.decode([String].self, forKey: .undoneRules)
        self.label = try container.decode(Label.self, forKey: .label)
        self.inText = try container.decodeIfPresent(TextOccurrence.self, forKey: .inText)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(slot, forKey: .slot)
        try container.encode(source, forKey: .source)
        try container.encode(score, forKey: .score)
        try container.encode(undoneRules, forKey: .undoneRules)
        try container.encode(label, forKey: .label)
        try container.encodeIfPresent(inText, forKey: .inText)
    }
}

public struct AnalyseResult: Codable, Sendable, Equatable {
    public let form: String
    public let analyses: [AnalysisHit]

    public init(form: String, analyses: [AnalysisHit]) {
        self.form = form
        self.analyses = analyses
    }

    public enum CodingKeys: String, CodingKey {
        case form
        case analyses
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.form = try container.decode(String.self, forKey: .form)
        self.analyses = try container.decode([AnalysisHit].self, forKey: .analyses)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(form, forKey: .form)
        try container.encode(analyses, forKey: .analyses)
    }
}

public struct GlyphItem: Codable, Sendable, Equatable {
    public let char: String?
    public let letter: String?
    public let variant: String?
    public let inputSpan: Span

    public init(
        char: String?,
        letter: String?,
        variant: String?,
        inputSpan: Span
    ) {
        self.char = char
        self.letter = letter
        self.variant = variant
        self.inputSpan = inputSpan
    }

    public enum CodingKeys: String, CodingKey {
        case char
        case letter
        case variant
        case inputSpan = "input_span"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.char = try container.decodeIfPresent(String.self, forKey: .char)
        self.letter = try container.decodeIfPresent(String.self, forKey: .letter)
        self.variant = try container.decodeIfPresent(String.self, forKey: .variant)
        self.inputSpan = try container.decode(Span.self, forKey: .inputSpan)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(char, forKey: .char)
        try container.encode(letter, forKey: .letter)
        try container.encode(variant, forKey: .variant)
        try container.encode(inputSpan, forKey: .inputSpan)
    }
}

public struct TraceStep: Codable, Sendable, Equatable {
    public let stage: String
    public let rule: String
    public let before: String
    public let after: String
    public let span: Span
    public let note: String?

    public init(
        stage: String,
        rule: String,
        before: String,
        after: String,
        span: Span,
        note: String?
    ) {
        self.stage = stage
        self.rule = rule
        self.before = before
        self.after = after
        self.span = span
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case stage
        case rule
        case before
        case after
        case span
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.stage = try container.decode(String.self, forKey: .stage)
        self.rule = try container.decode(String.self, forKey: .rule)
        self.before = try container.decode(String.self, forKey: .before)
        self.after = try container.decode(String.self, forKey: .after)
        self.span = try container.decode(Span.self, forKey: .span)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(stage, forKey: .stage)
        try container.encode(rule, forKey: .rule)
        try container.encode(before, forKey: .before)
        try container.encode(after, forKey: .after)
        try container.encode(span, forKey: .span)
        try container.encode(note, forKey: .note)
    }
}

public struct RuleToggle: Codable, Sendable, Equatable {
    public let rule: String
    public let active: Bool

    public init(rule: String, active: Bool) {
        self.rule = rule
        self.active = active
    }

    public enum CodingKeys: String, CodingKey {
        case rule
        case active
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.rule = try container.decode(String.self, forKey: .rule)
        self.active = try container.decode(Bool.self, forKey: .active)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(rule, forKey: .rule)
        try container.encode(active, forKey: .active)
    }
}

public struct WriteAlternative: Codable, Sendable, Equatable {
    public let text: String
    public let transliteration: String
    public let toggled: [RuleToggle]

    public init(
        text: String,
        transliteration: String,
        toggled: [RuleToggle]
    ) {
        self.text = text
        self.transliteration = transliteration
        self.toggled = toggled
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case transliteration
        case toggled
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.toggled = try container.decode([RuleToggle].self, forKey: .toggled)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(toggled, forKey: .toggled)
    }
}

public struct WarningInfo: Codable, Sendable, Equatable {
    public let kind: String
    public let message: String
    public let subject: String?
    public let span: Span?

    public init(
        kind: String,
        message: String,
        subject: String?,
        span: Span?
    ) {
        self.kind = kind
        self.message = message
        self.subject = subject
        self.span = span
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case message
        case subject
        case span
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.message = try container.decode(String.self, forKey: .message)
        self.subject = try container.decodeIfPresent(String.self, forKey: .subject)
        self.span = try container.decodeIfPresent(Span.self, forKey: .span)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(message, forKey: .message)
        try container.encode(subject, forKey: .subject)
        try container.encode(span, forKey: .span)
    }
}

public struct ProfileRef: Codable, Sendable, Equatable {
    public let id: String
    public let version: String

    public init(id: String, version: String) {
        self.id = id
        self.version = version
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case version
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.version = try container.decode(String.self, forKey: .version)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(version, forKey: .version)
    }
}

public struct PairingRef: Codable, Sendable, Equatable {
    public let id: String
    public let phonology: ProfileRef
    public let orthography: ProfileRef
    public let transliteration: ProfileRef

    public init(
        id: String,
        phonology: ProfileRef,
        orthography: ProfileRef,
        transliteration: ProfileRef
    ) {
        self.id = id
        self.phonology = phonology
        self.orthography = orthography
        self.transliteration = transliteration
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case phonology
        case orthography
        case transliteration
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.phonology = try container.decode(ProfileRef.self, forKey: .phonology)
        self.orthography = try container.decode(ProfileRef.self, forKey: .orthography)
        self.transliteration = try container.decode(ProfileRef.self, forKey: .transliteration)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(phonology, forKey: .phonology)
        try container.encode(orthography, forKey: .orthography)
        try container.encode(transliteration, forKey: .transliteration)
    }
}

public struct BasisRef: Codable, Sendable, Equatable {
    public let kind: String
    public let textId: String
    public let text: String

    public init(
        kind: String,
        textId: String,
        text: String
    ) {
        self.kind = kind
        self.textId = textId
        self.text = text
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case textId = "text_id"
        case text
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.textId = try container.decode(String.self, forKey: .textId)
        self.text = try container.decode(String.self, forKey: .text)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(textId, forKey: .textId)
        try container.encode(text, forKey: .text)
    }
}

public struct WriteResult: Codable, Sendable, Equatable {
    public let text: String
    public let transliteration: String
    public let direction: String
    public let glyphs: [GlyphItem]
    public let trace: [TraceStep]
    public let alternatives: [WriteAlternative]
    public let warnings: [WarningInfo]
    public let pairing: PairingRef
    public let basis: BasisRef
    public let rulePackVersion: String
    public let entryId: String?
    public let label: Label
    public let variants: [VariantRendering]?

    public init(
        text: String,
        transliteration: String,
        direction: String,
        glyphs: [GlyphItem],
        trace: [TraceStep],
        alternatives: [WriteAlternative],
        warnings: [WarningInfo],
        pairing: PairingRef,
        basis: BasisRef,
        rulePackVersion: String,
        entryId: String?,
        label: Label,
        variants: [VariantRendering]? = nil
    ) {
        self.text = text
        self.transliteration = transliteration
        self.direction = direction
        self.glyphs = glyphs
        self.trace = trace
        self.alternatives = alternatives
        self.warnings = warnings
        self.pairing = pairing
        self.basis = basis
        self.rulePackVersion = rulePackVersion
        self.entryId = entryId
        self.label = label
        self.variants = variants
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case transliteration
        case direction
        case glyphs
        case trace
        case alternatives
        case warnings
        case pairing
        case basis
        case rulePackVersion = "rule_pack_version"
        case entryId = "entry_id"
        case label
        case variants
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.direction = try container.decode(String.self, forKey: .direction)
        self.glyphs = try container.decode([GlyphItem].self, forKey: .glyphs)
        self.trace = try container.decode([TraceStep].self, forKey: .trace)
        self.alternatives = try container.decode([WriteAlternative].self, forKey: .alternatives)
        self.warnings = try container.decode([WarningInfo].self, forKey: .warnings)
        self.pairing = try container.decode(PairingRef.self, forKey: .pairing)
        self.basis = try container.decode(BasisRef.self, forKey: .basis)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
        self.entryId = try container.decodeIfPresent(String.self, forKey: .entryId)
        self.label = try container.decode(Label.self, forKey: .label)
        self.variants = try container.decodeIfPresent([VariantRendering].self, forKey: .variants)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(direction, forKey: .direction)
        try container.encode(glyphs, forKey: .glyphs)
        try container.encode(trace, forKey: .trace)
        try container.encode(alternatives, forKey: .alternatives)
        try container.encode(warnings, forKey: .warnings)
        try container.encode(pairing, forKey: .pairing)
        try container.encode(basis, forKey: .basis)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(label, forKey: .label)
        try container.encodeIfPresent(variants, forKey: .variants)
    }
}

public struct ReadCandidate: Codable, Sendable, Equatable {
    public let text: String
    public let entryId: String?
    public let detail: String?
    public let source: String
    public let score: Int
    public let assumptions: [String]
    public let label: Label
    public let inText: TextOccurrence?

    public init(
        text: String,
        entryId: String?,
        detail: String?,
        source: String,
        score: Int,
        assumptions: [String],
        label: Label,
        inText: TextOccurrence? = nil
    ) {
        self.text = text
        self.entryId = entryId
        self.detail = detail
        self.source = source
        self.score = score
        self.assumptions = assumptions
        self.label = label
        self.inText = inText
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case entryId = "entry_id"
        case detail
        case source
        case score
        case assumptions
        case label
        case inText = "in_text"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.entryId = try container.decodeIfPresent(String.self, forKey: .entryId)
        self.detail = try container.decodeIfPresent(String.self, forKey: .detail)
        self.source = try container.decode(String.self, forKey: .source)
        self.score = try container.decode(Int.self, forKey: .score)
        self.assumptions = try container.decode([String].self, forKey: .assumptions)
        self.label = try container.decode(Label.self, forKey: .label)
        self.inText = try container.decodeIfPresent(TextOccurrence.self, forKey: .inText)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(detail, forKey: .detail)
        try container.encode(source, forKey: .source)
        try container.encode(score, forKey: .score)
        try container.encode(assumptions, forKey: .assumptions)
        try container.encode(label, forKey: .label)
        try container.encodeIfPresent(inText, forKey: .inText)
    }
}

public struct ReadWord: Codable, Sendable, Equatable {
    public let runes: String
    public let transliteration: String
    public let runeKey: String
    public let candidates: [ReadCandidate]
    public let truncated: Bool

    public init(
        runes: String,
        transliteration: String,
        runeKey: String,
        candidates: [ReadCandidate],
        truncated: Bool
    ) {
        self.runes = runes
        self.transliteration = transliteration
        self.runeKey = runeKey
        self.candidates = candidates
        self.truncated = truncated
    }

    public enum CodingKeys: String, CodingKey {
        case runes
        case transliteration
        case runeKey = "rune_key"
        case candidates
        case truncated
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.runes = try container.decode(String.self, forKey: .runes)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.runeKey = try container.decode(String.self, forKey: .runeKey)
        self.candidates = try container.decode([ReadCandidate].self, forKey: .candidates)
        self.truncated = try container.decode(Bool.self, forKey: .truncated)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(runes, forKey: .runes)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(runeKey, forKey: .runeKey)
        try container.encode(candidates, forKey: .candidates)
        try container.encode(truncated, forKey: .truncated)
    }
}

public struct ReadResult: Codable, Sendable, Equatable {
    public let transliteration: String
    public let words: [ReadWord]
    public let warnings: [WarningInfo]
    public let pairing: PairingRef?
    public let rulePackVersion: String
    public let label: Label

    public init(
        transliteration: String,
        words: [ReadWord],
        warnings: [WarningInfo],
        pairing: PairingRef?,
        rulePackVersion: String,
        label: Label
    ) {
        self.transliteration = transliteration
        self.words = words
        self.warnings = warnings
        self.pairing = pairing
        self.rulePackVersion = rulePackVersion
        self.label = label
    }

    public enum CodingKeys: String, CodingKey {
        case transliteration
        case words
        case warnings
        case pairing
        case rulePackVersion = "rule_pack_version"
        case label
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.words = try container.decode([ReadWord].self, forKey: .words)
        self.warnings = try container.decode([WarningInfo].self, forKey: .warnings)
        self.pairing = try container.decodeIfPresent(PairingRef.self, forKey: .pairing)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
        self.label = try container.decode(Label.self, forKey: .label)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(words, forKey: .words)
        try container.encode(warnings, forKey: .warnings)
        try container.encode(pairing, forKey: .pairing)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
        try container.encode(label, forKey: .label)
    }
}

public struct TranslitResult: Codable, Sendable, Equatable {
    public let script: String
    public let output: String
    public let reverse: Bool
    public let rulePackVersion: String

    public init(
        script: String,
        output: String,
        reverse: Bool,
        rulePackVersion: String
    ) {
        self.script = script
        self.output = output
        self.reverse = reverse
        self.rulePackVersion = rulePackVersion
    }

    public enum CodingKeys: String, CodingKey {
        case script
        case output
        case reverse
        case rulePackVersion = "rule_pack_version"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.script = try container.decode(String.self, forKey: .script)
        self.output = try container.decode(String.self, forKey: .output)
        self.reverse = try container.decode(Bool.self, forKey: .reverse)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(script, forKey: .script)
        try container.encode(output, forKey: .output)
        try container.encode(reverse, forKey: .reverse)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
    }
}

public struct ScriptLetter: Codable, Sendable, Equatable {
    public let id: String
    public let char: String?
    public let translit: String
    public let aett: Int?
    public let sounds: [String]
    public let disputed: Bool
    public let names: [ScriptLetterName]?

    public init(
        id: String,
        char: String?,
        translit: String,
        aett: Int?,
        sounds: [String],
        disputed: Bool,
        names: [ScriptLetterName]? = nil
    ) {
        self.id = id
        self.char = char
        self.translit = translit
        self.aett = aett
        self.sounds = sounds
        self.disputed = disputed
        self.names = names
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case char
        case translit
        case aett
        case sounds
        case disputed
        case names
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.char = try container.decodeIfPresent(String.self, forKey: .char)
        self.translit = try container.decode(String.self, forKey: .translit)
        self.aett = try container.decodeIfPresent(Int.self, forKey: .aett)
        self.sounds = try container.decode([String].self, forKey: .sounds)
        self.disputed = try container.decode(Bool.self, forKey: .disputed)
        self.names = try container.decodeIfPresent([ScriptLetterName].self, forKey: .names)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(char, forKey: .char)
        try container.encode(translit, forKey: .translit)
        try container.encode(aett, forKey: .aett)
        try container.encode(sounds, forKey: .sounds)
        try container.encode(disputed, forKey: .disputed)
        try container.encodeIfPresent(names, forKey: .names)
    }
}

public struct ScriptSummary: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let rulePackVersion: String
    public let letters: [ScriptLetter]
    public let rowOrders: [String: [String]]
    public let fontNote: String?

    public init(
        id: String,
        name: String,
        rulePackVersion: String,
        letters: [ScriptLetter],
        rowOrders: [String: [String]],
        fontNote: String? = nil
    ) {
        self.id = id
        self.name = name
        self.rulePackVersion = rulePackVersion
        self.letters = letters
        self.rowOrders = rowOrders
        self.fontNote = fontNote
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case rulePackVersion = "rule_pack_version"
        case letters
        case rowOrders = "row_orders"
        case fontNote = "font_note"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
        self.letters = try container.decode([ScriptLetter].self, forKey: .letters)
        self.rowOrders = try container.decode([String: [String]].self, forKey: .rowOrders)
        self.fontNote = try container.decodeIfPresent(String.self, forKey: .fontNote)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
        try container.encode(letters, forKey: .letters)
        try container.encode(rowOrders, forKey: .rowOrders)
        try container.encodeIfPresent(fontNote, forKey: .fontNote)
    }
}

public struct ProfileSummary: Codable, Sendable, Equatable {
    public let id: String
    public let version: String
    public let target: String
    public let sources: [String]
    public let keyFamily: String?

    public init(
        id: String,
        version: String,
        target: String,
        sources: [String],
        keyFamily: String? = nil
    ) {
        self.id = id
        self.version = version
        self.target = target
        self.sources = sources
        self.keyFamily = keyFamily
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case version
        case target
        case sources
        case keyFamily = "key_family"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.version = try container.decode(String.self, forKey: .version)
        self.target = try container.decode(String.self, forKey: .target)
        self.sources = try container.decode([String].self, forKey: .sources)
        self.keyFamily = try container.decodeIfPresent(String.self, forKey: .keyFamily)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(version, forKey: .version)
        try container.encode(target, forKey: .target)
        try container.encode(sources, forKey: .sources)
        try container.encodeIfPresent(keyFamily, forKey: .keyFamily)
    }
}

public struct PairingSummary: Codable, Sendable, Equatable {
    public let id: String
    public let phonology: ProfileRef
    public let orthography: ProfileRef
    public let transliteration: ProfileRef
    public let defaultSeparator: String
    public let defaultDirection: String
    public let defaultMaxAlternatives: Int
    public let basis: BasisRef

    public init(
        id: String,
        phonology: ProfileRef,
        orthography: ProfileRef,
        transliteration: ProfileRef,
        defaultSeparator: String,
        defaultDirection: String,
        defaultMaxAlternatives: Int,
        basis: BasisRef
    ) {
        self.id = id
        self.phonology = phonology
        self.orthography = orthography
        self.transliteration = transliteration
        self.defaultSeparator = defaultSeparator
        self.defaultDirection = defaultDirection
        self.defaultMaxAlternatives = defaultMaxAlternatives
        self.basis = basis
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case phonology
        case orthography
        case transliteration
        case defaultSeparator = "default_separator"
        case defaultDirection = "default_direction"
        case defaultMaxAlternatives = "default_max_alternatives"
        case basis
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.phonology = try container.decode(ProfileRef.self, forKey: .phonology)
        self.orthography = try container.decode(ProfileRef.self, forKey: .orthography)
        self.transliteration = try container.decode(ProfileRef.self, forKey: .transliteration)
        self.defaultSeparator = try container.decode(String.self, forKey: .defaultSeparator)
        self.defaultDirection = try container.decode(String.self, forKey: .defaultDirection)
        self.defaultMaxAlternatives = try container.decode(Int.self, forKey: .defaultMaxAlternatives)
        self.basis = try container.decode(BasisRef.self, forKey: .basis)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(phonology, forKey: .phonology)
        try container.encode(orthography, forKey: .orthography)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(defaultSeparator, forKey: .defaultSeparator)
        try container.encode(defaultDirection, forKey: .defaultDirection)
        try container.encode(defaultMaxAlternatives, forKey: .defaultMaxAlternatives)
        try container.encode(basis, forKey: .basis)
    }
}

public struct ProfilesResult: Codable, Sendable, Equatable {
    public let rulePackVersion: String
    public let phonology: [ProfileSummary]
    public let orthography: [ProfileSummary]
    public let transliteration: [ProfileSummary]
    public let pairings: [PairingSummary]

    public init(
        rulePackVersion: String,
        phonology: [ProfileSummary],
        orthography: [ProfileSummary],
        transliteration: [ProfileSummary],
        pairings: [PairingSummary]
    ) {
        self.rulePackVersion = rulePackVersion
        self.phonology = phonology
        self.orthography = orthography
        self.transliteration = transliteration
        self.pairings = pairings
    }

    public enum CodingKeys: String, CodingKey {
        case rulePackVersion = "rule_pack_version"
        case phonology
        case orthography
        case transliteration
        case pairings
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
        self.phonology = try container.decode([ProfileSummary].self, forKey: .phonology)
        self.orthography = try container.decode([ProfileSummary].self, forKey: .orthography)
        self.transliteration = try container.decode([ProfileSummary].self, forKey: .transliteration)
        self.pairings = try container.decode([PairingSummary].self, forKey: .pairings)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
        try container.encode(phonology, forKey: .phonology)
        try container.encode(orthography, forKey: .orthography)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(pairings, forKey: .pairings)
    }
}

public struct PackCountsSummary: Codable, Sendable, Equatable {
    public let entries: Int
    public let senses: Int
    public let forms: Int
    public let names: Int
    public let redirects: Int
    public let etymologyLinks: Int
    public let descendants: Int

    public init(
        entries: Int,
        senses: Int,
        forms: Int,
        names: Int,
        redirects: Int,
        etymologyLinks: Int,
        descendants: Int
    ) {
        self.entries = entries
        self.senses = senses
        self.forms = forms
        self.names = names
        self.redirects = redirects
        self.etymologyLinks = etymologyLinks
        self.descendants = descendants
    }

    public enum CodingKeys: String, CodingKey {
        case entries
        case senses
        case forms
        case names
        case redirects
        case etymologyLinks = "etymology_links"
        case descendants
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entries = try container.decode(Int.self, forKey: .entries)
        self.senses = try container.decode(Int.self, forKey: .senses)
        self.forms = try container.decode(Int.self, forKey: .forms)
        self.names = try container.decode(Int.self, forKey: .names)
        self.redirects = try container.decode(Int.self, forKey: .redirects)
        self.etymologyLinks = try container.decode(Int.self, forKey: .etymologyLinks)
        self.descendants = try container.decode(Int.self, forKey: .descendants)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entries, forKey: .entries)
        try container.encode(senses, forKey: .senses)
        try container.encode(forms, forKey: .forms)
        try container.encode(names, forKey: .names)
        try container.encode(redirects, forKey: .redirects)
        try container.encode(etymologyLinks, forKey: .etymologyLinks)
        try container.encode(descendants, forKey: .descendants)
    }
}

public struct PackSourceSummary: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let licence: String
    public let url: String
    public let attribution: String

    public init(
        id: String,
        name: String,
        licence: String,
        url: String,
        attribution: String
    ) {
        self.id = id
        self.name = name
        self.licence = licence
        self.url = url
        self.attribution = attribution
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case licence
        case url
        case attribution
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.url = try container.decode(String.self, forKey: .url)
        self.attribution = try container.decode(String.self, forKey: .attribution)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(licence, forKey: .licence)
        try container.encode(url, forKey: .url)
        try container.encode(attribution, forKey: .attribution)
    }
}

public struct PackSummary: Codable, Sendable, Equatable {
    public let dataVersion: String
    public let formatMajor: Int
    public let formatMinor: Int
    public let languages: [String]
    public let licence: String
    public let attribution: String
    public let builderVersion: String
    public let alphabetRulePack: String?
    public let morphologyTablePack: String?
    public let orthographyMajors: [String: Int]
    public let counts: PackCountsSummary
    public let sources: [PackSourceSummary]
    public let corpusId: String?
    public let corpusLabel: String?

    public init(
        dataVersion: String,
        formatMajor: Int,
        formatMinor: Int,
        languages: [String],
        licence: String,
        attribution: String,
        builderVersion: String,
        alphabetRulePack: String?,
        morphologyTablePack: String?,
        orthographyMajors: [String: Int],
        counts: PackCountsSummary,
        sources: [PackSourceSummary],
        corpusId: String? = nil,
        corpusLabel: String? = nil
    ) {
        self.dataVersion = dataVersion
        self.formatMajor = formatMajor
        self.formatMinor = formatMinor
        self.languages = languages
        self.licence = licence
        self.attribution = attribution
        self.builderVersion = builderVersion
        self.alphabetRulePack = alphabetRulePack
        self.morphologyTablePack = morphologyTablePack
        self.orthographyMajors = orthographyMajors
        self.counts = counts
        self.sources = sources
        self.corpusId = corpusId
        self.corpusLabel = corpusLabel
    }

    public enum CodingKeys: String, CodingKey {
        case dataVersion = "data_version"
        case formatMajor = "format_major"
        case formatMinor = "format_minor"
        case languages
        case licence
        case attribution
        case builderVersion = "builder_version"
        case alphabetRulePack = "alphabet_rule_pack"
        case morphologyTablePack = "morphology_table_pack"
        case orthographyMajors = "orthography_majors"
        case counts
        case sources
        case corpusId = "corpus_id"
        case corpusLabel = "corpus_label"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.formatMajor = try container.decode(Int.self, forKey: .formatMajor)
        self.formatMinor = try container.decode(Int.self, forKey: .formatMinor)
        self.languages = try container.decode([String].self, forKey: .languages)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.attribution = try container.decode(String.self, forKey: .attribution)
        self.builderVersion = try container.decode(String.self, forKey: .builderVersion)
        self.alphabetRulePack = try container.decodeIfPresent(String.self, forKey: .alphabetRulePack)
        self.morphologyTablePack = try container.decodeIfPresent(String.self, forKey: .morphologyTablePack)
        self.orthographyMajors = try container.decode([String: Int].self, forKey: .orthographyMajors)
        self.counts = try container.decode(PackCountsSummary.self, forKey: .counts)
        self.sources = try container.decode([PackSourceSummary].self, forKey: .sources)
        self.corpusId = try container.decodeIfPresent(String.self, forKey: .corpusId)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encode(formatMajor, forKey: .formatMajor)
        try container.encode(formatMinor, forKey: .formatMinor)
        try container.encode(languages, forKey: .languages)
        try container.encode(licence, forKey: .licence)
        try container.encode(attribution, forKey: .attribution)
        try container.encode(builderVersion, forKey: .builderVersion)
        try container.encode(alphabetRulePack, forKey: .alphabetRulePack)
        try container.encode(morphologyTablePack, forKey: .morphologyTablePack)
        try container.encode(orthographyMajors, forKey: .orthographyMajors)
        try container.encode(counts, forKey: .counts)
        try container.encode(sources, forKey: .sources)
        try container.encodeIfPresent(corpusId, forKey: .corpusId)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
    }
}

public struct InfoResult: Codable, Sendable, Equatable {
    public let sdkVersion: String
    public let alphabetVersion: String
    public let morphologyVersion: String
    public let prosodyVersion: String
    public let lexiconVersion: String
    public let alphabetRulePackVersion: String
    public let morphologyTablePackVersion: String
    public let prosodyRulePackVersion: String
    public let packs: [PackSummary]
    public let inscriptionsPack: InscriptionsPackSummary?
    public let warnings: [String]
    public let licences: [String]
    public let attribution: [String]
    public let inscriptionsPacks: [InscriptionsPackSummary]?
    public let runeLorePack: RuneLoreMeta?

    public init(
        sdkVersion: String,
        alphabetVersion: String,
        morphologyVersion: String,
        prosodyVersion: String,
        lexiconVersion: String,
        alphabetRulePackVersion: String,
        morphologyTablePackVersion: String,
        prosodyRulePackVersion: String,
        packs: [PackSummary],
        inscriptionsPack: InscriptionsPackSummary? = nil,
        warnings: [String],
        licences: [String],
        attribution: [String],
        inscriptionsPacks: [InscriptionsPackSummary]? = nil,
        runeLorePack: RuneLoreMeta? = nil
    ) {
        self.sdkVersion = sdkVersion
        self.alphabetVersion = alphabetVersion
        self.morphologyVersion = morphologyVersion
        self.prosodyVersion = prosodyVersion
        self.lexiconVersion = lexiconVersion
        self.alphabetRulePackVersion = alphabetRulePackVersion
        self.morphologyTablePackVersion = morphologyTablePackVersion
        self.prosodyRulePackVersion = prosodyRulePackVersion
        self.packs = packs
        self.inscriptionsPack = inscriptionsPack
        self.warnings = warnings
        self.licences = licences
        self.attribution = attribution
        self.inscriptionsPacks = inscriptionsPacks
        self.runeLorePack = runeLorePack
    }

    public enum CodingKeys: String, CodingKey {
        case sdkVersion = "sdk_version"
        case alphabetVersion = "alphabet_version"
        case morphologyVersion = "morphology_version"
        case prosodyVersion = "prosody_version"
        case lexiconVersion = "lexicon_version"
        case alphabetRulePackVersion = "alphabet_rule_pack_version"
        case morphologyTablePackVersion = "morphology_table_pack_version"
        case prosodyRulePackVersion = "prosody_rule_pack_version"
        case packs
        case inscriptionsPack = "inscriptions_pack"
        case warnings
        case licences
        case attribution
        case inscriptionsPacks = "inscriptions_packs"
        case runeLorePack = "rune_lore_pack"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.sdkVersion = try container.decode(String.self, forKey: .sdkVersion)
        self.alphabetVersion = try container.decode(String.self, forKey: .alphabetVersion)
        self.morphologyVersion = try container.decode(String.self, forKey: .morphologyVersion)
        self.prosodyVersion = try container.decode(String.self, forKey: .prosodyVersion)
        self.lexiconVersion = try container.decode(String.self, forKey: .lexiconVersion)
        self.alphabetRulePackVersion = try container.decode(String.self, forKey: .alphabetRulePackVersion)
        self.morphologyTablePackVersion = try container.decode(String.self, forKey: .morphologyTablePackVersion)
        self.prosodyRulePackVersion = try container.decode(String.self, forKey: .prosodyRulePackVersion)
        self.packs = try container.decode([PackSummary].self, forKey: .packs)
        self.inscriptionsPack = try container.decodeIfPresent(InscriptionsPackSummary.self, forKey: .inscriptionsPack)
        self.warnings = try container.decode([String].self, forKey: .warnings)
        self.licences = try container.decode([String].self, forKey: .licences)
        self.attribution = try container.decode([String].self, forKey: .attribution)
        self.inscriptionsPacks = try container.decodeIfPresent([InscriptionsPackSummary].self, forKey: .inscriptionsPacks)
        self.runeLorePack = try container.decodeIfPresent(RuneLoreMeta.self, forKey: .runeLorePack)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sdkVersion, forKey: .sdkVersion)
        try container.encode(alphabetVersion, forKey: .alphabetVersion)
        try container.encode(morphologyVersion, forKey: .morphologyVersion)
        try container.encode(prosodyVersion, forKey: .prosodyVersion)
        try container.encode(lexiconVersion, forKey: .lexiconVersion)
        try container.encode(alphabetRulePackVersion, forKey: .alphabetRulePackVersion)
        try container.encode(morphologyTablePackVersion, forKey: .morphologyTablePackVersion)
        try container.encode(prosodyRulePackVersion, forKey: .prosodyRulePackVersion)
        try container.encode(packs, forKey: .packs)
        try container.encodeIfPresent(inscriptionsPack, forKey: .inscriptionsPack)
        try container.encode(warnings, forKey: .warnings)
        try container.encode(licences, forKey: .licences)
        try container.encode(attribution, forKey: .attribution)
        try container.encodeIfPresent(inscriptionsPacks, forKey: .inscriptionsPacks)
        try container.encodeIfPresent(runeLorePack, forKey: .runeLorePack)
    }
}

public struct DataExtractResult: Codable, Sendable, Equatable {
    public let language: String
    public let output: String
    public let totalRead: Int
    public let matchedRecords: Int
    public let extractSha256: String
    public let extractContentSha256: String

    public init(
        language: String,
        output: String,
        totalRead: Int,
        matchedRecords: Int,
        extractSha256: String,
        extractContentSha256: String
    ) {
        self.language = language
        self.output = output
        self.totalRead = totalRead
        self.matchedRecords = matchedRecords
        self.extractSha256 = extractSha256
        self.extractContentSha256 = extractContentSha256
    }

    public enum CodingKeys: String, CodingKey {
        case language
        case output
        case totalRead = "total_read"
        case matchedRecords = "matched_records"
        case extractSha256 = "extract_sha256"
        case extractContentSha256 = "extract_content_sha256"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decode(String.self, forKey: .language)
        self.output = try container.decode(String.self, forKey: .output)
        self.totalRead = try container.decode(Int.self, forKey: .totalRead)
        self.matchedRecords = try container.decode(Int.self, forKey: .matchedRecords)
        self.extractSha256 = try container.decode(String.self, forKey: .extractSha256)
        self.extractContentSha256 = try container.decode(String.self, forKey: .extractContentSha256)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(language, forKey: .language)
        try container.encode(output, forKey: .output)
        try container.encode(totalRead, forKey: .totalRead)
        try container.encode(matchedRecords, forKey: .matchedRecords)
        try container.encode(extractSha256, forKey: .extractSha256)
        try container.encode(extractContentSha256, forKey: .extractContentSha256)
    }
}

public struct DataInstallResult: Codable, Sendable, Equatable {
    public let dataVersion: String
    public let languages: [String]
    public let path: String
    public let sha256: String
    public let signed: Bool
    public let replaced: [String]
    public let corpusId: String?
    public let corpusLabel: String?

    public init(
        dataVersion: String,
        languages: [String],
        path: String,
        sha256: String,
        signed: Bool,
        replaced: [String],
        corpusId: String? = nil,
        corpusLabel: String? = nil
    ) {
        self.dataVersion = dataVersion
        self.languages = languages
        self.path = path
        self.sha256 = sha256
        self.signed = signed
        self.replaced = replaced
        self.corpusId = corpusId
        self.corpusLabel = corpusLabel
    }

    public enum CodingKeys: String, CodingKey {
        case dataVersion = "data_version"
        case languages
        case path
        case sha256
        case signed
        case replaced
        case corpusId = "corpus_id"
        case corpusLabel = "corpus_label"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.languages = try container.decode([String].self, forKey: .languages)
        self.path = try container.decode(String.self, forKey: .path)
        self.sha256 = try container.decode(String.self, forKey: .sha256)
        self.signed = try container.decode(Bool.self, forKey: .signed)
        self.replaced = try container.decode([String].self, forKey: .replaced)
        self.corpusId = try container.decodeIfPresent(String.self, forKey: .corpusId)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encode(languages, forKey: .languages)
        try container.encode(path, forKey: .path)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(signed, forKey: .signed)
        try container.encode(replaced, forKey: .replaced)
        try container.encodeIfPresent(corpusId, forKey: .corpusId)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
    }
}

public struct BuildLexiconResult: Codable, Sendable, Equatable {
    public let mode: String
    public let dataVersion: String
    public let language: String
    public let packPath: String
    public let packSha256: String
    public let manifestPath: String
    public let sha256sumsPath: String
    public let idMapPath: String?
    public let reportJsonPath: String
    public let reportMdPath: String
    public let entries: Int
    public let senses: Int
    public let forms: Int
    public let blockingErrors: Int

    public init(
        mode: String,
        dataVersion: String,
        language: String,
        packPath: String,
        packSha256: String,
        manifestPath: String,
        sha256sumsPath: String,
        idMapPath: String?,
        reportJsonPath: String,
        reportMdPath: String,
        entries: Int,
        senses: Int,
        forms: Int,
        blockingErrors: Int
    ) {
        self.mode = mode
        self.dataVersion = dataVersion
        self.language = language
        self.packPath = packPath
        self.packSha256 = packSha256
        self.manifestPath = manifestPath
        self.sha256sumsPath = sha256sumsPath
        self.idMapPath = idMapPath
        self.reportJsonPath = reportJsonPath
        self.reportMdPath = reportMdPath
        self.entries = entries
        self.senses = senses
        self.forms = forms
        self.blockingErrors = blockingErrors
    }

    public enum CodingKeys: String, CodingKey {
        case mode
        case dataVersion = "data_version"
        case language
        case packPath = "pack_path"
        case packSha256 = "pack_sha256"
        case manifestPath = "manifest_path"
        case sha256sumsPath = "sha256sums_path"
        case idMapPath = "id_map_path"
        case reportJsonPath = "report_json_path"
        case reportMdPath = "report_md_path"
        case entries
        case senses
        case forms
        case blockingErrors = "blocking_errors"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.mode = try container.decode(String.self, forKey: .mode)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.language = try container.decode(String.self, forKey: .language)
        self.packPath = try container.decode(String.self, forKey: .packPath)
        self.packSha256 = try container.decode(String.self, forKey: .packSha256)
        self.manifestPath = try container.decode(String.self, forKey: .manifestPath)
        self.sha256sumsPath = try container.decode(String.self, forKey: .sha256sumsPath)
        self.idMapPath = try container.decodeIfPresent(String.self, forKey: .idMapPath)
        self.reportJsonPath = try container.decode(String.self, forKey: .reportJsonPath)
        self.reportMdPath = try container.decode(String.self, forKey: .reportMdPath)
        self.entries = try container.decode(Int.self, forKey: .entries)
        self.senses = try container.decode(Int.self, forKey: .senses)
        self.forms = try container.decode(Int.self, forKey: .forms)
        self.blockingErrors = try container.decode(Int.self, forKey: .blockingErrors)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(mode, forKey: .mode)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encode(language, forKey: .language)
        try container.encode(packPath, forKey: .packPath)
        try container.encode(packSha256, forKey: .packSha256)
        try container.encode(manifestPath, forKey: .manifestPath)
        try container.encode(sha256sumsPath, forKey: .sha256sumsPath)
        try container.encode(idMapPath, forKey: .idMapPath)
        try container.encode(reportJsonPath, forKey: .reportJsonPath)
        try container.encode(reportMdPath, forKey: .reportMdPath)
        try container.encode(entries, forKey: .entries)
        try container.encode(senses, forKey: .senses)
        try container.encode(forms, forKey: .forms)
        try container.encode(blockingErrors, forKey: .blockingErrors)
    }
}

public struct ValidateResult: Codable, Sendable, Equatable {
    public let path: String
    public let checked: [String]

    public init(path: String, checked: [String]) {
        self.path = path
        self.checked = checked
    }

    public enum CodingKeys: String, CodingKey {
        case path
        case checked
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.path = try container.decode(String.self, forKey: .path)
        self.checked = try container.decode([String].self, forKey: .checked)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(path, forKey: .path)
        try container.encode(checked, forKey: .checked)
    }
}

public struct BuildInscriptionsResult: Codable, Sendable, Equatable {
    public let dataVersion: String
    public let lexiconVersion: String
    public let format: String
    public let packPath: String
    public let packSha256: String
    public let manifestPath: String?
    public let reportJsonPath: String
    public let reportMdPath: String
    public let sha256sumsPath: String
    public let inscriptions: Int
    public let tokens: Int
    public let acceptedDirect: Int
    public let acceptedCompound: Int
    public let strippedProposed: Int
    public let attestedEntries: Int
    public let exemptTokensByReason: [String: Int]
    public let unconvertibleTokens: Int
    public let corpusId: String?
    public let corpusLabel: String?

    public init(
        dataVersion: String,
        lexiconVersion: String,
        format: String,
        packPath: String,
        packSha256: String,
        manifestPath: String? = nil,
        reportJsonPath: String,
        reportMdPath: String,
        sha256sumsPath: String,
        inscriptions: Int,
        tokens: Int,
        acceptedDirect: Int,
        acceptedCompound: Int,
        strippedProposed: Int,
        attestedEntries: Int,
        exemptTokensByReason: [String: Int],
        unconvertibleTokens: Int,
        corpusId: String? = nil,
        corpusLabel: String? = nil
    ) {
        self.dataVersion = dataVersion
        self.lexiconVersion = lexiconVersion
        self.format = format
        self.packPath = packPath
        self.packSha256 = packSha256
        self.manifestPath = manifestPath
        self.reportJsonPath = reportJsonPath
        self.reportMdPath = reportMdPath
        self.sha256sumsPath = sha256sumsPath
        self.inscriptions = inscriptions
        self.tokens = tokens
        self.acceptedDirect = acceptedDirect
        self.acceptedCompound = acceptedCompound
        self.strippedProposed = strippedProposed
        self.attestedEntries = attestedEntries
        self.exemptTokensByReason = exemptTokensByReason
        self.unconvertibleTokens = unconvertibleTokens
        self.corpusId = corpusId
        self.corpusLabel = corpusLabel
    }

    public enum CodingKeys: String, CodingKey {
        case dataVersion = "data_version"
        case lexiconVersion = "lexicon_version"
        case format
        case packPath = "pack_path"
        case packSha256 = "pack_sha256"
        case manifestPath = "manifest_path"
        case reportJsonPath = "report_json_path"
        case reportMdPath = "report_md_path"
        case sha256sumsPath = "sha256sums_path"
        case inscriptions
        case tokens
        case acceptedDirect = "accepted_direct"
        case acceptedCompound = "accepted_compound"
        case strippedProposed = "stripped_proposed"
        case attestedEntries = "attested_entries"
        case exemptTokensByReason = "exempt_tokens_by_reason"
        case unconvertibleTokens = "unconvertible_tokens"
        case corpusId = "corpus_id"
        case corpusLabel = "corpus_label"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.lexiconVersion = try container.decode(String.self, forKey: .lexiconVersion)
        self.format = try container.decode(String.self, forKey: .format)
        self.packPath = try container.decode(String.self, forKey: .packPath)
        self.packSha256 = try container.decode(String.self, forKey: .packSha256)
        self.manifestPath = try container.decodeIfPresent(String.self, forKey: .manifestPath)
        self.reportJsonPath = try container.decode(String.self, forKey: .reportJsonPath)
        self.reportMdPath = try container.decode(String.self, forKey: .reportMdPath)
        self.sha256sumsPath = try container.decode(String.self, forKey: .sha256sumsPath)
        self.inscriptions = try container.decode(Int.self, forKey: .inscriptions)
        self.tokens = try container.decode(Int.self, forKey: .tokens)
        self.acceptedDirect = try container.decode(Int.self, forKey: .acceptedDirect)
        self.acceptedCompound = try container.decode(Int.self, forKey: .acceptedCompound)
        self.strippedProposed = try container.decode(Int.self, forKey: .strippedProposed)
        self.attestedEntries = try container.decode(Int.self, forKey: .attestedEntries)
        self.exemptTokensByReason = try container.decode([String: Int].self, forKey: .exemptTokensByReason)
        self.unconvertibleTokens = try container.decode(Int.self, forKey: .unconvertibleTokens)
        self.corpusId = try container.decodeIfPresent(String.self, forKey: .corpusId)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encode(lexiconVersion, forKey: .lexiconVersion)
        try container.encode(format, forKey: .format)
        try container.encode(packPath, forKey: .packPath)
        try container.encode(packSha256, forKey: .packSha256)
        try container.encodeIfPresent(manifestPath, forKey: .manifestPath)
        try container.encode(reportJsonPath, forKey: .reportJsonPath)
        try container.encode(reportMdPath, forKey: .reportMdPath)
        try container.encode(sha256sumsPath, forKey: .sha256sumsPath)
        try container.encode(inscriptions, forKey: .inscriptions)
        try container.encode(tokens, forKey: .tokens)
        try container.encode(acceptedDirect, forKey: .acceptedDirect)
        try container.encode(acceptedCompound, forKey: .acceptedCompound)
        try container.encode(strippedProposed, forKey: .strippedProposed)
        try container.encode(attestedEntries, forKey: .attestedEntries)
        try container.encode(exemptTokensByReason, forKey: .exemptTokensByReason)
        try container.encode(unconvertibleTokens, forKey: .unconvertibleTokens)
        try container.encodeIfPresent(corpusId, forKey: .corpusId)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
    }
}

public struct DiffCounts: Codable, Sendable, Equatable {
    public let entries: Int
    public let senses: Int
    public let forms: Int
    public let names: Int
    public let redirects: Int
    public let addedEntries: Int
    public let removedEntries: Int
    public let changedEntries: Int

    public init(
        entries: Int,
        senses: Int,
        forms: Int,
        names: Int,
        redirects: Int,
        addedEntries: Int,
        removedEntries: Int,
        changedEntries: Int
    ) {
        self.entries = entries
        self.senses = senses
        self.forms = forms
        self.names = names
        self.redirects = redirects
        self.addedEntries = addedEntries
        self.removedEntries = removedEntries
        self.changedEntries = changedEntries
    }

    public enum CodingKeys: String, CodingKey {
        case entries
        case senses
        case forms
        case names
        case redirects
        case addedEntries = "added_entries"
        case removedEntries = "removed_entries"
        case changedEntries = "changed_entries"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entries = try container.decode(Int.self, forKey: .entries)
        self.senses = try container.decode(Int.self, forKey: .senses)
        self.forms = try container.decode(Int.self, forKey: .forms)
        self.names = try container.decode(Int.self, forKey: .names)
        self.redirects = try container.decode(Int.self, forKey: .redirects)
        self.addedEntries = try container.decode(Int.self, forKey: .addedEntries)
        self.removedEntries = try container.decode(Int.self, forKey: .removedEntries)
        self.changedEntries = try container.decode(Int.self, forKey: .changedEntries)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entries, forKey: .entries)
        try container.encode(senses, forKey: .senses)
        try container.encode(forms, forKey: .forms)
        try container.encode(names, forKey: .names)
        try container.encode(redirects, forKey: .redirects)
        try container.encode(addedEntries, forKey: .addedEntries)
        try container.encode(removedEntries, forKey: .removedEntries)
        try container.encode(changedEntries, forKey: .changedEntries)
    }
}

public struct DiffResult: Codable, Sendable, Equatable {
    public let dataVersion: String
    public let previousDataVersion: String?
    public let alphabetRulePack: String?
    public let counts: DiffCounts
    public let newIds: [String]
    public let removedIds: [String]
    public let retiredIds: [String]
    public let redirectedIds: [[String]]?
    public let unmatchedIds: [String]?
    public let pendingRecords: [String]?
    public let ambiguousRecords: [String]?
    public let unmappedRecords: [[String: JSONValue]]?
    public let withoutClass: [String]?
    public let unmappedClasses: [[String]]?
    public let needsOverrideReview: [String]?
    public let staleChanges: [String]?
    public let unreviewedChanges: [String]?
    public let unsourcedChanges: [String]?
    public let acceptedFormDifferences: Int?
    public let formDifferences: [[String: JSONValue]]?
    public let spellingChanges: [[String: JSONValue]]?
    public let changedFields: [[String: JSONValue]]?
    public let diagnostics: [[String: JSONValue]]?
    public let diagnosticCounts: [String: Int]?
    public let errors: [[String: JSONValue]]?
    public let errorCounts: [String: Int]?
    public let skippedWiktionaryCells: [[String: JSONValue]]?
    public let sourceDateUpdates: [[String: JSONValue]]?
    public let suffixOnlyWiktionaryCells: [String]?
    public let uncomparedVerbSlots: [String]?
    public let unmappedWiktionaryTags: [String: Int]?
    public let wiktionaryMorphologyNotes: [[String: JSONValue]]?
    public let corpusId: String?
    public let corpusLabel: String?

    public init(
        dataVersion: String,
        previousDataVersion: String? = nil,
        alphabetRulePack: String? = nil,
        counts: DiffCounts,
        newIds: [String],
        removedIds: [String],
        retiredIds: [String],
        redirectedIds: [[String]]? = nil,
        unmatchedIds: [String]? = nil,
        pendingRecords: [String]? = nil,
        ambiguousRecords: [String]? = nil,
        unmappedRecords: [[String: JSONValue]]? = nil,
        withoutClass: [String]? = nil,
        unmappedClasses: [[String]]? = nil,
        needsOverrideReview: [String]? = nil,
        staleChanges: [String]? = nil,
        unreviewedChanges: [String]? = nil,
        unsourcedChanges: [String]? = nil,
        acceptedFormDifferences: Int? = nil,
        formDifferences: [[String: JSONValue]]? = nil,
        spellingChanges: [[String: JSONValue]]? = nil,
        changedFields: [[String: JSONValue]]? = nil,
        diagnostics: [[String: JSONValue]]? = nil,
        diagnosticCounts: [String: Int]? = nil,
        errors: [[String: JSONValue]]? = nil,
        errorCounts: [String: Int]? = nil,
        skippedWiktionaryCells: [[String: JSONValue]]? = nil,
        sourceDateUpdates: [[String: JSONValue]]? = nil,
        suffixOnlyWiktionaryCells: [String]? = nil,
        uncomparedVerbSlots: [String]? = nil,
        unmappedWiktionaryTags: [String: Int]? = nil,
        wiktionaryMorphologyNotes: [[String: JSONValue]]? = nil,
        corpusId: String? = nil,
        corpusLabel: String? = nil
    ) {
        self.dataVersion = dataVersion
        self.previousDataVersion = previousDataVersion
        self.alphabetRulePack = alphabetRulePack
        self.counts = counts
        self.newIds = newIds
        self.removedIds = removedIds
        self.retiredIds = retiredIds
        self.redirectedIds = redirectedIds
        self.unmatchedIds = unmatchedIds
        self.pendingRecords = pendingRecords
        self.ambiguousRecords = ambiguousRecords
        self.unmappedRecords = unmappedRecords
        self.withoutClass = withoutClass
        self.unmappedClasses = unmappedClasses
        self.needsOverrideReview = needsOverrideReview
        self.staleChanges = staleChanges
        self.unreviewedChanges = unreviewedChanges
        self.unsourcedChanges = unsourcedChanges
        self.acceptedFormDifferences = acceptedFormDifferences
        self.formDifferences = formDifferences
        self.spellingChanges = spellingChanges
        self.changedFields = changedFields
        self.diagnostics = diagnostics
        self.diagnosticCounts = diagnosticCounts
        self.errors = errors
        self.errorCounts = errorCounts
        self.skippedWiktionaryCells = skippedWiktionaryCells
        self.sourceDateUpdates = sourceDateUpdates
        self.suffixOnlyWiktionaryCells = suffixOnlyWiktionaryCells
        self.uncomparedVerbSlots = uncomparedVerbSlots
        self.unmappedWiktionaryTags = unmappedWiktionaryTags
        self.wiktionaryMorphologyNotes = wiktionaryMorphologyNotes
        self.corpusId = corpusId
        self.corpusLabel = corpusLabel
    }

    public enum CodingKeys: String, CodingKey {
        case dataVersion = "data_version"
        case previousDataVersion = "previous_data_version"
        case alphabetRulePack = "alphabet_rule_pack"
        case counts
        case newIds = "new_ids"
        case removedIds = "removed_ids"
        case retiredIds = "retired_ids"
        case redirectedIds = "redirected_ids"
        case unmatchedIds = "unmatched_ids"
        case pendingRecords = "pending_records"
        case ambiguousRecords = "ambiguous_records"
        case unmappedRecords = "unmapped_records"
        case withoutClass = "without_class"
        case unmappedClasses = "unmapped_classes"
        case needsOverrideReview = "needs_override_review"
        case staleChanges = "stale_changes"
        case unreviewedChanges = "unreviewed_changes"
        case unsourcedChanges = "unsourced_changes"
        case acceptedFormDifferences = "accepted_form_differences"
        case formDifferences = "form_differences"
        case spellingChanges = "spelling_changes"
        case changedFields = "changed_fields"
        case diagnostics
        case diagnosticCounts = "diagnostic_counts"
        case errors
        case errorCounts = "error_counts"
        case skippedWiktionaryCells = "skipped_wiktionary_cells"
        case sourceDateUpdates = "source_date_updates"
        case suffixOnlyWiktionaryCells = "suffix_only_wiktionary_cells"
        case uncomparedVerbSlots = "uncompared_verb_slots"
        case unmappedWiktionaryTags = "unmapped_wiktionary_tags"
        case wiktionaryMorphologyNotes = "wiktionary_morphology_notes"
        case corpusId = "corpus_id"
        case corpusLabel = "corpus_label"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.previousDataVersion = try container.decodeIfPresent(String.self, forKey: .previousDataVersion)
        self.alphabetRulePack = try container.decodeIfPresent(String.self, forKey: .alphabetRulePack)
        self.counts = try container.decode(DiffCounts.self, forKey: .counts)
        self.newIds = try container.decode([String].self, forKey: .newIds)
        self.removedIds = try container.decode([String].self, forKey: .removedIds)
        self.retiredIds = try container.decode([String].self, forKey: .retiredIds)
        self.redirectedIds = try container.decodeIfPresent([[String]].self, forKey: .redirectedIds)
        self.unmatchedIds = try container.decodeIfPresent([String].self, forKey: .unmatchedIds)
        self.pendingRecords = try container.decodeIfPresent([String].self, forKey: .pendingRecords)
        self.ambiguousRecords = try container.decodeIfPresent([String].self, forKey: .ambiguousRecords)
        self.unmappedRecords = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .unmappedRecords)
        self.withoutClass = try container.decodeIfPresent([String].self, forKey: .withoutClass)
        self.unmappedClasses = try container.decodeIfPresent([[String]].self, forKey: .unmappedClasses)
        self.needsOverrideReview = try container.decodeIfPresent([String].self, forKey: .needsOverrideReview)
        self.staleChanges = try container.decodeIfPresent([String].self, forKey: .staleChanges)
        self.unreviewedChanges = try container.decodeIfPresent([String].self, forKey: .unreviewedChanges)
        self.unsourcedChanges = try container.decodeIfPresent([String].self, forKey: .unsourcedChanges)
        self.acceptedFormDifferences = try container.decodeIfPresent(Int.self, forKey: .acceptedFormDifferences)
        self.formDifferences = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .formDifferences)
        self.spellingChanges = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .spellingChanges)
        self.changedFields = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .changedFields)
        self.diagnostics = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .diagnostics)
        self.diagnosticCounts = try container.decodeIfPresent([String: Int].self, forKey: .diagnosticCounts)
        self.errors = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .errors)
        self.errorCounts = try container.decodeIfPresent([String: Int].self, forKey: .errorCounts)
        self.skippedWiktionaryCells = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .skippedWiktionaryCells)
        self.sourceDateUpdates = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .sourceDateUpdates)
        self.suffixOnlyWiktionaryCells = try container.decodeIfPresent([String].self, forKey: .suffixOnlyWiktionaryCells)
        self.uncomparedVerbSlots = try container.decodeIfPresent([String].self, forKey: .uncomparedVerbSlots)
        self.unmappedWiktionaryTags = try container.decodeIfPresent([String: Int].self, forKey: .unmappedWiktionaryTags)
        self.wiktionaryMorphologyNotes = try container.decodeIfPresent([[String: JSONValue]].self, forKey: .wiktionaryMorphologyNotes)
        self.corpusId = try container.decodeIfPresent(String.self, forKey: .corpusId)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encodeIfPresent(previousDataVersion, forKey: .previousDataVersion)
        try container.encodeIfPresent(alphabetRulePack, forKey: .alphabetRulePack)
        try container.encode(counts, forKey: .counts)
        try container.encode(newIds, forKey: .newIds)
        try container.encode(removedIds, forKey: .removedIds)
        try container.encode(retiredIds, forKey: .retiredIds)
        try container.encodeIfPresent(redirectedIds, forKey: .redirectedIds)
        try container.encodeIfPresent(unmatchedIds, forKey: .unmatchedIds)
        try container.encodeIfPresent(pendingRecords, forKey: .pendingRecords)
        try container.encodeIfPresent(ambiguousRecords, forKey: .ambiguousRecords)
        try container.encodeIfPresent(unmappedRecords, forKey: .unmappedRecords)
        try container.encodeIfPresent(withoutClass, forKey: .withoutClass)
        try container.encodeIfPresent(unmappedClasses, forKey: .unmappedClasses)
        try container.encodeIfPresent(needsOverrideReview, forKey: .needsOverrideReview)
        try container.encodeIfPresent(staleChanges, forKey: .staleChanges)
        try container.encodeIfPresent(unreviewedChanges, forKey: .unreviewedChanges)
        try container.encodeIfPresent(unsourcedChanges, forKey: .unsourcedChanges)
        try container.encodeIfPresent(acceptedFormDifferences, forKey: .acceptedFormDifferences)
        try container.encodeIfPresent(formDifferences, forKey: .formDifferences)
        try container.encodeIfPresent(spellingChanges, forKey: .spellingChanges)
        try container.encodeIfPresent(changedFields, forKey: .changedFields)
        try container.encodeIfPresent(diagnostics, forKey: .diagnostics)
        try container.encodeIfPresent(diagnosticCounts, forKey: .diagnosticCounts)
        try container.encodeIfPresent(errors, forKey: .errors)
        try container.encodeIfPresent(errorCounts, forKey: .errorCounts)
        try container.encodeIfPresent(skippedWiktionaryCells, forKey: .skippedWiktionaryCells)
        try container.encodeIfPresent(sourceDateUpdates, forKey: .sourceDateUpdates)
        try container.encodeIfPresent(suffixOnlyWiktionaryCells, forKey: .suffixOnlyWiktionaryCells)
        try container.encodeIfPresent(uncomparedVerbSlots, forKey: .uncomparedVerbSlots)
        try container.encodeIfPresent(unmappedWiktionaryTags, forKey: .unmappedWiktionaryTags)
        try container.encodeIfPresent(wiktionaryMorphologyNotes, forKey: .wiktionaryMorphologyNotes)
        try container.encodeIfPresent(corpusId, forKey: .corpusId)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
    }
}

public struct SignItem: Codable, Sendable, Equatable {
    public let file: String
    public let signature: String

    public init(file: String, signature: String) {
        self.file = file
        self.signature = signature
    }

    public enum CodingKeys: String, CodingKey {
        case file
        case signature
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.file = try container.decode(String.self, forKey: .file)
        self.signature = try container.decode(String.self, forKey: .signature)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(file, forKey: .file)
        try container.encode(signature, forKey: .signature)
    }
}

public struct SignResult: Codable, Sendable, Equatable {
    public let signed: [SignItem]

    public init(signed: [SignItem]) {
        self.signed = signed
    }

    public enum CodingKeys: String, CodingKey {
        case signed
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.signed = try container.decode([SignItem].self, forKey: .signed)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(signed, forKey: .signed)
    }
}

public struct VerifyResult: Codable, Sendable, Equatable {
    public let file: String
    public let signature: String?
    public let kind: String
    public let unsigned: Bool
    public let trustedComment: String?
    public let verifiedPacks: [String]
    public let skippedPacks: [String]

    public init(
        file: String,
        signature: String?,
        kind: String,
        unsigned: Bool,
        trustedComment: String?,
        verifiedPacks: [String],
        skippedPacks: [String]
    ) {
        self.file = file
        self.signature = signature
        self.kind = kind
        self.unsigned = unsigned
        self.trustedComment = trustedComment
        self.verifiedPacks = verifiedPacks
        self.skippedPacks = skippedPacks
    }

    public enum CodingKeys: String, CodingKey {
        case file
        case signature
        case kind
        case unsigned
        case trustedComment = "trusted_comment"
        case verifiedPacks = "verified_packs"
        case skippedPacks = "skipped_packs"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.file = try container.decode(String.self, forKey: .file)
        self.signature = try container.decodeIfPresent(String.self, forKey: .signature)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.unsigned = try container.decode(Bool.self, forKey: .unsigned)
        self.trustedComment = try container.decodeIfPresent(String.self, forKey: .trustedComment)
        self.verifiedPacks = try container.decode([String].self, forKey: .verifiedPacks)
        self.skippedPacks = try container.decode([String].self, forKey: .skippedPacks)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(file, forKey: .file)
        try container.encode(signature, forKey: .signature)
        try container.encode(kind, forKey: .kind)
        try container.encode(unsigned, forKey: .unsigned)
        try container.encode(trustedComment, forKey: .trustedComment)
        try container.encode(verifiedPacks, forKey: .verifiedPacks)
        try container.encode(skippedPacks, forKey: .skippedPacks)
    }
}

public struct VectorsSummaryResult: Codable, Sendable, Equatable {
    public let suites: Int
    public let cases: Int
    public let files: [String]

    public init(
        suites: Int,
        cases: Int,
        files: [String]
    ) {
        self.suites = suites
        self.cases = cases
        self.files = files
    }

    public enum CodingKeys: String, CodingKey {
        case suites
        case cases
        case files
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.suites = try container.decode(Int.self, forKey: .suites)
        self.cases = try container.decode(Int.self, forKey: .cases)
        self.files = try container.decode([String].self, forKey: .files)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(suites, forKey: .suites)
        try container.encode(cases, forKey: .cases)
        try container.encode(files, forKey: .files)
    }
}

public struct EtymologyStep: Codable, Sendable, Equatable {
    public let entry: EntrySummary
    public let depth: Int
    public let viaRelation: String?
    public let text: String?
    public let links: [EtymologyLink]
    public let descendants: [DescendantNode]

    public init(
        entry: EntrySummary,
        depth: Int,
        viaRelation: String?,
        text: String?,
        links: [EtymologyLink],
        descendants: [DescendantNode]
    ) {
        self.entry = entry
        self.depth = depth
        self.viaRelation = viaRelation
        self.text = text
        self.links = links
        self.descendants = descendants
    }

    public enum CodingKeys: String, CodingKey {
        case entry
        case depth
        case viaRelation = "via_relation"
        case text
        case links
        case descendants
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entry = try container.decode(EntrySummary.self, forKey: .entry)
        self.depth = try container.decode(Int.self, forKey: .depth)
        self.viaRelation = try container.decodeIfPresent(String.self, forKey: .viaRelation)
        self.text = try container.decodeIfPresent(String.self, forKey: .text)
        self.links = try container.decode([EtymologyLink].self, forKey: .links)
        self.descendants = try container.decode([DescendantNode].self, forKey: .descendants)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entry, forKey: .entry)
        try container.encode(depth, forKey: .depth)
        try container.encode(viaRelation, forKey: .viaRelation)
        try container.encode(text, forKey: .text)
        try container.encode(links, forKey: .links)
        try container.encode(descendants, forKey: .descendants)
    }
}

public struct EtymologyResult: Codable, Sendable, Equatable {
    public let root: EntrySummary
    public let steps: [EtymologyStep]
    public let cognates: [EtymologyLink]
    public let descendants: [DescendantNode]
    public let truncated: Bool
    public let cycleDetected: Bool
    public let label: Label

    public init(
        root: EntrySummary,
        steps: [EtymologyStep],
        cognates: [EtymologyLink],
        descendants: [DescendantNode],
        truncated: Bool,
        cycleDetected: Bool,
        label: Label
    ) {
        self.root = root
        self.steps = steps
        self.cognates = cognates
        self.descendants = descendants
        self.truncated = truncated
        self.cycleDetected = cycleDetected
        self.label = label
    }

    public enum CodingKeys: String, CodingKey {
        case root
        case steps
        case cognates
        case descendants
        case truncated
        case cycleDetected = "cycle_detected"
        case label
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.root = try container.decode(EntrySummary.self, forKey: .root)
        self.steps = try container.decode([EtymologyStep].self, forKey: .steps)
        self.cognates = try container.decode([EtymologyLink].self, forKey: .cognates)
        self.descendants = try container.decode([DescendantNode].self, forKey: .descendants)
        self.truncated = try container.decode(Bool.self, forKey: .truncated)
        self.cycleDetected = try container.decode(Bool.self, forKey: .cycleDetected)
        self.label = try container.decode(Label.self, forKey: .label)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(root, forKey: .root)
        try container.encode(steps, forKey: .steps)
        try container.encode(cognates, forKey: .cognates)
        try container.encode(descendants, forKey: .descendants)
        try container.encode(truncated, forKey: .truncated)
        try container.encode(cycleDetected, forKey: .cycleDetected)
        try container.encode(label, forKey: .label)
    }
}

public struct VerifyReleaseResult: Codable, Sendable, Equatable {
    public let dataVersion: String
    public let minSdk: String
    public let packName: String
    public let language: String
    public let format: String
    public let size: Int
    public let sha256: String
    public let manifestTrustedComment: String
    public let packTrustedComment: String
    public let publicKey: String
    public let corpusId: String?
    public let corpusLabel: String?

    public init(
        dataVersion: String,
        minSdk: String,
        packName: String,
        language: String,
        format: String,
        size: Int,
        sha256: String,
        manifestTrustedComment: String,
        packTrustedComment: String,
        publicKey: String,
        corpusId: String? = nil,
        corpusLabel: String? = nil
    ) {
        self.dataVersion = dataVersion
        self.minSdk = minSdk
        self.packName = packName
        self.language = language
        self.format = format
        self.size = size
        self.sha256 = sha256
        self.manifestTrustedComment = manifestTrustedComment
        self.packTrustedComment = packTrustedComment
        self.publicKey = publicKey
        self.corpusId = corpusId
        self.corpusLabel = corpusLabel
    }

    public enum CodingKeys: String, CodingKey {
        case dataVersion = "data_version"
        case minSdk = "min_sdk"
        case packName = "pack_name"
        case language
        case format
        case size
        case sha256
        case manifestTrustedComment = "manifest_trusted_comment"
        case packTrustedComment = "pack_trusted_comment"
        case publicKey = "public_key"
        case corpusId = "corpus_id"
        case corpusLabel = "corpus_label"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.minSdk = try container.decode(String.self, forKey: .minSdk)
        self.packName = try container.decode(String.self, forKey: .packName)
        self.language = try container.decode(String.self, forKey: .language)
        self.format = try container.decode(String.self, forKey: .format)
        self.size = try container.decode(Int.self, forKey: .size)
        self.sha256 = try container.decode(String.self, forKey: .sha256)
        self.manifestTrustedComment = try container.decode(String.self, forKey: .manifestTrustedComment)
        self.packTrustedComment = try container.decode(String.self, forKey: .packTrustedComment)
        self.publicKey = try container.decode(String.self, forKey: .publicKey)
        self.corpusId = try container.decodeIfPresent(String.self, forKey: .corpusId)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encode(minSdk, forKey: .minSdk)
        try container.encode(packName, forKey: .packName)
        try container.encode(language, forKey: .language)
        try container.encode(format, forKey: .format)
        try container.encode(size, forKey: .size)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(manifestTrustedComment, forKey: .manifestTrustedComment)
        try container.encode(packTrustedComment, forKey: .packTrustedComment)
        try container.encode(publicKey, forKey: .publicKey)
        try container.encodeIfPresent(corpusId, forKey: .corpusId)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
    }
}

public struct VerifyPackResult: Codable, Sendable, Equatable {
    public let size: Int
    public let sha256: String
    public let trustedComment: String
    public let publicKey: String

    public init(
        size: Int,
        sha256: String,
        trustedComment: String,
        publicKey: String
    ) {
        self.size = size
        self.sha256 = sha256
        self.trustedComment = trustedComment
        self.publicKey = publicKey
    }

    public enum CodingKeys: String, CodingKey {
        case size
        case sha256
        case trustedComment = "trusted_comment"
        case publicKey = "public_key"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.size = try container.decode(Int.self, forKey: .size)
        self.sha256 = try container.decode(String.self, forKey: .sha256)
        self.trustedComment = try container.decode(String.self, forKey: .trustedComment)
        self.publicKey = try container.decode(String.self, forKey: .publicKey)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(size, forKey: .size)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(trustedComment, forKey: .trustedComment)
        try container.encode(publicKey, forKey: .publicKey)
    }
}

public enum AttestationKind: Codable, Sendable, Equatable, Hashable {
    case direct
    case compound
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .direct: return "direct"
        case .compound: return "compound"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "direct": self = .direct
        case "compound": self = .compound
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct InscriptionSourceInfo: Codable, Sendable, Equatable {
    public let database: String
    public let version: String
    public let archive: String
    public let sha256: String
    public let downloaded: String
    public let url: String
    public let licence: String
    public let attribution: String

    public init(
        database: String,
        version: String,
        archive: String,
        sha256: String,
        downloaded: String,
        url: String,
        licence: String,
        attribution: String
    ) {
        self.database = database
        self.version = version
        self.archive = archive
        self.sha256 = sha256
        self.downloaded = downloaded
        self.url = url
        self.licence = licence
        self.attribution = attribution
    }

    public enum CodingKeys: String, CodingKey {
        case database
        case version
        case archive
        case sha256
        case downloaded
        case url
        case licence
        case attribution
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.database = try container.decode(String.self, forKey: .database)
        self.version = try container.decode(String.self, forKey: .version)
        self.archive = try container.decode(String.self, forKey: .archive)
        self.sha256 = try container.decode(String.self, forKey: .sha256)
        self.downloaded = try container.decode(String.self, forKey: .downloaded)
        self.url = try container.decode(String.self, forKey: .url)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.attribution = try container.decode(String.self, forKey: .attribution)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(database, forKey: .database)
        try container.encode(version, forKey: .version)
        try container.encode(archive, forKey: .archive)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(downloaded, forKey: .downloaded)
        try container.encode(url, forKey: .url)
        try container.encode(licence, forKey: .licence)
        try container.encode(attribution, forKey: .attribution)
    }
}

public struct InscriptionsCountsSummary: Codable, Sendable, Equatable {
    public let inscriptions: Int
    public let tokens: Int
    public let acceptedDirect: Int
    public let acceptedCompound: Int
    public let attestedEntries: Int

    public init(
        inscriptions: Int,
        tokens: Int,
        acceptedDirect: Int,
        acceptedCompound: Int,
        attestedEntries: Int
    ) {
        self.inscriptions = inscriptions
        self.tokens = tokens
        self.acceptedDirect = acceptedDirect
        self.acceptedCompound = acceptedCompound
        self.attestedEntries = attestedEntries
    }

    public enum CodingKeys: String, CodingKey {
        case inscriptions
        case tokens
        case acceptedDirect = "accepted_direct"
        case acceptedCompound = "accepted_compound"
        case attestedEntries = "attested_entries"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.inscriptions = try container.decode(Int.self, forKey: .inscriptions)
        self.tokens = try container.decode(Int.self, forKey: .tokens)
        self.acceptedDirect = try container.decode(Int.self, forKey: .acceptedDirect)
        self.acceptedCompound = try container.decode(Int.self, forKey: .acceptedCompound)
        self.attestedEntries = try container.decode(Int.self, forKey: .attestedEntries)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(inscriptions, forKey: .inscriptions)
        try container.encode(tokens, forKey: .tokens)
        try container.encode(acceptedDirect, forKey: .acceptedDirect)
        try container.encode(acceptedCompound, forKey: .acceptedCompound)
        try container.encode(attestedEntries, forKey: .attestedEntries)
    }
}

public struct InscriptionsPackSummary: Codable, Sendable, Equatable {
    public let dataVersion: String
    public let formatMajor: Int
    public let formatMinor: Int
    public let lexiconVersion: String
    public let alphabetRulePack: String
    public let builderVersion: String
    public let source: InscriptionSourceInfo
    public let counts: InscriptionsCountsSummary
    public let corpusId: String?
    public let corpusLabel: String?

    public init(
        dataVersion: String,
        formatMajor: Int,
        formatMinor: Int,
        lexiconVersion: String,
        alphabetRulePack: String,
        builderVersion: String,
        source: InscriptionSourceInfo,
        counts: InscriptionsCountsSummary,
        corpusId: String? = nil,
        corpusLabel: String? = nil
    ) {
        self.dataVersion = dataVersion
        self.formatMajor = formatMajor
        self.formatMinor = formatMinor
        self.lexiconVersion = lexiconVersion
        self.alphabetRulePack = alphabetRulePack
        self.builderVersion = builderVersion
        self.source = source
        self.counts = counts
        self.corpusId = corpusId
        self.corpusLabel = corpusLabel
    }

    public enum CodingKeys: String, CodingKey {
        case dataVersion = "data_version"
        case formatMajor = "format_major"
        case formatMinor = "format_minor"
        case lexiconVersion = "lexicon_version"
        case alphabetRulePack = "alphabet_rule_pack"
        case builderVersion = "builder_version"
        case source
        case counts
        case corpusId = "corpus_id"
        case corpusLabel = "corpus_label"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.formatMajor = try container.decode(Int.self, forKey: .formatMajor)
        self.formatMinor = try container.decode(Int.self, forKey: .formatMinor)
        self.lexiconVersion = try container.decode(String.self, forKey: .lexiconVersion)
        self.alphabetRulePack = try container.decode(String.self, forKey: .alphabetRulePack)
        self.builderVersion = try container.decode(String.self, forKey: .builderVersion)
        self.source = try container.decode(InscriptionSourceInfo.self, forKey: .source)
        self.counts = try container.decode(InscriptionsCountsSummary.self, forKey: .counts)
        self.corpusId = try container.decodeIfPresent(String.self, forKey: .corpusId)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encode(formatMajor, forKey: .formatMajor)
        try container.encode(formatMinor, forKey: .formatMinor)
        try container.encode(lexiconVersion, forKey: .lexiconVersion)
        try container.encode(alphabetRulePack, forKey: .alphabetRulePack)
        try container.encode(builderVersion, forKey: .builderVersion)
        try container.encode(source, forKey: .source)
        try container.encode(counts, forKey: .counts)
        try container.encodeIfPresent(corpusId, forKey: .corpusId)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
    }
}

public enum AttestationSource: Codable, Sendable, Equatable {
    case rundata(database: String, file: String, signum: String)
    case wiktionary(page: String, url: String, dumpDate: String, lexiconPack: String, term: String?)
    case unknown(JSONValue)

    private enum CodingKeys: String, CodingKey {
        case kind
        case database
        case file
        case signum
        case page
        case url
        case dumpDate = "dump_date"
        case lexiconPack = "lexicon_pack"
        case term
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decodeIfPresent(String.self, forKey: .kind)
        switch kind {
        case "rundata":
            self = .rundata(
                database: try container.decode(String.self, forKey: .database),
                file: try container.decode(String.self, forKey: .file),
                signum: try container.decode(String.self, forKey: .signum)
            )
        case "wiktionary":
            self = .wiktionary(
                page: try container.decode(String.self, forKey: .page),
                url: try container.decode(String.self, forKey: .url),
                dumpDate: try container.decode(String.self, forKey: .dumpDate),
                lexiconPack: try container.decode(String.self, forKey: .lexiconPack),
                term: try container.decodeIfPresent(String.self, forKey: .term)
            )
        default:
            self = .unknown(try JSONValue(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .rundata(let database, let file, let signum):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode("rundata", forKey: .kind)
            try container.encode(database, forKey: .database)
            try container.encode(file, forKey: .file)
            try container.encode(signum, forKey: .signum)
        case .wiktionary(let page, let url, let dumpDate, let lexiconPack, let term):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode("wiktionary", forKey: .kind)
            try container.encode(page, forKey: .page)
            try container.encode(url, forKey: .url)
            try container.encode(dumpDate, forKey: .dumpDate)
            try container.encode(lexiconPack, forKey: .lexiconPack)
            try container.encode(term, forKey: .term)
        case .unknown(let raw):
            try raw.encode(to: encoder)
        }
    }
}

public struct Attestation: Codable, Sendable, Equatable {
    public let inscriptionId: String
    public let signum: String
    public let objectType: String?
    public let objectTypeSv: String?
    public let objectTypeEn: String?
    public let findPlace: String?
    public let dating: String
    public let tokenRaw: String
    public let tokenNormalised: String?
    public let kind: AttestationKind
    public let matchedForm: String
    public let reading: String?
    public let translation: String?
    public let basis: String
    public let sources: [AttestationSource]
    public let transliteration: String?
    public let runes: String?
    public let runesReason: String?
    public let tokenSpan: Span?
    public let tokenRunesSpan: Span?
    public let corpus: String?
    public let corpusLabel: String?
    public let regionLabel: String?
    public let sourceUrl: String?
    public let source: InscriptionSourceInfo?
    public let period: String?

    public init(
        inscriptionId: String,
        signum: String,
        objectType: String?,
        objectTypeSv: String? = nil,
        objectTypeEn: String? = nil,
        findPlace: String?,
        dating: String,
        tokenRaw: String,
        tokenNormalised: String?,
        kind: AttestationKind,
        matchedForm: String,
        reading: String?,
        translation: String?,
        basis: String,
        sources: [AttestationSource],
        transliteration: String? = nil,
        runes: String? = nil,
        runesReason: String? = nil,
        tokenSpan: Span? = nil,
        tokenRunesSpan: Span? = nil,
        corpus: String? = nil,
        corpusLabel: String? = nil,
        regionLabel: String? = nil,
        sourceUrl: String? = nil,
        source: InscriptionSourceInfo? = nil,
        period: String? = nil
    ) {
        self.inscriptionId = inscriptionId
        self.signum = signum
        self.objectType = objectType
        self.objectTypeSv = objectTypeSv
        self.objectTypeEn = objectTypeEn
        self.findPlace = findPlace
        self.dating = dating
        self.tokenRaw = tokenRaw
        self.tokenNormalised = tokenNormalised
        self.kind = kind
        self.matchedForm = matchedForm
        self.reading = reading
        self.translation = translation
        self.basis = basis
        self.sources = sources
        self.transliteration = transliteration
        self.runes = runes
        self.runesReason = runesReason
        self.tokenSpan = tokenSpan
        self.tokenRunesSpan = tokenRunesSpan
        self.corpus = corpus
        self.corpusLabel = corpusLabel
        self.regionLabel = regionLabel
        self.sourceUrl = sourceUrl
        self.source = source
        self.period = period
    }

    public enum CodingKeys: String, CodingKey {
        case inscriptionId = "inscription_id"
        case signum
        case objectType = "object_type"
        case objectTypeSv = "object_type_sv"
        case objectTypeEn = "object_type_en"
        case findPlace = "find_place"
        case dating
        case tokenRaw = "token_raw"
        case tokenNormalised = "token_normalised"
        case kind
        case matchedForm = "matched_form"
        case reading
        case translation
        case basis
        case sources
        case transliteration
        case runes
        case runesReason = "runes_reason"
        case tokenSpan = "token_span"
        case tokenRunesSpan = "token_runes_span"
        case corpus
        case corpusLabel = "corpus_label"
        case regionLabel = "region_label"
        case sourceUrl = "source_url"
        case source
        case period
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.inscriptionId = try container.decode(String.self, forKey: .inscriptionId)
        self.signum = try container.decode(String.self, forKey: .signum)
        self.objectType = try container.decodeIfPresent(String.self, forKey: .objectType)
        self.objectTypeSv = try container.decodeIfPresent(String.self, forKey: .objectTypeSv)
        self.objectTypeEn = try container.decodeIfPresent(String.self, forKey: .objectTypeEn)
        self.findPlace = try container.decodeIfPresent(String.self, forKey: .findPlace)
        self.dating = try container.decode(String.self, forKey: .dating)
        self.tokenRaw = try container.decode(String.self, forKey: .tokenRaw)
        self.tokenNormalised = try container.decodeIfPresent(String.self, forKey: .tokenNormalised)
        self.kind = try container.decode(AttestationKind.self, forKey: .kind)
        self.matchedForm = try container.decode(String.self, forKey: .matchedForm)
        self.reading = try container.decodeIfPresent(String.self, forKey: .reading)
        self.translation = try container.decodeIfPresent(String.self, forKey: .translation)
        self.basis = try container.decode(String.self, forKey: .basis)
        self.sources = try container.decode([AttestationSource].self, forKey: .sources)
        self.transliteration = try container.decodeIfPresent(String.self, forKey: .transliteration)
        self.runes = try container.decodeIfPresent(String.self, forKey: .runes)
        self.runesReason = try container.decodeIfPresent(String.self, forKey: .runesReason)
        self.tokenSpan = try container.decodeIfPresent(Span.self, forKey: .tokenSpan)
        self.tokenRunesSpan = try container.decodeIfPresent(Span.self, forKey: .tokenRunesSpan)
        self.corpus = try container.decodeIfPresent(String.self, forKey: .corpus)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
        self.regionLabel = try container.decodeIfPresent(String.self, forKey: .regionLabel)
        self.sourceUrl = try container.decodeIfPresent(String.self, forKey: .sourceUrl)
        self.source = try container.decodeIfPresent(InscriptionSourceInfo.self, forKey: .source)
        self.period = try container.decodeIfPresent(String.self, forKey: .period)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(inscriptionId, forKey: .inscriptionId)
        try container.encode(signum, forKey: .signum)
        try container.encode(objectType, forKey: .objectType)
        try container.encodeIfPresent(objectTypeSv, forKey: .objectTypeSv)
        try container.encodeIfPresent(objectTypeEn, forKey: .objectTypeEn)
        try container.encode(findPlace, forKey: .findPlace)
        try container.encode(dating, forKey: .dating)
        try container.encode(tokenRaw, forKey: .tokenRaw)
        try container.encode(tokenNormalised, forKey: .tokenNormalised)
        try container.encode(kind, forKey: .kind)
        try container.encode(matchedForm, forKey: .matchedForm)
        try container.encode(reading, forKey: .reading)
        try container.encode(translation, forKey: .translation)
        try container.encode(basis, forKey: .basis)
        try container.encode(sources, forKey: .sources)
        try container.encodeIfPresent(transliteration, forKey: .transliteration)
        try container.encodeIfPresent(runes, forKey: .runes)
        try container.encodeIfPresent(runesReason, forKey: .runesReason)
        try container.encodeIfPresent(tokenSpan, forKey: .tokenSpan)
        try container.encodeIfPresent(tokenRunesSpan, forKey: .tokenRunesSpan)
        try container.encodeIfPresent(corpus, forKey: .corpus)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
        try container.encodeIfPresent(regionLabel, forKey: .regionLabel)
        try container.encodeIfPresent(sourceUrl, forKey: .sourceUrl)
        try container.encodeIfPresent(source, forKey: .source)
        try container.encodeIfPresent(period, forKey: .period)
    }
}

public struct CarvedSpellingCount: Codable, Sendable, Equatable {
    public let spelling: String
    public let count: Int
    public let origin: String

    public init(
        spelling: String,
        count: Int,
        origin: String
    ) {
        self.spelling = spelling
        self.count = count
        self.origin = origin
    }

    public enum CodingKeys: String, CodingKey {
        case spelling
        case count
        case origin
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.spelling = try container.decode(String.self, forKey: .spelling)
        self.count = try container.decode(Int.self, forKey: .count)
        self.origin = try container.decode(String.self, forKey: .origin)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(spelling, forKey: .spelling)
        try container.encode(count, forKey: .count)
        try container.encode(origin, forKey: .origin)
    }
}

public struct ComputedSpelling: Codable, Sendable, Equatable {
    public let text: String
    public let runes: String
    public let pairing: String
    public let origin: String

    public init(
        text: String,
        runes: String,
        pairing: String,
        origin: String
    ) {
        self.text = text
        self.runes = runes
        self.pairing = pairing
        self.origin = origin
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case runes
        case pairing
        case origin
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.runes = try container.decode(String.self, forKey: .runes)
        self.pairing = try container.decode(String.self, forKey: .pairing)
        self.origin = try container.decode(String.self, forKey: .origin)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(runes, forKey: .runes)
        try container.encode(pairing, forKey: .pairing)
        try container.encode(origin, forKey: .origin)
    }
}

public struct CarvedOnSample: Codable, Sendable, Equatable {
    public let inscriptionId: String
    public let signum: String
    public let findPlace: String?
    public let country: String?
    public let dating: String
    public let tokenRaw: String
    public let period: String?

    public init(
        inscriptionId: String,
        signum: String,
        findPlace: String?,
        country: String?,
        dating: String,
        tokenRaw: String,
        period: String? = nil
    ) {
        self.inscriptionId = inscriptionId
        self.signum = signum
        self.findPlace = findPlace
        self.country = country
        self.dating = dating
        self.tokenRaw = tokenRaw
        self.period = period
    }

    public enum CodingKeys: String, CodingKey {
        case inscriptionId = "inscription_id"
        case signum
        case findPlace = "find_place"
        case country
        case dating
        case tokenRaw = "token_raw"
        case period
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.inscriptionId = try container.decode(String.self, forKey: .inscriptionId)
        self.signum = try container.decode(String.self, forKey: .signum)
        self.findPlace = try container.decodeIfPresent(String.self, forKey: .findPlace)
        self.country = try container.decodeIfPresent(String.self, forKey: .country)
        self.dating = try container.decode(String.self, forKey: .dating)
        self.tokenRaw = try container.decode(String.self, forKey: .tokenRaw)
        self.period = try container.decodeIfPresent(String.self, forKey: .period)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(inscriptionId, forKey: .inscriptionId)
        try container.encode(signum, forKey: .signum)
        try container.encode(findPlace, forKey: .findPlace)
        try container.encode(country, forKey: .country)
        try container.encode(dating, forKey: .dating)
        try container.encode(tokenRaw, forKey: .tokenRaw)
        try container.encodeIfPresent(period, forKey: .period)
    }
}

public struct CarvedOnSummary: Codable, Sendable, Equatable {
    public let count: Int
    public let countNote: String
    public let sample: [CarvedOnSample]
    public let carvedSpellings: [CarvedSpellingCount]?
    public let computedSpelling: ComputedSpelling?
    public let vikingAgeCount: Int?
    public let medievalCount: Int?

    public init(
        count: Int,
        countNote: String,
        sample: [CarvedOnSample],
        carvedSpellings: [CarvedSpellingCount]? = nil,
        computedSpelling: ComputedSpelling? = nil,
        vikingAgeCount: Int? = nil,
        medievalCount: Int? = nil
    ) {
        self.count = count
        self.countNote = countNote
        self.sample = sample
        self.carvedSpellings = carvedSpellings
        self.computedSpelling = computedSpelling
        self.vikingAgeCount = vikingAgeCount
        self.medievalCount = medievalCount
    }

    public enum CodingKeys: String, CodingKey {
        case count
        case countNote = "count_note"
        case sample
        case carvedSpellings = "carved_spellings"
        case computedSpelling = "computed_spelling"
        case vikingAgeCount = "viking_age_count"
        case medievalCount = "medieval_count"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.count = try container.decode(Int.self, forKey: .count)
        self.countNote = try container.decode(String.self, forKey: .countNote)
        self.sample = try container.decode([CarvedOnSample].self, forKey: .sample)
        self.carvedSpellings = try container.decodeIfPresent([CarvedSpellingCount].self, forKey: .carvedSpellings)
        self.computedSpelling = try container.decodeIfPresent(ComputedSpelling.self, forKey: .computedSpelling)
        self.vikingAgeCount = try container.decodeIfPresent(Int.self, forKey: .vikingAgeCount)
        self.medievalCount = try container.decodeIfPresent(Int.self, forKey: .medievalCount)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(count, forKey: .count)
        try container.encode(countNote, forKey: .countNote)
        try container.encode(sample, forKey: .sample)
        try container.encodeIfPresent(carvedSpellings, forKey: .carvedSpellings)
        try container.encodeIfPresent(computedSpelling, forKey: .computedSpelling)
        try container.encodeIfPresent(vikingAgeCount, forKey: .vikingAgeCount)
        try container.encodeIfPresent(medievalCount, forKey: .medievalCount)
    }
}

public struct AttestsResult: Codable, Sendable, Equatable {
    public let entryId: String
    public let lemma: String
    public let pos: String
    public let glossPreview: String
    public let label: Label
    public let attestations: [Attestation]
    public let source: InscriptionSourceInfo
    public let sources: [InscriptionSourceInfo]?
    public let totalInscriptions: Int?
    public let hasMore: Bool?
    public let nextOffset: Int?
    public let countNote: String?
    public let carvedSpellings: [CarvedSpellingCount]?
    public let computedSpelling: ComputedSpelling?
    public let vikingAgeInscriptions: Int?
    public let medievalInscriptions: Int?

    public init(
        entryId: String,
        lemma: String,
        pos: String,
        glossPreview: String,
        label: Label,
        attestations: [Attestation],
        source: InscriptionSourceInfo,
        sources: [InscriptionSourceInfo]? = nil,
        totalInscriptions: Int? = nil,
        hasMore: Bool? = nil,
        nextOffset: Int? = nil,
        countNote: String? = nil,
        carvedSpellings: [CarvedSpellingCount]? = nil,
        computedSpelling: ComputedSpelling? = nil,
        vikingAgeInscriptions: Int? = nil,
        medievalInscriptions: Int? = nil
    ) {
        self.entryId = entryId
        self.lemma = lemma
        self.pos = pos
        self.glossPreview = glossPreview
        self.label = label
        self.attestations = attestations
        self.source = source
        self.sources = sources
        self.totalInscriptions = totalInscriptions
        self.hasMore = hasMore
        self.nextOffset = nextOffset
        self.countNote = countNote
        self.carvedSpellings = carvedSpellings
        self.computedSpelling = computedSpelling
        self.vikingAgeInscriptions = vikingAgeInscriptions
        self.medievalInscriptions = medievalInscriptions
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case lemma
        case pos
        case glossPreview = "gloss_preview"
        case label
        case attestations
        case source
        case sources
        case totalInscriptions = "total_inscriptions"
        case hasMore = "has_more"
        case nextOffset = "next_offset"
        case countNote = "count_note"
        case carvedSpellings = "carved_spellings"
        case computedSpelling = "computed_spelling"
        case vikingAgeInscriptions = "viking_age_inscriptions"
        case medievalInscriptions = "medieval_inscriptions"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.label = try container.decode(Label.self, forKey: .label)
        self.attestations = try container.decode([Attestation].self, forKey: .attestations)
        self.source = try container.decode(InscriptionSourceInfo.self, forKey: .source)
        self.sources = try container.decodeIfPresent([InscriptionSourceInfo].self, forKey: .sources)
        self.totalInscriptions = try container.decodeIfPresent(Int.self, forKey: .totalInscriptions)
        self.hasMore = try container.decodeIfPresent(Bool.self, forKey: .hasMore)
        self.nextOffset = try container.decodeIfPresent(Int.self, forKey: .nextOffset)
        self.countNote = try container.decodeIfPresent(String.self, forKey: .countNote)
        self.carvedSpellings = try container.decodeIfPresent([CarvedSpellingCount].self, forKey: .carvedSpellings)
        self.computedSpelling = try container.decodeIfPresent(ComputedSpelling.self, forKey: .computedSpelling)
        self.vikingAgeInscriptions = try container.decodeIfPresent(Int.self, forKey: .vikingAgeInscriptions)
        self.medievalInscriptions = try container.decodeIfPresent(Int.self, forKey: .medievalInscriptions)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(pos, forKey: .pos)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(label, forKey: .label)
        try container.encode(attestations, forKey: .attestations)
        try container.encode(source, forKey: .source)
        try container.encodeIfPresent(sources, forKey: .sources)
        try container.encodeIfPresent(totalInscriptions, forKey: .totalInscriptions)
        try container.encodeIfPresent(hasMore, forKey: .hasMore)
        try container.encodeIfPresent(nextOffset, forKey: .nextOffset)
        try container.encodeIfPresent(countNote, forKey: .countNote)
        try container.encodeIfPresent(carvedSpellings, forKey: .carvedSpellings)
        try container.encodeIfPresent(computedSpelling, forKey: .computedSpelling)
        try container.encodeIfPresent(vikingAgeInscriptions, forKey: .vikingAgeInscriptions)
        try container.encodeIfPresent(medievalInscriptions, forKey: .medievalInscriptions)
    }
}

public struct InscriptionFindPlace: Codable, Sendable, Equatable {
    public let place: String?
    public let parish: String?
    public let district: String?
    public let municipality: String?
    public let country: String?
    public let coordinates: Coordinates?
    public let unknownProvenance: Bool?

    public init(
        place: String?,
        parish: String?,
        district: String?,
        municipality: String?,
        country: String?,
        coordinates: Coordinates? = nil,
        unknownProvenance: Bool? = nil
    ) {
        self.place = place
        self.parish = parish
        self.district = district
        self.municipality = municipality
        self.country = country
        self.coordinates = coordinates
        self.unknownProvenance = unknownProvenance
    }

    public enum CodingKeys: String, CodingKey {
        case place
        case parish
        case district
        case municipality
        case country
        case coordinates
        case unknownProvenance = "unknown_provenance"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.place = try container.decodeIfPresent(String.self, forKey: .place)
        self.parish = try container.decodeIfPresent(String.self, forKey: .parish)
        self.district = try container.decodeIfPresent(String.self, forKey: .district)
        self.municipality = try container.decodeIfPresent(String.self, forKey: .municipality)
        self.country = try container.decodeIfPresent(String.self, forKey: .country)
        self.coordinates = try container.decodeIfPresent(Coordinates.self, forKey: .coordinates)
        self.unknownProvenance = try container.decodeIfPresent(Bool.self, forKey: .unknownProvenance)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(place, forKey: .place)
        try container.encode(parish, forKey: .parish)
        try container.encode(district, forKey: .district)
        try container.encode(municipality, forKey: .municipality)
        try container.encode(country, forKey: .country)
        try container.encodeIfPresent(coordinates, forKey: .coordinates)
        try container.encodeIfPresent(unknownProvenance, forKey: .unknownProvenance)
    }
}

public struct InscriptionObjectInfo: Codable, Sendable, Equatable {
    public let objectType: String?
    public let objectTypeSv: String?
    public let objectTypeEn: String?
    public let materialType: String?
    public let materialTypeSv: String?
    public let materialTypeEn: String?
    public let material: String?
    public let materialSv: String?
    public let materialEn: String?
    public let findPlace: InscriptionFindPlace
    public let currentLocation: String?
    public let lost: Bool

    public init(
        objectType: String?,
        objectTypeSv: String? = nil,
        objectTypeEn: String? = nil,
        materialType: String?,
        materialTypeSv: String? = nil,
        materialTypeEn: String? = nil,
        material: String?,
        materialSv: String? = nil,
        materialEn: String? = nil,
        findPlace: InscriptionFindPlace,
        currentLocation: String?,
        lost: Bool
    ) {
        self.objectType = objectType
        self.objectTypeSv = objectTypeSv
        self.objectTypeEn = objectTypeEn
        self.materialType = materialType
        self.materialTypeSv = materialTypeSv
        self.materialTypeEn = materialTypeEn
        self.material = material
        self.materialSv = materialSv
        self.materialEn = materialEn
        self.findPlace = findPlace
        self.currentLocation = currentLocation
        self.lost = lost
    }

    public enum CodingKeys: String, CodingKey {
        case objectType = "object_type"
        case objectTypeSv = "object_type_sv"
        case objectTypeEn = "object_type_en"
        case materialType = "material_type"
        case materialTypeSv = "material_type_sv"
        case materialTypeEn = "material_type_en"
        case material
        case materialSv = "material_sv"
        case materialEn = "material_en"
        case findPlace = "find_place"
        case currentLocation = "current_location"
        case lost
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.objectType = try container.decodeIfPresent(String.self, forKey: .objectType)
        self.objectTypeSv = try container.decodeIfPresent(String.self, forKey: .objectTypeSv)
        self.objectTypeEn = try container.decodeIfPresent(String.self, forKey: .objectTypeEn)
        self.materialType = try container.decodeIfPresent(String.self, forKey: .materialType)
        self.materialTypeSv = try container.decodeIfPresent(String.self, forKey: .materialTypeSv)
        self.materialTypeEn = try container.decodeIfPresent(String.self, forKey: .materialTypeEn)
        self.material = try container.decodeIfPresent(String.self, forKey: .material)
        self.materialSv = try container.decodeIfPresent(String.self, forKey: .materialSv)
        self.materialEn = try container.decodeIfPresent(String.self, forKey: .materialEn)
        self.findPlace = try container.decode(InscriptionFindPlace.self, forKey: .findPlace)
        self.currentLocation = try container.decodeIfPresent(String.self, forKey: .currentLocation)
        self.lost = try container.decode(Bool.self, forKey: .lost)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(objectType, forKey: .objectType)
        try container.encodeIfPresent(objectTypeSv, forKey: .objectTypeSv)
        try container.encodeIfPresent(objectTypeEn, forKey: .objectTypeEn)
        try container.encode(materialType, forKey: .materialType)
        try container.encodeIfPresent(materialTypeSv, forKey: .materialTypeSv)
        try container.encodeIfPresent(materialTypeEn, forKey: .materialTypeEn)
        try container.encode(material, forKey: .material)
        try container.encodeIfPresent(materialSv, forKey: .materialSv)
        try container.encodeIfPresent(materialEn, forKey: .materialEn)
        try container.encode(findPlace, forKey: .findPlace)
        try container.encode(currentLocation, forKey: .currentLocation)
        try container.encode(lost, forKey: .lost)
    }
}

public struct InscriptionDatingInfo: Codable, Sendable, Equatable {
    public let text: String
    public let period: String
    public let yearFrom: Int?
    public let yearTo: Int?

    public init(
        text: String,
        period: String,
        yearFrom: Int?,
        yearTo: Int?
    ) {
        self.text = text
        self.period = period
        self.yearFrom = yearFrom
        self.yearTo = yearTo
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case period
        case yearFrom = "year_from"
        case yearTo = "year_to"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.period = try container.decode(String.self, forKey: .period)
        self.yearFrom = try container.decodeIfPresent(Int.self, forKey: .yearFrom)
        self.yearTo = try container.decodeIfPresent(Int.self, forKey: .yearTo)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(period, forKey: .period)
        try container.encode(yearFrom, forKey: .yearFrom)
        try container.encode(yearTo, forKey: .yearTo)
    }
}

public struct InscriptionReadingInfo: Codable, Sendable, Equatable {
    public let kind: String
    public let languageLabel: String
    public let text: String
    public let sourceFile: String
    public let sourceSignum: String

    public init(
        kind: String,
        languageLabel: String,
        text: String,
        sourceFile: String,
        sourceSignum: String
    ) {
        self.kind = kind
        self.languageLabel = languageLabel
        self.text = text
        self.sourceFile = sourceFile
        self.sourceSignum = sourceSignum
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case languageLabel = "language_label"
        case text
        case sourceFile = "source_file"
        case sourceSignum = "source_signum"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.languageLabel = try container.decode(String.self, forKey: .languageLabel)
        self.text = try container.decode(String.self, forKey: .text)
        self.sourceFile = try container.decode(String.self, forKey: .sourceFile)
        self.sourceSignum = try container.decode(String.self, forKey: .sourceSignum)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(languageLabel, forKey: .languageLabel)
        try container.encode(text, forKey: .text)
        try container.encode(sourceFile, forKey: .sourceFile)
        try container.encode(sourceSignum, forKey: .sourceSignum)
    }
}

public struct InscriptionTokenLinkInfo: Codable, Sendable, Equatable {
    public let entry: String
    public let kind: AttestationKind
    public let basis: String
    public let matchedForm: String
    public let sources: [AttestationSource]

    public init(
        entry: String,
        kind: AttestationKind,
        basis: String,
        matchedForm: String,
        sources: [AttestationSource]
    ) {
        self.entry = entry
        self.kind = kind
        self.basis = basis
        self.matchedForm = matchedForm
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case entry
        case kind
        case basis
        case matchedForm = "matched_form"
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entry = try container.decode(String.self, forKey: .entry)
        self.kind = try container.decode(AttestationKind.self, forKey: .kind)
        self.basis = try container.decode(String.self, forKey: .basis)
        self.matchedForm = try container.decode(String.self, forKey: .matchedForm)
        self.sources = try container.decode([AttestationSource].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entry, forKey: .entry)
        try container.encode(kind, forKey: .kind)
        try container.encode(basis, forKey: .basis)
        try container.encode(matchedForm, forKey: .matchedForm)
        try container.encode(sources, forKey: .sources)
    }
}

public struct InscriptionTokenInfo: Codable, Sendable, Equatable {
    public let index: Int
    public let section: String
    public let raw: String
    public let normalised: String?
    public let runes: String?
    public let links: [InscriptionTokenLinkInfo]
    public let span: Span?
    public let runesSpan: Span?

    public init(
        index: Int,
        section: String,
        raw: String,
        normalised: String?,
        runes: String?,
        links: [InscriptionTokenLinkInfo],
        span: Span? = nil,
        runesSpan: Span? = nil
    ) {
        self.index = index
        self.section = section
        self.raw = raw
        self.normalised = normalised
        self.runes = runes
        self.links = links
        self.span = span
        self.runesSpan = runesSpan
    }

    public enum CodingKeys: String, CodingKey {
        case index
        case section
        case raw
        case normalised
        case runes
        case links
        case span
        case runesSpan = "runes_span"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.index = try container.decode(Int.self, forKey: .index)
        self.section = try container.decode(String.self, forKey: .section)
        self.raw = try container.decode(String.self, forKey: .raw)
        self.normalised = try container.decodeIfPresent(String.self, forKey: .normalised)
        self.runes = try container.decodeIfPresent(String.self, forKey: .runes)
        self.links = try container.decode([InscriptionTokenLinkInfo].self, forKey: .links)
        self.span = try container.decodeIfPresent(Span.self, forKey: .span)
        self.runesSpan = try container.decodeIfPresent(Span.self, forKey: .runesSpan)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(index, forKey: .index)
        try container.encode(section, forKey: .section)
        try container.encode(raw, forKey: .raw)
        try container.encode(normalised, forKey: .normalised)
        try container.encode(runes, forKey: .runes)
        try container.encode(links, forKey: .links)
        try container.encodeIfPresent(span, forKey: .span)
        try container.encodeIfPresent(runesSpan, forKey: .runesSpan)
    }
}

public struct InscriptionResult: Codable, Sendable, Equatable {
    public let id: String
    public let signum: String
    public let rundataSignum: String
    public let otherSigna: [String]
    public let object: InscriptionObjectInfo
    public let dating: InscriptionDatingInfo
    public let transliteration: String
    public let runes: String?
    public let readings: [InscriptionReadingInfo]
    public let tokens: [InscriptionTokenInfo]
    public let source: InscriptionSourceInfo
    public let corpus: String?
    public let corpusLabel: String?
    public let regionLabel: String?
    public let sourceId: String?
    public let sourceUrl: String?
    public let titleEn: String?
    public let titleDe: String?
    public let certaintyNote: String?
    public let sections: [InscriptionSectionInfo]?
    public let additionalMatches: [InscriptionResult]?
    public let runeVariant: [String]?
    public let runeTypesRaw: String?
    public let runesNote: String?
    public let runesReason: String?
    public let photos: [String: CLIInscriptionPhotoEntry]?

    public init(
        id: String,
        signum: String,
        rundataSignum: String,
        otherSigna: [String],
        object: InscriptionObjectInfo,
        dating: InscriptionDatingInfo,
        transliteration: String,
        runes: String?,
        readings: [InscriptionReadingInfo],
        tokens: [InscriptionTokenInfo],
        source: InscriptionSourceInfo,
        corpus: String? = nil,
        corpusLabel: String? = nil,
        regionLabel: String? = nil,
        sourceId: String? = nil,
        sourceUrl: String? = nil,
        titleEn: String? = nil,
        titleDe: String? = nil,
        certaintyNote: String? = nil,
        sections: [InscriptionSectionInfo]? = nil,
        additionalMatches: [InscriptionResult]? = nil,
        runeVariant: [String]? = nil,
        runeTypesRaw: String? = nil,
        runesNote: String? = nil,
        runesReason: String? = nil,
        photos: [String: CLIInscriptionPhotoEntry]? = nil
    ) {
        self.id = id
        self.signum = signum
        self.rundataSignum = rundataSignum
        self.otherSigna = otherSigna
        self.object = object
        self.dating = dating
        self.transliteration = transliteration
        self.runes = runes
        self.readings = readings
        self.tokens = tokens
        self.source = source
        self.corpus = corpus
        self.corpusLabel = corpusLabel
        self.regionLabel = regionLabel
        self.sourceId = sourceId
        self.sourceUrl = sourceUrl
        self.titleEn = titleEn
        self.titleDe = titleDe
        self.certaintyNote = certaintyNote
        self.sections = sections
        self.additionalMatches = additionalMatches
        self.runeVariant = runeVariant
        self.runeTypesRaw = runeTypesRaw
        self.runesNote = runesNote
        self.runesReason = runesReason
        self.photos = photos
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case signum
        case rundataSignum = "rundata_signum"
        case otherSigna = "other_signa"
        case object
        case dating
        case transliteration
        case runes
        case readings
        case tokens
        case source
        case corpus
        case corpusLabel = "corpus_label"
        case regionLabel = "region_label"
        case sourceId = "source_id"
        case sourceUrl = "source_url"
        case titleEn = "title_en"
        case titleDe = "title_de"
        case certaintyNote = "certainty_note"
        case sections
        case additionalMatches = "additional_matches"
        case runeVariant = "rune_variant"
        case runeTypesRaw = "rune_types_raw"
        case runesNote = "runes_note"
        case runesReason = "runes_reason"
        case photos
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.signum = try container.decode(String.self, forKey: .signum)
        self.rundataSignum = try container.decode(String.self, forKey: .rundataSignum)
        self.otherSigna = try container.decode([String].self, forKey: .otherSigna)
        self.object = try container.decode(InscriptionObjectInfo.self, forKey: .object)
        self.dating = try container.decode(InscriptionDatingInfo.self, forKey: .dating)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.runes = try container.decodeIfPresent(String.self, forKey: .runes)
        self.readings = try container.decode([InscriptionReadingInfo].self, forKey: .readings)
        self.tokens = try container.decode([InscriptionTokenInfo].self, forKey: .tokens)
        self.source = try container.decode(InscriptionSourceInfo.self, forKey: .source)
        self.corpus = try container.decodeIfPresent(String.self, forKey: .corpus)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
        self.regionLabel = try container.decodeIfPresent(String.self, forKey: .regionLabel)
        self.sourceId = try container.decodeIfPresent(String.self, forKey: .sourceId)
        self.sourceUrl = try container.decodeIfPresent(String.self, forKey: .sourceUrl)
        self.titleEn = try container.decodeIfPresent(String.self, forKey: .titleEn)
        self.titleDe = try container.decodeIfPresent(String.self, forKey: .titleDe)
        self.certaintyNote = try container.decodeIfPresent(String.self, forKey: .certaintyNote)
        self.sections = try container.decodeIfPresent([InscriptionSectionInfo].self, forKey: .sections)
        self.additionalMatches = try container.decodeIfPresent([InscriptionResult].self, forKey: .additionalMatches)
        self.runeVariant = try container.decodeIfPresent([String].self, forKey: .runeVariant)
        self.runeTypesRaw = try container.decodeIfPresent(String.self, forKey: .runeTypesRaw)
        self.runesNote = try container.decodeIfPresent(String.self, forKey: .runesNote)
        self.runesReason = try container.decodeIfPresent(String.self, forKey: .runesReason)
        self.photos = try container.decodeIfPresent([String: CLIInscriptionPhotoEntry].self, forKey: .photos)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(signum, forKey: .signum)
        try container.encode(rundataSignum, forKey: .rundataSignum)
        try container.encode(otherSigna, forKey: .otherSigna)
        try container.encode(object, forKey: .object)
        try container.encode(dating, forKey: .dating)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(runes, forKey: .runes)
        try container.encode(readings, forKey: .readings)
        try container.encode(tokens, forKey: .tokens)
        try container.encode(source, forKey: .source)
        try container.encodeIfPresent(corpus, forKey: .corpus)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
        try container.encodeIfPresent(regionLabel, forKey: .regionLabel)
        try container.encodeIfPresent(sourceId, forKey: .sourceId)
        try container.encodeIfPresent(sourceUrl, forKey: .sourceUrl)
        try container.encodeIfPresent(titleEn, forKey: .titleEn)
        try container.encodeIfPresent(titleDe, forKey: .titleDe)
        try container.encodeIfPresent(certaintyNote, forKey: .certaintyNote)
        try container.encodeIfPresent(sections, forKey: .sections)
        try container.encodeIfPresent(additionalMatches, forKey: .additionalMatches)
        try container.encodeIfPresent(runeVariant, forKey: .runeVariant)
        try container.encodeIfPresent(runeTypesRaw, forKey: .runeTypesRaw)
        try container.encodeIfPresent(runesNote, forKey: .runesNote)
        try container.encodeIfPresent(runesReason, forKey: .runesReason)
        try container.encodeIfPresent(photos, forKey: .photos)
    }
}

public struct CLIInscriptionPhotoEntry: Codable, Sendable, Equatable {
    public let photos: [CLIInscriptionPhotoCredit]
    public let link: CLIInscriptionPhotoLink?

    public init(photos: [CLIInscriptionPhotoCredit], link: CLIInscriptionPhotoLink?) {
        self.photos = photos
        self.link = link
    }

    public enum CodingKeys: String, CodingKey {
        case photos
        case link
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.photos = try container.decode([CLIInscriptionPhotoCredit].self, forKey: .photos)
        self.link = try container.decodeIfPresent(CLIInscriptionPhotoLink.self, forKey: .link)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(photos, forKey: .photos)
        try container.encode(link, forKey: .link)
    }
}

public enum CLIInscriptionPhotoCreditKind: Codable, Sendable, Equatable, Hashable {
    case photo
    case drawing
    case copy
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .photo: return "photo"
        case .drawing: return "drawing"
        case .copy: return "copy"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "photo": self = .photo
        case "drawing": self = .drawing
        case "copy": self = .copy
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct CLIInscriptionPhotoCredit: Codable, Sendable, Equatable {
    public let file: String?
    public let remoteUrl: String?
    public let kind: CLIInscriptionPhotoCreditKind
    public let creator: String?
    public let institution: String?
    public let licence: String
    public let licenceUrl: String
    public let sourceName: String
    public let sourceUrl: String
    public let alsoShows: [String]

    public init(
        file: String?,
        remoteUrl: String?,
        kind: CLIInscriptionPhotoCreditKind,
        creator: String?,
        institution: String?,
        licence: String,
        licenceUrl: String,
        sourceName: String,
        sourceUrl: String,
        alsoShows: [String]
    ) {
        self.file = file
        self.remoteUrl = remoteUrl
        self.kind = kind
        self.creator = creator
        self.institution = institution
        self.licence = licence
        self.licenceUrl = licenceUrl
        self.sourceName = sourceName
        self.sourceUrl = sourceUrl
        self.alsoShows = alsoShows
    }

    public enum CodingKeys: String, CodingKey {
        case file
        case remoteUrl = "remote_url"
        case kind
        case creator
        case institution
        case licence
        case licenceUrl = "licence_url"
        case sourceName = "source_name"
        case sourceUrl = "source_url"
        case alsoShows = "also_shows"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.file = try container.decodeIfPresent(String.self, forKey: .file)
        self.remoteUrl = try container.decodeIfPresent(String.self, forKey: .remoteUrl)
        self.kind = try container.decode(CLIInscriptionPhotoCreditKind.self, forKey: .kind)
        self.creator = try container.decodeIfPresent(String.self, forKey: .creator)
        self.institution = try container.decodeIfPresent(String.self, forKey: .institution)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.licenceUrl = try container.decode(String.self, forKey: .licenceUrl)
        self.sourceName = try container.decode(String.self, forKey: .sourceName)
        self.sourceUrl = try container.decode(String.self, forKey: .sourceUrl)
        self.alsoShows = try container.decode([String].self, forKey: .alsoShows)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(file, forKey: .file)
        try container.encode(remoteUrl, forKey: .remoteUrl)
        try container.encode(kind, forKey: .kind)
        try container.encode(creator, forKey: .creator)
        try container.encode(institution, forKey: .institution)
        try container.encode(licence, forKey: .licence)
        try container.encode(licenceUrl, forKey: .licenceUrl)
        try container.encode(sourceName, forKey: .sourceName)
        try container.encode(sourceUrl, forKey: .sourceUrl)
        try container.encode(alsoShows, forKey: .alsoShows)
    }
}

public struct CLIInscriptionPhotoLink: Codable, Sendable, Equatable {
    public let label: String
    public let url: String

    public init(label: String, url: String) {
        self.label = label
        self.url = url
    }

    public enum CodingKeys: String, CodingKey {
        case label
        case url
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.label = try container.decode(String.self, forKey: .label)
        self.url = try container.decode(String.self, forKey: .url)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(label, forKey: .label)
        try container.encode(url, forKey: .url)
    }
}

public struct InscriptionSummary: Codable, Sendable, Equatable {
    public let id: String
    public let signum: String
    public let findPlace: InscriptionFindPlace
    public let objectTypeSv: String?
    public let objectTypeEn: String?
    public let dating: InscriptionDatingInfo
    public let transliteration: String
    public let runes: String?
    public let runesReason: String?
    public let attestsCount: Int
    public let runeVariant: [String]?
    public let corpus: String?
    public let corpusLabel: String?
    public let regionLabel: String?
    public let sourceUrl: String?
    public let titleEn: String?
    public let titleDe: String?
    public let source: InscriptionSourceInfo?

    public init(
        id: String,
        signum: String,
        findPlace: InscriptionFindPlace,
        objectTypeSv: String?,
        objectTypeEn: String?,
        dating: InscriptionDatingInfo,
        transliteration: String,
        runes: String?,
        runesReason: String? = nil,
        attestsCount: Int,
        runeVariant: [String]? = nil,
        corpus: String? = nil,
        corpusLabel: String? = nil,
        regionLabel: String? = nil,
        sourceUrl: String? = nil,
        titleEn: String? = nil,
        titleDe: String? = nil,
        source: InscriptionSourceInfo? = nil
    ) {
        self.id = id
        self.signum = signum
        self.findPlace = findPlace
        self.objectTypeSv = objectTypeSv
        self.objectTypeEn = objectTypeEn
        self.dating = dating
        self.transliteration = transliteration
        self.runes = runes
        self.runesReason = runesReason
        self.attestsCount = attestsCount
        self.runeVariant = runeVariant
        self.corpus = corpus
        self.corpusLabel = corpusLabel
        self.regionLabel = regionLabel
        self.sourceUrl = sourceUrl
        self.titleEn = titleEn
        self.titleDe = titleDe
        self.source = source
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case signum
        case findPlace = "find_place"
        case objectTypeSv = "object_type_sv"
        case objectTypeEn = "object_type_en"
        case dating
        case transliteration
        case runes
        case runesReason = "runes_reason"
        case attestsCount = "attests_count"
        case runeVariant = "rune_variant"
        case corpus
        case corpusLabel = "corpus_label"
        case regionLabel = "region_label"
        case sourceUrl = "source_url"
        case titleEn = "title_en"
        case titleDe = "title_de"
        case source
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.signum = try container.decode(String.self, forKey: .signum)
        self.findPlace = try container.decode(InscriptionFindPlace.self, forKey: .findPlace)
        self.objectTypeSv = try container.decodeIfPresent(String.self, forKey: .objectTypeSv)
        self.objectTypeEn = try container.decodeIfPresent(String.self, forKey: .objectTypeEn)
        self.dating = try container.decode(InscriptionDatingInfo.self, forKey: .dating)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.runes = try container.decodeIfPresent(String.self, forKey: .runes)
        self.runesReason = try container.decodeIfPresent(String.self, forKey: .runesReason)
        self.attestsCount = try container.decode(Int.self, forKey: .attestsCount)
        self.runeVariant = try container.decodeIfPresent([String].self, forKey: .runeVariant)
        self.corpus = try container.decodeIfPresent(String.self, forKey: .corpus)
        self.corpusLabel = try container.decodeIfPresent(String.self, forKey: .corpusLabel)
        self.regionLabel = try container.decodeIfPresent(String.self, forKey: .regionLabel)
        self.sourceUrl = try container.decodeIfPresent(String.self, forKey: .sourceUrl)
        self.titleEn = try container.decodeIfPresent(String.self, forKey: .titleEn)
        self.titleDe = try container.decodeIfPresent(String.self, forKey: .titleDe)
        self.source = try container.decodeIfPresent(InscriptionSourceInfo.self, forKey: .source)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(signum, forKey: .signum)
        try container.encode(findPlace, forKey: .findPlace)
        try container.encode(objectTypeSv, forKey: .objectTypeSv)
        try container.encode(objectTypeEn, forKey: .objectTypeEn)
        try container.encode(dating, forKey: .dating)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(runes, forKey: .runes)
        try container.encodeIfPresent(runesReason, forKey: .runesReason)
        try container.encode(attestsCount, forKey: .attestsCount)
        try container.encodeIfPresent(runeVariant, forKey: .runeVariant)
        try container.encodeIfPresent(corpus, forKey: .corpus)
        try container.encodeIfPresent(corpusLabel, forKey: .corpusLabel)
        try container.encodeIfPresent(regionLabel, forKey: .regionLabel)
        try container.encodeIfPresent(sourceUrl, forKey: .sourceUrl)
        try container.encodeIfPresent(titleEn, forKey: .titleEn)
        try container.encodeIfPresent(titleDe, forKey: .titleDe)
        try container.encodeIfPresent(source, forKey: .source)
    }
}

public struct InscriptionsListResult: Codable, Sendable, Equatable {
    public let inscriptions: [InscriptionSummary]
    public let source: InscriptionSourceInfo
    public let sources: [InscriptionSourceInfo]?

    public init(
        inscriptions: [InscriptionSummary],
        source: InscriptionSourceInfo,
        sources: [InscriptionSourceInfo]? = nil
    ) {
        self.inscriptions = inscriptions
        self.source = source
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case inscriptions
        case source
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.inscriptions = try container.decode([InscriptionSummary].self, forKey: .inscriptions)
        self.source = try container.decode(InscriptionSourceInfo.self, forKey: .source)
        self.sources = try container.decodeIfPresent([InscriptionSourceInfo].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(inscriptions, forKey: .inscriptions)
        try container.encode(source, forKey: .source)
        try container.encodeIfPresent(sources, forKey: .sources)
    }
}

public enum NameLabelKind: Codable, Sendable, Equatable, Hashable {
    case attested
    case known
    case new
    case guessed
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .attested: return "attested"
        case .known: return "known"
        case .new: return "new"
        case .guessed: return "guessed"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "attested": self = .attested
        case "known": self = .known
        case "new": self = .new
        case "guessed": self = .guessed
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum NamePartOrigin: Codable, Sendable, Equatable {
    case raw(JSONValue)

    public init(from decoder: Decoder) throws {
        self = .raw(try JSONValue(from: decoder))
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .raw(let value):
            try value.encode(to: encoder)
        }
    }
}

public enum NameEvidenceInfo: Codable, Sendable, Equatable {
    case raw(JSONValue)

    public init(from decoder: Decoder) throws {
        self = .raw(try JSONValue(from: decoder))
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .raw(let value):
            try value.encode(to: encoder)
        }
    }
}

public enum Gender: Codable, Sendable, Equatable, Hashable {
    case masc
    case fem
    case neut
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .masc: return "masc"
        case .fem: return "fem"
        case .neut: return "neut"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "masc": self = .masc
        case "fem": self = .fem
        case "neut": self = .neut
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct NameElementPartInfo: Codable, Sendable, Equatable {
    public let entryId: String
    public let lemma: String
    public let form: String
    public let variants: [String]
    public let glossPreview: String
    public let origin: NamePartOrigin
    public let evidence: [NameEvidenceInfo]

    public init(
        entryId: String,
        lemma: String,
        form: String,
        variants: [String],
        glossPreview: String,
        origin: NamePartOrigin,
        evidence: [NameEvidenceInfo]
    ) {
        self.entryId = entryId
        self.lemma = lemma
        self.form = form
        self.variants = variants
        self.glossPreview = glossPreview
        self.origin = origin
        self.evidence = evidence
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case lemma
        case form
        case variants
        case glossPreview = "gloss_preview"
        case origin
        case evidence
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.form = try container.decode(String.self, forKey: .form)
        self.variants = try container.decode([String].self, forKey: .variants)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.origin = try container.decode(NamePartOrigin.self, forKey: .origin)
        self.evidence = try container.decode([NameEvidenceInfo].self, forKey: .evidence)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(form, forKey: .form)
        try container.encode(variants, forKey: .variants)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(origin, forKey: .origin)
        try container.encode(evidence, forKey: .evidence)
    }
}

public struct NameWarningInfo: Codable, Sendable, Equatable {
    public let part: String
    public let ruleId: String
    public let message: String

    public init(
        part: String,
        ruleId: String,
        message: String
    ) {
        self.part = part
        self.ruleId = ruleId
        self.message = message
    }

    public enum CodingKeys: String, CodingKey {
        case part
        case ruleId = "rule_id"
        case message
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.part = try container.decode(String.self, forKey: .part)
        self.ruleId = try container.decode(String.self, forKey: .ruleId)
        self.message = try container.decode(String.self, forKey: .message)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(part, forKey: .part)
        try container.encode(ruleId, forKey: .ruleId)
        try container.encode(message, forKey: .message)
    }
}

public struct AttestedNameCitation: Codable, Sendable, Equatable {
    public let inscriptionId: String
    public let signum: String
    public let tokenIndex: Int
    public let object: String?
    public let findPlace: String?
    public let dating: String?
    public let carvedForm: String
    public let carvedRunes: String
    public let wiktionaryRunic: String
    public let wiktionaryEntryId: String?

    public init(
        inscriptionId: String,
        signum: String,
        tokenIndex: Int,
        object: String?,
        findPlace: String?,
        dating: String?,
        carvedForm: String,
        carvedRunes: String,
        wiktionaryRunic: String,
        wiktionaryEntryId: String?
    ) {
        self.inscriptionId = inscriptionId
        self.signum = signum
        self.tokenIndex = tokenIndex
        self.object = object
        self.findPlace = findPlace
        self.dating = dating
        self.carvedForm = carvedForm
        self.carvedRunes = carvedRunes
        self.wiktionaryRunic = wiktionaryRunic
        self.wiktionaryEntryId = wiktionaryEntryId
    }

    public enum CodingKeys: String, CodingKey {
        case inscriptionId = "inscription_id"
        case signum
        case tokenIndex = "token_index"
        case object
        case findPlace = "find_place"
        case dating
        case carvedForm = "carved_form"
        case carvedRunes = "carved_runes"
        case wiktionaryRunic = "wiktionary_runic"
        case wiktionaryEntryId = "wiktionary_entry_id"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.inscriptionId = try container.decode(String.self, forKey: .inscriptionId)
        self.signum = try container.decode(String.self, forKey: .signum)
        self.tokenIndex = try container.decode(Int.self, forKey: .tokenIndex)
        self.object = try container.decodeIfPresent(String.self, forKey: .object)
        self.findPlace = try container.decodeIfPresent(String.self, forKey: .findPlace)
        self.dating = try container.decodeIfPresent(String.self, forKey: .dating)
        self.carvedForm = try container.decode(String.self, forKey: .carvedForm)
        self.carvedRunes = try container.decode(String.self, forKey: .carvedRunes)
        self.wiktionaryRunic = try container.decode(String.self, forKey: .wiktionaryRunic)
        self.wiktionaryEntryId = try container.decodeIfPresent(String.self, forKey: .wiktionaryEntryId)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(inscriptionId, forKey: .inscriptionId)
        try container.encode(signum, forKey: .signum)
        try container.encode(tokenIndex, forKey: .tokenIndex)
        try container.encode(object, forKey: .object)
        try container.encode(findPlace, forKey: .findPlace)
        try container.encode(dating, forKey: .dating)
        try container.encode(carvedForm, forKey: .carvedForm)
        try container.encode(carvedRunes, forKey: .carvedRunes)
        try container.encode(wiktionaryRunic, forKey: .wiktionaryRunic)
        try container.encode(wiktionaryEntryId, forKey: .wiktionaryEntryId)
    }
}

public struct NameRunesInfo: Codable, Sendable, Equatable {
    public let text: String
    public let transliteration: String
    public let pairing: PairingRef
    public let rulePackVersion: String
    public let trace: [TraceStep]
    public let warnings: [WarningInfo]

    public init(
        text: String,
        transliteration: String,
        pairing: PairingRef,
        rulePackVersion: String,
        trace: [TraceStep],
        warnings: [WarningInfo]
    ) {
        self.text = text
        self.transliteration = transliteration
        self.pairing = pairing
        self.rulePackVersion = rulePackVersion
        self.trace = trace
        self.warnings = warnings
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case transliteration
        case pairing
        case rulePackVersion = "rule_pack_version"
        case trace
        case warnings
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
        self.pairing = try container.decode(PairingRef.self, forKey: .pairing)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
        self.trace = try container.decode([TraceStep].self, forKey: .trace)
        self.warnings = try container.decode([WarningInfo].self, forKey: .warnings)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(transliteration, forKey: .transliteration)
        try container.encode(pairing, forKey: .pairing)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
        try container.encode(trace, forKey: .trace)
        try container.encode(warnings, forKey: .warnings)
    }
}

public struct NameResult: Codable, Sendable, Equatable {
    public let name: String
    public let nominative: String
    public let language: String
    public let `class`: String
    public let classLabel: String
    public let gender: Gender
    public let label: NameLabelKind
    public let wiktionaryEntryId: String?
    public let inscriptions: [AttestedNameCitation]
    public let carvedForm: String?
    public let carvedRunes: String?
    public let first: NameElementPartInfo
    public let second: NameElementPartInfo
    public let warnings: [NameWarningInfo]
    public let runes: NameRunesInfo
    public let paradigm: [ParadigmRow]
    public let inscriptionsAttribution: String?

    public init(
        name: String,
        nominative: String,
        language: String,
        `class`: String,
        classLabel: String,
        gender: Gender,
        label: NameLabelKind,
        wiktionaryEntryId: String?,
        inscriptions: [AttestedNameCitation],
        carvedForm: String?,
        carvedRunes: String?,
        first: NameElementPartInfo,
        second: NameElementPartInfo,
        warnings: [NameWarningInfo],
        runes: NameRunesInfo,
        paradigm: [ParadigmRow],
        inscriptionsAttribution: String?
    ) {
        self.name = name
        self.nominative = nominative
        self.language = language
        self.`class` = `class`
        self.classLabel = classLabel
        self.gender = gender
        self.label = label
        self.wiktionaryEntryId = wiktionaryEntryId
        self.inscriptions = inscriptions
        self.carvedForm = carvedForm
        self.carvedRunes = carvedRunes
        self.first = first
        self.second = second
        self.warnings = warnings
        self.runes = runes
        self.paradigm = paradigm
        self.inscriptionsAttribution = inscriptionsAttribution
    }

    public enum CodingKeys: String, CodingKey {
        case name
        case nominative
        case language
        case `class`
        case classLabel = "class_label"
        case gender
        case label
        case wiktionaryEntryId = "wiktionary_entry_id"
        case inscriptions
        case carvedForm = "carved_form"
        case carvedRunes = "carved_runes"
        case first
        case second
        case warnings
        case runes
        case paradigm
        case inscriptionsAttribution = "inscriptions_attribution"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.nominative = try container.decode(String.self, forKey: .nominative)
        self.language = try container.decode(String.self, forKey: .language)
        self.`class` = try container.decode(String.self, forKey: .`class`)
        self.classLabel = try container.decode(String.self, forKey: .classLabel)
        self.gender = try container.decode(Gender.self, forKey: .gender)
        self.label = try container.decode(NameLabelKind.self, forKey: .label)
        self.wiktionaryEntryId = try container.decodeIfPresent(String.self, forKey: .wiktionaryEntryId)
        self.inscriptions = try container.decode([AttestedNameCitation].self, forKey: .inscriptions)
        self.carvedForm = try container.decodeIfPresent(String.self, forKey: .carvedForm)
        self.carvedRunes = try container.decodeIfPresent(String.self, forKey: .carvedRunes)
        self.first = try container.decode(NameElementPartInfo.self, forKey: .first)
        self.second = try container.decode(NameElementPartInfo.self, forKey: .second)
        self.warnings = try container.decode([NameWarningInfo].self, forKey: .warnings)
        self.runes = try container.decode(NameRunesInfo.self, forKey: .runes)
        self.paradigm = try container.decode([ParadigmRow].self, forKey: .paradigm)
        self.inscriptionsAttribution = try container.decodeIfPresent(String.self, forKey: .inscriptionsAttribution)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(nominative, forKey: .nominative)
        try container.encode(language, forKey: .language)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(classLabel, forKey: .classLabel)
        try container.encode(gender, forKey: .gender)
        try container.encode(label, forKey: .label)
        try container.encode(wiktionaryEntryId, forKey: .wiktionaryEntryId)
        try container.encode(inscriptions, forKey: .inscriptions)
        try container.encode(carvedForm, forKey: .carvedForm)
        try container.encode(carvedRunes, forKey: .carvedRunes)
        try container.encode(first, forKey: .first)
        try container.encode(second, forKey: .second)
        try container.encode(warnings, forKey: .warnings)
        try container.encode(runes, forKey: .runes)
        try container.encode(paradigm, forKey: .paradigm)
        try container.encode(inscriptionsAttribution, forKey: .inscriptionsAttribution)
    }
}

public struct NameElementListItem: Codable, Sendable, Equatable {
    public let entryId: String
    public let lemma: String
    public let forms: [String]
    public let glossPreview: String
    public let evidence: [NameEvidenceInfo]

    public init(
        entryId: String,
        lemma: String,
        forms: [String],
        glossPreview: String,
        evidence: [NameEvidenceInfo]
    ) {
        self.entryId = entryId
        self.lemma = lemma
        self.forms = forms
        self.glossPreview = glossPreview
        self.evidence = evidence
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case lemma
        case forms
        case glossPreview = "gloss_preview"
        case evidence
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.forms = try container.decode([String].self, forKey: .forms)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.evidence = try container.decode([NameEvidenceInfo].self, forKey: .evidence)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(forms, forKey: .forms)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(evidence, forKey: .evidence)
    }
}

public struct NameSecondElementListItem: Codable, Sendable, Equatable {
    public let entryId: String
    public let lemma: String
    public let endingForm: String
    public let `class`: String
    public let gender: Gender
    public let femaleEnding: String?
    public let glossPreview: String
    public let evidence: [NameEvidenceInfo]

    public init(
        entryId: String,
        lemma: String,
        endingForm: String,
        `class`: String,
        gender: Gender,
        femaleEnding: String?,
        glossPreview: String,
        evidence: [NameEvidenceInfo]
    ) {
        self.entryId = entryId
        self.lemma = lemma
        self.endingForm = endingForm
        self.`class` = `class`
        self.gender = gender
        self.femaleEnding = femaleEnding
        self.glossPreview = glossPreview
        self.evidence = evidence
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case lemma
        case endingForm = "ending_form"
        case `class`
        case gender
        case femaleEnding = "female_ending"
        case glossPreview = "gloss_preview"
        case evidence
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.endingForm = try container.decode(String.self, forKey: .endingForm)
        self.`class` = try container.decode(String.self, forKey: .`class`)
        self.gender = try container.decode(Gender.self, forKey: .gender)
        self.femaleEnding = try container.decodeIfPresent(String.self, forKey: .femaleEnding)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.evidence = try container.decode([NameEvidenceInfo].self, forKey: .evidence)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(endingForm, forKey: .endingForm)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(gender, forKey: .gender)
        try container.encode(femaleEnding, forKey: .femaleEnding)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(evidence, forKey: .evidence)
    }
}

public struct NameElementsResult: Codable, Sendable, Equatable {
    public let language: String
    public let dumpDate: String
    public let inscriptionsRelease: String
    public let firstElements: [NameElementListItem]
    public let secondElements: [NameSecondElementListItem]
    public let inscriptionsAttribution: String?

    public init(
        language: String,
        dumpDate: String,
        inscriptionsRelease: String,
        firstElements: [NameElementListItem],
        secondElements: [NameSecondElementListItem],
        inscriptionsAttribution: String?
    ) {
        self.language = language
        self.dumpDate = dumpDate
        self.inscriptionsRelease = inscriptionsRelease
        self.firstElements = firstElements
        self.secondElements = secondElements
        self.inscriptionsAttribution = inscriptionsAttribution
    }

    public enum CodingKeys: String, CodingKey {
        case language
        case dumpDate = "dump_date"
        case inscriptionsRelease = "inscriptions_release"
        case firstElements = "first_elements"
        case secondElements = "second_elements"
        case inscriptionsAttribution = "inscriptions_attribution"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decode(String.self, forKey: .language)
        self.dumpDate = try container.decode(String.self, forKey: .dumpDate)
        self.inscriptionsRelease = try container.decode(String.self, forKey: .inscriptionsRelease)
        self.firstElements = try container.decode([NameElementListItem].self, forKey: .firstElements)
        self.secondElements = try container.decode([NameSecondElementListItem].self, forKey: .secondElements)
        self.inscriptionsAttribution = try container.decodeIfPresent(String.self, forKey: .inscriptionsAttribution)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(language, forKey: .language)
        try container.encode(dumpDate, forKey: .dumpDate)
        try container.encode(inscriptionsRelease, forKey: .inscriptionsRelease)
        try container.encode(firstElements, forKey: .firstElements)
        try container.encode(secondElements, forKey: .secondElements)
        try container.encode(inscriptionsAttribution, forKey: .inscriptionsAttribution)
    }
}

public enum CompareCaseScope: Codable, Sendable, Equatable, Hashable {
    case singular
    case strongMasculineSingular
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .singular: return "singular"
        case .strongMasculineSingular: return "strong_masculine_singular"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "singular": self = .singular
        case "strong_masculine_singular": self = .strongMasculineSingular
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct CompareCases: Codable, Sendable, Equatable {
    public let scope: CompareCaseScope?
    public let nominative: [String]
    public let accusative: [String]
    public let genitive: [String]
    public let dative: [String]

    public init(
        scope: CompareCaseScope?,
        nominative: [String],
        accusative: [String],
        genitive: [String],
        dative: [String]
    ) {
        self.scope = scope
        self.nominative = nominative
        self.accusative = accusative
        self.genitive = genitive
        self.dative = dative
    }

    public enum CodingKeys: String, CodingKey {
        case scope
        case nominative
        case accusative
        case genitive
        case dative
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.scope = try container.decodeIfPresent(CompareCaseScope.self, forKey: .scope)
        self.nominative = try container.decode([String].self, forKey: .nominative)
        self.accusative = try container.decode([String].self, forKey: .accusative)
        self.genitive = try container.decode([String].self, forKey: .genitive)
        self.dative = try container.decode([String].self, forKey: .dative)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(scope, forKey: .scope)
        try container.encode(nominative, forKey: .nominative)
        try container.encode(accusative, forKey: .accusative)
        try container.encode(genitive, forKey: .genitive)
        try container.encode(dative, forKey: .dative)
    }
}

public struct CompareRime: Codable, Sendable, Equatable {
    public let nucleus: String
    public let coda: String
    public let total: Int

    public init(
        nucleus: String,
        coda: String,
        total: Int
    ) {
        self.nucleus = nucleus
        self.coda = coda
        self.total = total
    }

    public enum CodingKeys: String, CodingKey {
        case nucleus
        case coda
        case total
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.nucleus = try container.decode(String.self, forKey: .nucleus)
        self.coda = try container.decode(String.self, forKey: .coda)
        self.total = try container.decode(Int.self, forKey: .total)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(nucleus, forKey: .nucleus)
        try container.encode(coda, forKey: .coda)
        try container.encode(total, forKey: .total)
    }
}

public enum CompareAttestationKind: Codable, Sendable, Equatable, Hashable {
    case direct
    case compound
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .direct: return "direct"
        case .compound: return "compound"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "direct": self = .direct
        case "compound": self = .compound
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct CompareAttestation: Codable, Sendable, Equatable {
    public let inscriptionId: String
    public let signum: String
    public let form: String
    public let kind: CompareAttestationKind

    public init(
        inscriptionId: String,
        signum: String,
        form: String,
        kind: CompareAttestationKind
    ) {
        self.inscriptionId = inscriptionId
        self.signum = signum
        self.form = form
        self.kind = kind
    }

    public enum CodingKeys: String, CodingKey {
        case inscriptionId = "inscription_id"
        case signum
        case form
        case kind
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.inscriptionId = try container.decode(String.self, forKey: .inscriptionId)
        self.signum = try container.decode(String.self, forKey: .signum)
        self.form = try container.decode(String.self, forKey: .form)
        self.kind = try container.decode(CompareAttestationKind.self, forKey: .kind)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(inscriptionId, forKey: .inscriptionId)
        try container.encode(signum, forKey: .signum)
        try container.encode(form, forKey: .form)
        try container.encode(kind, forKey: .kind)
    }
}

public struct CompareWord: Codable, Sendable, Equatable {
    public let entryId: String
    public let language: String
    public let lemma: String
    public let label: Label
    public let runes: String?
    public let runeCount: Int
    public let meaning: String
    public let pos: String
    public let gender: Gender?
    public let `class`: String?
    public let stave: StaveInfo?
    public let rime: CompareRime?
    public let attestations: [CompareAttestation]
    public let cases: CompareCases

    public init(
        entryId: String,
        language: String,
        lemma: String,
        label: Label,
        runes: String?,
        runeCount: Int,
        meaning: String,
        pos: String,
        gender: Gender?,
        `class`: String?,
        stave: StaveInfo?,
        rime: CompareRime?,
        attestations: [CompareAttestation],
        cases: CompareCases
    ) {
        self.entryId = entryId
        self.language = language
        self.lemma = lemma
        self.label = label
        self.runes = runes
        self.runeCount = runeCount
        self.meaning = meaning
        self.pos = pos
        self.gender = gender
        self.`class` = `class`
        self.stave = stave
        self.rime = rime
        self.attestations = attestations
        self.cases = cases
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case language
        case lemma
        case label
        case runes
        case runeCount = "rune_count"
        case meaning
        case pos
        case gender
        case `class`
        case stave
        case rime
        case attestations
        case cases
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.language = try container.decode(String.self, forKey: .language)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.label = try container.decode(Label.self, forKey: .label)
        self.runes = try container.decodeIfPresent(String.self, forKey: .runes)
        self.runeCount = try container.decode(Int.self, forKey: .runeCount)
        self.meaning = try container.decode(String.self, forKey: .meaning)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.gender = try container.decodeIfPresent(Gender.self, forKey: .gender)
        self.`class` = try container.decodeIfPresent(String.self, forKey: .`class`)
        self.stave = try container.decodeIfPresent(StaveInfo.self, forKey: .stave)
        self.rime = try container.decodeIfPresent(CompareRime.self, forKey: .rime)
        self.attestations = try container.decode([CompareAttestation].self, forKey: .attestations)
        self.cases = try container.decode(CompareCases.self, forKey: .cases)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(language, forKey: .language)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(label, forKey: .label)
        try container.encode(runes, forKey: .runes)
        try container.encode(runeCount, forKey: .runeCount)
        try container.encode(meaning, forKey: .meaning)
        try container.encode(pos, forKey: .pos)
        try container.encode(gender, forKey: .gender)
        try container.encode(`class`, forKey: .`class`)
        try container.encode(stave, forKey: .stave)
        try container.encode(rime, forKey: .rime)
        try container.encode(attestations, forKey: .attestations)
        try container.encode(cases, forKey: .cases)
    }
}

public struct CompareAlliterationGroup: Codable, Sendable, Equatable {
    public let stave: String
    public let isVowel: Bool
    public let entryIds: [String]

    public init(
        stave: String,
        isVowel: Bool,
        entryIds: [String]
    ) {
        self.stave = stave
        self.isVowel = isVowel
        self.entryIds = entryIds
    }

    public enum CodingKeys: String, CodingKey {
        case stave
        case isVowel = "is_vowel"
        case entryIds = "entry_ids"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.stave = try container.decode(String.self, forKey: .stave)
        self.isVowel = try container.decode(Bool.self, forKey: .isVowel)
        self.entryIds = try container.decode([String].self, forKey: .entryIds)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(stave, forKey: .stave)
        try container.encode(isVowel, forKey: .isVowel)
        try container.encode(entryIds, forKey: .entryIds)
    }
}

public struct CompareRhymeGroup: Codable, Sendable, Equatable {
    public let rime: RimeInfo
    public let entryIds: [String]

    public init(rime: RimeInfo, entryIds: [String]) {
        self.rime = rime
        self.entryIds = entryIds
    }

    public enum CodingKeys: String, CodingKey {
        case rime
        case entryIds = "entry_ids"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.rime = try container.decode(RimeInfo.self, forKey: .rime)
        self.entryIds = try container.decode([String].self, forKey: .entryIds)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(rime, forKey: .rime)
        try container.encode(entryIds, forKey: .entryIds)
    }
}

public struct CompareAmbiguous: Codable, Sendable, Equatable {
    public let word: String
    public let candidates: [EntrySummary]

    public init(word: String, candidates: [EntrySummary]) {
        self.word = word
        self.candidates = candidates
    }

    public enum CodingKeys: String, CodingKey {
        case word
        case candidates
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.word = try container.decode(String.self, forKey: .word)
        self.candidates = try container.decode([EntrySummary].self, forKey: .candidates)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(word, forKey: .word)
        try container.encode(candidates, forKey: .candidates)
    }
}

public struct ComparePayload: Codable, Sendable, Equatable {
    public let words: [CompareWord]
    public let alliterationGroups: [CompareAlliterationGroup]
    public let rhymeGroups: [CompareRhymeGroup]
    public let inscriptionsSource: InscriptionSourceInfo?
    public let inscriptionsSources: [InscriptionSourceInfo]?

    public init(
        words: [CompareWord],
        alliterationGroups: [CompareAlliterationGroup],
        rhymeGroups: [CompareRhymeGroup],
        inscriptionsSource: InscriptionSourceInfo?,
        inscriptionsSources: [InscriptionSourceInfo]? = nil
    ) {
        self.words = words
        self.alliterationGroups = alliterationGroups
        self.rhymeGroups = rhymeGroups
        self.inscriptionsSource = inscriptionsSource
        self.inscriptionsSources = inscriptionsSources
    }

    public enum CodingKeys: String, CodingKey {
        case words
        case alliterationGroups = "alliteration_groups"
        case rhymeGroups = "rhyme_groups"
        case inscriptionsSource = "inscriptions_source"
        case inscriptionsSources = "inscriptions_sources"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.words = try container.decode([CompareWord].self, forKey: .words)
        self.alliterationGroups = try container.decode([CompareAlliterationGroup].self, forKey: .alliterationGroups)
        self.rhymeGroups = try container.decode([CompareRhymeGroup].self, forKey: .rhymeGroups)
        self.inscriptionsSource = try container.decodeIfPresent(InscriptionSourceInfo.self, forKey: .inscriptionsSource)
        self.inscriptionsSources = try container.decodeIfPresent([InscriptionSourceInfo].self, forKey: .inscriptionsSources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(words, forKey: .words)
        try container.encode(alliterationGroups, forKey: .alliterationGroups)
        try container.encode(rhymeGroups, forKey: .rhymeGroups)
        try container.encode(inscriptionsSource, forKey: .inscriptionsSource)
        try container.encodeIfPresent(inscriptionsSources, forKey: .inscriptionsSources)
    }
}

public enum CompareResult: Codable, Sendable, Equatable {
    case compared(ComparePayload)
    case ambiguous(CompareAmbiguous)
    case unknown(JSONValue)

    private enum CodingKeys: String, CodingKey {
        case compared
        case ambiguous
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let payload = try container.decodeIfPresent(ComparePayload.self, forKey: .compared) {
            self = .compared(payload)
        } else if let ambiguous = try container.decodeIfPresent(CompareAmbiguous.self, forKey: .ambiguous) {
            self = .ambiguous(ambiguous)
        } else {
            self = .unknown(try JSONValue(from: decoder))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .compared(let payload):
            try container.encode(payload, forKey: .compared)
        case .ambiguous(let ambiguous):
            try container.encode(ambiguous, forKey: .ambiguous)
        case .unknown(let raw):
            try raw.encode(to: encoder)
        }
    }
}

public enum MetreSourceKind: Codable, Sendable, Equatable, Hashable {
    case composition
    case inscription
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .composition: return "composition"
        case .inscription: return "inscription"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "composition": self = .composition
        case "inscription": self = .inscription
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct MetreInscriptionCitation: Codable, Sendable, Equatable {
    public let id: String
    public let signum: String
    public let rundataSignum: String
    public let section: String?
    public let readingKind: String
    public let attribution: String

    public init(
        id: String,
        signum: String,
        rundataSignum: String,
        section: String?,
        readingKind: String,
        attribution: String
    ) {
        self.id = id
        self.signum = signum
        self.rundataSignum = rundataSignum
        self.section = section
        self.readingKind = readingKind
        self.attribution = attribution
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case signum
        case rundataSignum = "rundata_signum"
        case section
        case readingKind = "reading_kind"
        case attribution
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.signum = try container.decode(String.self, forKey: .signum)
        self.rundataSignum = try container.decode(String.self, forKey: .rundataSignum)
        self.section = try container.decodeIfPresent(String.self, forKey: .section)
        self.readingKind = try container.decode(String.self, forKey: .readingKind)
        self.attribution = try container.decode(String.self, forKey: .attribution)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(signum, forKey: .signum)
        try container.encode(rundataSignum, forKey: .rundataSignum)
        try container.encode(section, forKey: .section)
        try container.encode(readingKind, forKey: .readingKind)
        try container.encode(attribution, forKey: .attribution)
    }
}

public struct MetreSource: Codable, Sendable, Equatable {
    public let kind: MetreSourceKind
    public let label: String
    public let inscription: MetreInscriptionCitation?

    public init(
        kind: MetreSourceKind,
        label: String,
        inscription: MetreInscriptionCitation?
    ) {
        self.kind = kind
        self.label = label
        self.inscription = inscription
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case label
        case inscription
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(MetreSourceKind.self, forKey: .kind)
        self.label = try container.decode(String.self, forKey: .label)
        self.inscription = try container.decodeIfPresent(MetreInscriptionCitation.self, forKey: .inscription)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(label, forKey: .label)
        try container.encode(inscription, forKey: .inscription)
    }
}

public enum MetreVerdict: Codable, Sendable, Equatable, Hashable {
    case fits
    case close
    case doesNotFit
    case cannotTell
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .fits: return "fits"
        case .close: return "close"
        case .doesNotFit: return "does_not_fit"
        case .cannotTell: return "cannot_tell"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "fits": self = .fits
        case "close": self = .close
        case "does_not_fit": self = .doesNotFit
        case "cannot_tell": self = .cannotTell
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum MetreUsage: Codable, Sendable, Equatable, Hashable {
    case periodForm
    case modernUse
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .periodForm: return "period_form"
        case .modernUse: return "modern_use"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "period_form": self = .periodForm
        case "modern_use": self = .modernUse
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum MetreDivision: Codable, Sendable, Equatable, Hashable {
    case given
    case chosenByWurda
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .given: return "given"
        case .chosenByWurda: return "chosen_by_wurda"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "given": self = .given
        case "chosen_by_wurda": self = .chosenByWurda
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum MetreLineRole: Codable, Sendable, Equatable, Hashable {
    case onVerse
    case offVerse
    case fullLine
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .onVerse: return "on_verse"
        case .offVerse: return "off_verse"
        case .fullLine: return "full_line"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "on_verse": self = .onVerse
        case "off_verse": self = .offVerse
        case "full_line": self = .fullLine
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum MetreRuleStatus: Codable, Sendable, Equatable, Hashable {
    case pass
    case miss
    case unknown
    case unrecognized(String)

    public var rawValue: String {
        switch self {
        case .pass: return "pass"
        case .miss: return "miss"
        case .unknown: return "unknown"
        case .unrecognized(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "pass": self = .pass
        case "miss": self = .miss
        case "unknown": self = .unknown
        default: self = .unrecognized(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct MetreAssumption: Codable, Sendable, Equatable {
    public let lineIndex: Int?
    public let code: String
    public let detail: String

    public init(
        lineIndex: Int?,
        code: String,
        detail: String
    ) {
        self.lineIndex = lineIndex
        self.code = code
        self.detail = detail
    }

    public enum CodingKeys: String, CodingKey {
        case lineIndex = "line_index"
        case code
        case detail
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.lineIndex = try container.decodeIfPresent(Int.self, forKey: .lineIndex)
        self.code = try container.decode(String.self, forKey: .code)
        self.detail = try container.decode(String.self, forKey: .detail)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lineIndex, forKey: .lineIndex)
        try container.encode(code, forKey: .code)
        try container.encode(detail, forKey: .detail)
    }
}

public struct MetreStave: Codable, Sendable, Equatable {
    public let wordIndex: Int
    public let word: String
    public let stave: String
    public let isHeadStave: Bool
    public let promoted: Bool

    public init(
        wordIndex: Int,
        word: String,
        stave: String,
        isHeadStave: Bool,
        promoted: Bool
    ) {
        self.wordIndex = wordIndex
        self.word = word
        self.stave = stave
        self.isHeadStave = isHeadStave
        self.promoted = promoted
    }

    public enum CodingKeys: String, CodingKey {
        case wordIndex = "word_index"
        case word
        case stave
        case isHeadStave = "is_head_stave"
        case promoted
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.wordIndex = try container.decode(Int.self, forKey: .wordIndex)
        self.word = try container.decode(String.self, forKey: .word)
        self.stave = try container.decode(String.self, forKey: .stave)
        self.isHeadStave = try container.decode(Bool.self, forKey: .isHeadStave)
        self.promoted = try container.decode(Bool.self, forKey: .promoted)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(wordIndex, forKey: .wordIndex)
        try container.encode(word, forKey: .word)
        try container.encode(stave, forKey: .stave)
        try container.encode(isHeadStave, forKey: .isHeadStave)
        try container.encode(promoted, forKey: .promoted)
    }
}

public enum MetreRhymeKind: Codable, Sendable, Equatable, Hashable {
    case full
    case half
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .full: return "full"
        case .half: return "half"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "full": self = .full
        case "half": self = .half
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct MetreRhyme: Codable, Sendable, Equatable {
    public let kind: MetreRhymeKind
    public let firstWordIndex: Int
    public let firstWord: String
    public let firstSyllable: Int
    public let firstSegment: String
    public let secondWordIndex: Int
    public let secondWord: String
    public let secondSyllable: Int
    public let secondSegment: String
    public let secondIsPenultimate: Bool
    public let usedVowelEquivalence: Bool

    public init(
        kind: MetreRhymeKind,
        firstWordIndex: Int,
        firstWord: String,
        firstSyllable: Int,
        firstSegment: String,
        secondWordIndex: Int,
        secondWord: String,
        secondSyllable: Int,
        secondSegment: String,
        secondIsPenultimate: Bool,
        usedVowelEquivalence: Bool
    ) {
        self.kind = kind
        self.firstWordIndex = firstWordIndex
        self.firstWord = firstWord
        self.firstSyllable = firstSyllable
        self.firstSegment = firstSegment
        self.secondWordIndex = secondWordIndex
        self.secondWord = secondWord
        self.secondSyllable = secondSyllable
        self.secondSegment = secondSegment
        self.secondIsPenultimate = secondIsPenultimate
        self.usedVowelEquivalence = usedVowelEquivalence
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case firstWordIndex = "first_word_index"
        case firstWord = "first_word"
        case firstSyllable = "first_syllable"
        case firstSegment = "first_segment"
        case secondWordIndex = "second_word_index"
        case secondWord = "second_word"
        case secondSyllable = "second_syllable"
        case secondSegment = "second_segment"
        case secondIsPenultimate = "second_is_penultimate"
        case usedVowelEquivalence = "used_vowel_equivalence"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(MetreRhymeKind.self, forKey: .kind)
        self.firstWordIndex = try container.decode(Int.self, forKey: .firstWordIndex)
        self.firstWord = try container.decode(String.self, forKey: .firstWord)
        self.firstSyllable = try container.decode(Int.self, forKey: .firstSyllable)
        self.firstSegment = try container.decode(String.self, forKey: .firstSegment)
        self.secondWordIndex = try container.decode(Int.self, forKey: .secondWordIndex)
        self.secondWord = try container.decode(String.self, forKey: .secondWord)
        self.secondSyllable = try container.decode(Int.self, forKey: .secondSyllable)
        self.secondSegment = try container.decode(String.self, forKey: .secondSegment)
        self.secondIsPenultimate = try container.decode(Bool.self, forKey: .secondIsPenultimate)
        self.usedVowelEquivalence = try container.decode(Bool.self, forKey: .usedVowelEquivalence)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(firstWordIndex, forKey: .firstWordIndex)
        try container.encode(firstWord, forKey: .firstWord)
        try container.encode(firstSyllable, forKey: .firstSyllable)
        try container.encode(firstSegment, forKey: .firstSegment)
        try container.encode(secondWordIndex, forKey: .secondWordIndex)
        try container.encode(secondWord, forKey: .secondWord)
        try container.encode(secondSyllable, forKey: .secondSyllable)
        try container.encode(secondSegment, forKey: .secondSegment)
        try container.encode(secondIsPenultimate, forKey: .secondIsPenultimate)
        try container.encode(usedVowelEquivalence, forKey: .usedVowelEquivalence)
    }
}

public struct MetreRuleOutcome: Codable, Sendable, Equatable {
    public let rule: String
    public let status: MetreRuleStatus
    public let reasonCode: String
    public let detail: String
    public let source: String

    public init(
        rule: String,
        status: MetreRuleStatus,
        reasonCode: String,
        detail: String,
        source: String
    ) {
        self.rule = rule
        self.status = status
        self.reasonCode = reasonCode
        self.detail = detail
        self.source = source
    }

    public enum CodingKeys: String, CodingKey {
        case rule
        case status
        case reasonCode = "reason_code"
        case detail
        case source
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.rule = try container.decode(String.self, forKey: .rule)
        self.status = try container.decode(MetreRuleStatus.self, forKey: .status)
        self.reasonCode = try container.decode(String.self, forKey: .reasonCode)
        self.detail = try container.decode(String.self, forKey: .detail)
        self.source = try container.decode(String.self, forKey: .source)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(rule, forKey: .rule)
        try container.encode(status, forKey: .status)
        try container.encode(reasonCode, forKey: .reasonCode)
        try container.encode(detail, forKey: .detail)
        try container.encode(source, forKey: .source)
    }
}

public struct MetreLine: Codable, Sendable, Equatable {
    public let index: Int
    public let role: MetreLineRole
    public let words: [String]
    public let rawSyllables: Int
    public let resolvedSyllables: Int
    public let stressedWords: [Int]
    public let staves: [MetreStave]
    public let headStave: String?
    public let rhymes: [MetreRhyme]
    public let rules: [MetreRuleOutcome]

    public init(
        index: Int,
        role: MetreLineRole,
        words: [String],
        rawSyllables: Int,
        resolvedSyllables: Int,
        stressedWords: [Int],
        staves: [MetreStave],
        headStave: String?,
        rhymes: [MetreRhyme],
        rules: [MetreRuleOutcome]
    ) {
        self.index = index
        self.role = role
        self.words = words
        self.rawSyllables = rawSyllables
        self.resolvedSyllables = resolvedSyllables
        self.stressedWords = stressedWords
        self.staves = staves
        self.headStave = headStave
        self.rhymes = rhymes
        self.rules = rules
    }

    public enum CodingKeys: String, CodingKey {
        case index
        case role
        case words
        case rawSyllables = "raw_syllables"
        case resolvedSyllables = "resolved_syllables"
        case stressedWords = "stressed_words"
        case staves
        case headStave = "head_stave"
        case rhymes
        case rules
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.index = try container.decode(Int.self, forKey: .index)
        self.role = try container.decode(MetreLineRole.self, forKey: .role)
        self.words = try container.decode([String].self, forKey: .words)
        self.rawSyllables = try container.decode(Int.self, forKey: .rawSyllables)
        self.resolvedSyllables = try container.decode(Int.self, forKey: .resolvedSyllables)
        self.stressedWords = try container.decode([Int].self, forKey: .stressedWords)
        self.staves = try container.decode([MetreStave].self, forKey: .staves)
        self.headStave = try container.decodeIfPresent(String.self, forKey: .headStave)
        self.rhymes = try container.decode([MetreRhyme].self, forKey: .rhymes)
        self.rules = try container.decode([MetreRuleOutcome].self, forKey: .rules)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(index, forKey: .index)
        try container.encode(role, forKey: .role)
        try container.encode(words, forKey: .words)
        try container.encode(rawSyllables, forKey: .rawSyllables)
        try container.encode(resolvedSyllables, forKey: .resolvedSyllables)
        try container.encode(stressedWords, forKey: .stressedWords)
        try container.encode(staves, forKey: .staves)
        try container.encode(headStave, forKey: .headStave)
        try container.encode(rhymes, forKey: .rhymes)
        try container.encode(rules, forKey: .rules)
    }
}

public struct MetreCheckItem: Codable, Sendable, Equatable {
    public let metreId: String
    public let metreName: String
    public let usage: MetreUsage
    public let usageNote: String?
    public let verdict: MetreVerdict
    public let fragment: Bool
    public let division: MetreDivision
    public let equallyGoodDivisions: Int
    public let assumptions: [MetreAssumption]
    public let lines: [MetreLine]

    public init(
        metreId: String,
        metreName: String,
        usage: MetreUsage,
        usageNote: String?,
        verdict: MetreVerdict,
        fragment: Bool,
        division: MetreDivision,
        equallyGoodDivisions: Int,
        assumptions: [MetreAssumption],
        lines: [MetreLine]
    ) {
        self.metreId = metreId
        self.metreName = metreName
        self.usage = usage
        self.usageNote = usageNote
        self.verdict = verdict
        self.fragment = fragment
        self.division = division
        self.equallyGoodDivisions = equallyGoodDivisions
        self.assumptions = assumptions
        self.lines = lines
    }

    public enum CodingKeys: String, CodingKey {
        case metreId = "metre_id"
        case metreName = "metre_name"
        case usage
        case usageNote = "usage_note"
        case verdict
        case fragment
        case division
        case equallyGoodDivisions = "equally_good_divisions"
        case assumptions
        case lines
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.metreId = try container.decode(String.self, forKey: .metreId)
        self.metreName = try container.decode(String.self, forKey: .metreName)
        self.usage = try container.decode(MetreUsage.self, forKey: .usage)
        self.usageNote = try container.decodeIfPresent(String.self, forKey: .usageNote)
        self.verdict = try container.decode(MetreVerdict.self, forKey: .verdict)
        self.fragment = try container.decode(Bool.self, forKey: .fragment)
        self.division = try container.decode(MetreDivision.self, forKey: .division)
        self.equallyGoodDivisions = try container.decode(Int.self, forKey: .equallyGoodDivisions)
        self.assumptions = try container.decode([MetreAssumption].self, forKey: .assumptions)
        self.lines = try container.decode([MetreLine].self, forKey: .lines)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(metreId, forKey: .metreId)
        try container.encode(metreName, forKey: .metreName)
        try container.encode(usage, forKey: .usage)
        try container.encode(usageNote, forKey: .usageNote)
        try container.encode(verdict, forKey: .verdict)
        try container.encode(fragment, forKey: .fragment)
        try container.encode(division, forKey: .division)
        try container.encode(equallyGoodDivisions, forKey: .equallyGoodDivisions)
        try container.encode(assumptions, forKey: .assumptions)
        try container.encode(lines, forKey: .lines)
    }
}

public struct MetreSuggestion: Codable, Sendable, Equatable {
    public let lineIndex: Int
    public let stave: String?
    public let missingKind: String
    public let word: String?
    public let command: String
    public let reason: String

    public init(
        lineIndex: Int,
        stave: String?,
        missingKind: String,
        word: String?,
        command: String,
        reason: String
    ) {
        self.lineIndex = lineIndex
        self.stave = stave
        self.missingKind = missingKind
        self.word = word
        self.command = command
        self.reason = reason
    }

    public enum CodingKeys: String, CodingKey {
        case lineIndex = "line_index"
        case stave
        case missingKind = "missing_kind"
        case word
        case command
        case reason
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.lineIndex = try container.decode(Int.self, forKey: .lineIndex)
        self.stave = try container.decodeIfPresent(String.self, forKey: .stave)
        self.missingKind = try container.decode(String.self, forKey: .missingKind)
        self.word = try container.decodeIfPresent(String.self, forKey: .word)
        self.command = try container.decode(String.self, forKey: .command)
        self.reason = try container.decode(String.self, forKey: .reason)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lineIndex, forKey: .lineIndex)
        try container.encode(stave, forKey: .stave)
        try container.encode(missingKind, forKey: .missingKind)
        try container.encode(word, forKey: .word)
        try container.encode(command, forKey: .command)
        try container.encode(reason, forKey: .reason)
    }
}

public struct MetreResult: Codable, Sendable, Equatable {
    public let source: MetreSource
    public let language: String
    public let rulePackVersion: String
    public let notFoundWords: [String]
    public let suggestions: [MetreSuggestion]
    public let metres: [MetreCheckItem]

    public init(
        source: MetreSource,
        language: String,
        rulePackVersion: String,
        notFoundWords: [String],
        suggestions: [MetreSuggestion],
        metres: [MetreCheckItem]
    ) {
        self.source = source
        self.language = language
        self.rulePackVersion = rulePackVersion
        self.notFoundWords = notFoundWords
        self.suggestions = suggestions
        self.metres = metres
    }

    public enum CodingKeys: String, CodingKey {
        case source
        case language
        case rulePackVersion = "rule_pack_version"
        case notFoundWords = "not_found_words"
        case suggestions
        case metres
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.source = try container.decode(MetreSource.self, forKey: .source)
        self.language = try container.decode(String.self, forKey: .language)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
        self.notFoundWords = try container.decode([String].self, forKey: .notFoundWords)
        self.suggestions = try container.decode([MetreSuggestion].self, forKey: .suggestions)
        self.metres = try container.decode([MetreCheckItem].self, forKey: .metres)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(source, forKey: .source)
        try container.encode(language, forKey: .language)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
        try container.encode(notFoundWords, forKey: .notFoundWords)
        try container.encode(suggestions, forKey: .suggestions)
        try container.encode(metres, forKey: .metres)
    }
}

public struct MetreListItem: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let period: String
    public let nativeLanguages: [String]
    public let stanzaLines: Int
    public let sources: [String]

    public init(
        id: String,
        name: String,
        description: String,
        period: String,
        nativeLanguages: [String],
        stanzaLines: Int,
        sources: [String]
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.period = period
        self.nativeLanguages = nativeLanguages
        self.stanzaLines = stanzaLines
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case period
        case nativeLanguages = "native_languages"
        case stanzaLines = "stanza_lines"
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.description = try container.decode(String.self, forKey: .description)
        self.period = try container.decode(String.self, forKey: .period)
        self.nativeLanguages = try container.decode([String].self, forKey: .nativeLanguages)
        self.stanzaLines = try container.decode(Int.self, forKey: .stanzaLines)
        self.sources = try container.decode([String].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(description, forKey: .description)
        try container.encode(period, forKey: .period)
        try container.encode(nativeLanguages, forKey: .nativeLanguages)
        try container.encode(stanzaLines, forKey: .stanzaLines)
        try container.encode(sources, forKey: .sources)
    }
}

public struct MetreListResult: Codable, Sendable, Equatable {
    public let rulePackVersion: String
    public let metres: [MetreListItem]

    public init(rulePackVersion: String, metres: [MetreListItem]) {
        self.rulePackVersion = rulePackVersion
        self.metres = metres
    }

    public enum CodingKeys: String, CodingKey {
        case rulePackVersion = "rule_pack_version"
        case metres
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.rulePackVersion = try container.decode(String.self, forKey: .rulePackVersion)
        self.metres = try container.decode([MetreListItem].self, forKey: .metres)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(rulePackVersion, forKey: .rulePackVersion)
        try container.encode(metres, forKey: .metres)
    }
}

public enum CrossLinkDirection: Codable, Sendable, Equatable, Hashable {
    case outgoing
    case incoming
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .outgoing: return "outgoing"
        case .incoming: return "incoming"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "outgoing": self = .outgoing
        case "incoming": self = .incoming
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct CrossLinkInfo: Codable, Sendable, Equatable {
    public let entryId: String
    public let language: String
    public let lemma: String
    public let pos: String
    public let glossPreview: String
    public let direction: CrossLinkDirection
    public let relation: String?

    public init(
        entryId: String,
        language: String,
        lemma: String,
        pos: String,
        glossPreview: String,
        direction: CrossLinkDirection,
        relation: String? = nil
    ) {
        self.entryId = entryId
        self.language = language
        self.lemma = lemma
        self.pos = pos
        self.glossPreview = glossPreview
        self.direction = direction
        self.relation = relation
    }

    public enum CodingKeys: String, CodingKey {
        case entryId = "entry_id"
        case language
        case lemma
        case pos
        case glossPreview = "gloss_preview"
        case direction
        case relation
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.entryId = try container.decode(String.self, forKey: .entryId)
        self.language = try container.decode(String.self, forKey: .language)
        self.lemma = try container.decode(String.self, forKey: .lemma)
        self.pos = try container.decode(String.self, forKey: .pos)
        self.glossPreview = try container.decode(String.self, forKey: .glossPreview)
        self.direction = try container.decode(CrossLinkDirection.self, forKey: .direction)
        self.relation = try container.decodeIfPresent(String.self, forKey: .relation)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entryId, forKey: .entryId)
        try container.encode(language, forKey: .language)
        try container.encode(lemma, forKey: .lemma)
        try container.encode(pos, forKey: .pos)
        try container.encode(glossPreview, forKey: .glossPreview)
        try container.encode(direction, forKey: .direction)
        try container.encodeIfPresent(relation, forKey: .relation)
    }
}

public struct VariantRendering: Codable, Sendable, Equatable {
    public let pairingId: String
    public let scriptId: String
    public let scriptName: String
    public let text: String
    public let transliteration: String

    public init(
        pairingId: String,
        scriptId: String,
        scriptName: String,
        text: String,
        transliteration: String
    ) {
        self.pairingId = pairingId
        self.scriptId = scriptId
        self.scriptName = scriptName
        self.text = text
        self.transliteration = transliteration
    }

    public enum CodingKeys: String, CodingKey {
        case pairingId = "pairing_id"
        case scriptId = "script_id"
        case scriptName = "script_name"
        case text
        case transliteration
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.pairingId = try container.decode(String.self, forKey: .pairingId)
        self.scriptId = try container.decode(String.self, forKey: .scriptId)
        self.scriptName = try container.decode(String.self, forKey: .scriptName)
        self.text = try container.decode(String.self, forKey: .text)
        self.transliteration = try container.decode(String.self, forKey: .transliteration)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(pairingId, forKey: .pairingId)
        try container.encode(scriptId, forKey: .scriptId)
        try container.encode(scriptName, forKey: .scriptName)
        try container.encode(text, forKey: .text)
        try container.encode(transliteration, forKey: .transliteration)
    }
}

public struct Coordinates: Codable, Sendable, Equatable {
    public let lat: Double
    public let lon: Double

    public init(lat: Double, lon: Double) {
        self.lat = lat
        self.lon = lon
    }

    public enum CodingKeys: String, CodingKey {
        case lat
        case lon
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.lat = try container.decode(Double.self, forKey: .lat)
        self.lon = try container.decode(Double.self, forKey: .lon)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(lat, forKey: .lat)
        try container.encode(lon, forKey: .lon)
    }
}

public struct DamageSpan: Codable, Sendable, Equatable {
    public let kind: String
    public let start: Int
    public let end: Int

    public init(
        kind: String,
        start: Int,
        end: Int
    ) {
        self.kind = kind
        self.start = start
        self.end = end
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case start
        case end
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.start = try container.decode(Int.self, forKey: .start)
        self.end = try container.decode(Int.self, forKey: .end)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(start, forKey: .start)
        try container.encode(end, forKey: .end)
    }
}

public struct InscriptionLineInfo: Codable, Sendable, Equatable {
    public let index: Int
    public let text: String
    public let cleaned: String?
    public let runes: String?
    public let runesBasis: String?
    public let runesReason: String?
    public let damage: [DamageSpan]?

    public init(
        index: Int,
        text: String,
        cleaned: String? = nil,
        runes: String? = nil,
        runesBasis: String? = nil,
        runesReason: String? = nil,
        damage: [DamageSpan]? = nil
    ) {
        self.index = index
        self.text = text
        self.cleaned = cleaned
        self.runes = runes
        self.runesBasis = runesBasis
        self.runesReason = runesReason
        self.damage = damage
    }

    public enum CodingKeys: String, CodingKey {
        case index
        case text
        case cleaned
        case runes
        case runesBasis = "runes_basis"
        case runesReason = "runes_reason"
        case damage
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.index = try container.decode(Int.self, forKey: .index)
        self.text = try container.decode(String.self, forKey: .text)
        self.cleaned = try container.decodeIfPresent(String.self, forKey: .cleaned)
        self.runes = try container.decodeIfPresent(String.self, forKey: .runes)
        self.runesBasis = try container.decodeIfPresent(String.self, forKey: .runesBasis)
        self.runesReason = try container.decodeIfPresent(String.self, forKey: .runesReason)
        self.damage = try container.decodeIfPresent([DamageSpan].self, forKey: .damage)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(index, forKey: .index)
        try container.encode(text, forKey: .text)
        try container.encodeIfPresent(cleaned, forKey: .cleaned)
        try container.encodeIfPresent(runes, forKey: .runes)
        try container.encodeIfPresent(runesBasis, forKey: .runesBasis)
        try container.encodeIfPresent(runesReason, forKey: .runesReason)
        try container.encodeIfPresent(damage, forKey: .damage)
    }
}

public struct InscriptionSectionInfo: Codable, Sendable, Equatable {
    public let label: String
    public let variantGroup: String?
    public let period: String
    public let lines: [InscriptionLineInfo]

    public init(
        label: String,
        variantGroup: String? = nil,
        period: String,
        lines: [InscriptionLineInfo]
    ) {
        self.label = label
        self.variantGroup = variantGroup
        self.period = period
        self.lines = lines
    }

    public enum CodingKeys: String, CodingKey {
        case label
        case variantGroup = "variant_group"
        case period
        case lines
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.label = try container.decode(String.self, forKey: .label)
        self.variantGroup = try container.decodeIfPresent(String.self, forKey: .variantGroup)
        self.period = try container.decode(String.self, forKey: .period)
        self.lines = try container.decode([InscriptionLineInfo].self, forKey: .lines)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(label, forKey: .label)
        try container.encodeIfPresent(variantGroup, forKey: .variantGroup)
        try container.encode(period, forKey: .period)
        try container.encode(lines, forKey: .lines)
    }
}

public enum TextOccurrenceFit: Codable, Sendable, Equatable, Hashable {
    case exact
    case severalCells
    case severalWords
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .exact: return "exact"
        case .severalCells: return "several_cells"
        case .severalWords: return "several_words"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "exact": self = .exact
        case "several_cells": self = .severalCells
        case "several_words": self = .severalWords
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct TextOccurrence: Codable, Sendable, Equatable {
    public let text: String
    public let verses: [String]
    public let places: Int
    public let fit: TextOccurrenceFit

    public init(
        text: String,
        verses: [String],
        places: Int,
        fit: TextOccurrenceFit
    ) {
        self.text = text
        self.verses = verses
        self.places = places
        self.fit = fit
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case verses
        case places
        case fit
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.verses = try container.decode([String].self, forKey: .verses)
        self.places = try container.decode(Int.self, forKey: .places)
        self.fit = try container.decode(TextOccurrenceFit.self, forKey: .fit)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(verses, forKey: .verses)
        try container.encode(places, forKey: .places)
        try container.encode(fit, forKey: .fit)
    }
}

public struct TextSource: Codable, Sendable, Equatable {
    public let name: String
    public let edition: String
    public let url: String

    public init(
        name: String,
        edition: String,
        url: String
    ) {
        self.name = name
        self.edition = edition
        self.url = url
    }

    public enum CodingKeys: String, CodingKey {
        case name
        case edition
        case url
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.edition = try container.decode(String.self, forKey: .edition)
        self.url = try container.decode(String.self, forKey: .url)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(edition, forKey: .edition)
        try container.encode(url, forKey: .url)
    }
}

public struct ScriptLetterName: Codable, Sendable, Equatable {
    public let name: String
    public let language: String
    public let source: String
    public let uncertain: Bool?
    public let description: Bool?

    public init(
        name: String,
        language: String,
        source: String,
        uncertain: Bool? = nil,
        description: Bool? = nil
    ) {
        self.name = name
        self.language = language
        self.source = source
        self.uncertain = uncertain
        self.description = description
    }

    public enum CodingKeys: String, CodingKey {
        case name
        case language
        case source
        case uncertain
        case description
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.language = try container.decode(String.self, forKey: .language)
        self.source = try container.decode(String.self, forKey: .source)
        self.uncertain = try container.decodeIfPresent(Bool.self, forKey: .uncertain)
        self.description = try container.decodeIfPresent(Bool.self, forKey: .description)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(language, forKey: .language)
        try container.encode(source, forKey: .source)
        try container.encodeIfPresent(uncertain, forKey: .uncertain)
        try container.encodeIfPresent(description, forKey: .description)
    }
}

public struct RuneLoreMeta: Codable, Sendable, Equatable {
    public let dataVersion: String
    public let licence: String
    public let attribution: String
    public let poems: Int
    public let kennings: Int
    public let meanings: Int
    public let works: Int

    public init(
        dataVersion: String,
        licence: String,
        attribution: String,
        poems: Int,
        kennings: Int,
        meanings: Int,
        works: Int
    ) {
        self.dataVersion = dataVersion
        self.licence = licence
        self.attribution = attribution
        self.poems = poems
        self.kennings = kennings
        self.meanings = meanings
        self.works = works
    }

    public enum CodingKeys: String, CodingKey {
        case dataVersion = "data_version"
        case licence
        case attribution
        case poems
        case kennings
        case meanings
        case works
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.dataVersion = try container.decode(String.self, forKey: .dataVersion)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.attribution = try container.decode(String.self, forKey: .attribution)
        self.poems = try container.decode(Int.self, forKey: .poems)
        self.kennings = try container.decode(Int.self, forKey: .kennings)
        self.meanings = try container.decode(Int.self, forKey: .meanings)
        self.works = try container.decode(Int.self, forKey: .works)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(dataVersion, forKey: .dataVersion)
        try container.encode(licence, forKey: .licence)
        try container.encode(attribution, forKey: .attribution)
        try container.encode(poems, forKey: .poems)
        try container.encode(kennings, forKey: .kennings)
        try container.encode(meanings, forKey: .meanings)
        try container.encode(works, forKey: .works)
    }
}

public struct LoreWork: Codable, Sendable, Equatable {
    public let id: String
    public let title: String
    public let author: String
    public let year: String
    public let publication: String
    public let url: String?
    public let licence: String
    public let opened: Bool
    public let notes: String?

    public init(
        id: String,
        title: String,
        author: String,
        year: String,
        publication: String,
        url: String?,
        licence: String,
        opened: Bool,
        notes: String?
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.year = year
        self.publication = publication
        self.url = url
        self.licence = licence
        self.opened = opened
        self.notes = notes
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case title
        case author
        case year
        case publication
        case url
        case licence
        case opened
        case notes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.author = try container.decode(String.self, forKey: .author)
        self.year = try container.decode(String.self, forKey: .year)
        self.publication = try container.decode(String.self, forKey: .publication)
        self.url = try container.decodeIfPresent(String.self, forKey: .url)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.opened = try container.decode(Bool.self, forKey: .opened)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(author, forKey: .author)
        try container.encode(year, forKey: .year)
        try container.encode(publication, forKey: .publication)
        try container.encode(url, forKey: .url)
        try container.encode(licence, forKey: .licence)
        try container.encode(opened, forKey: .opened)
        try container.encode(notes, forKey: .notes)
    }
}

public struct LoreSourceRef: Codable, Sendable, Equatable {
    public let workId: String
    public let locator: String?
    public let citedVia: String?
    public let note: String?

    public init(
        workId: String,
        locator: String?,
        citedVia: String?,
        note: String?
    ) {
        self.workId = workId
        self.locator = locator
        self.citedVia = citedVia
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case workId = "work_id"
        case locator
        case citedVia = "cited_via"
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.workId = try container.decode(String.self, forKey: .workId)
        self.locator = try container.decodeIfPresent(String.self, forKey: .locator)
        self.citedVia = try container.decodeIfPresent(String.self, forKey: .citedVia)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(workId, forKey: .workId)
        try container.encode(locator, forKey: .locator)
        try container.encode(citedVia, forKey: .citedVia)
        try container.encode(note, forKey: .note)
    }
}

public struct LoreManuscript: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let date: String?
    public let repository: String?
    public let url: String?
    public let status: String
    public let notes: String?

    public init(
        id: String,
        name: String,
        date: String?,
        repository: String?,
        url: String?,
        status: String,
        notes: String?
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.repository = repository
        self.url = url
        self.status = status
        self.notes = notes
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case date
        case repository
        case url
        case status
        case notes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.date = try container.decodeIfPresent(String.self, forKey: .date)
        self.repository = try container.decodeIfPresent(String.self, forKey: .repository)
        self.url = try container.decodeIfPresent(String.self, forKey: .url)
        self.status = try container.decode(String.self, forKey: .status)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(date, forKey: .date)
        try container.encode(repository, forKey: .repository)
        try container.encode(url, forKey: .url)
        try container.encode(status, forKey: .status)
        try container.encode(notes, forKey: .notes)
    }
}

public struct LoreEdition: Codable, Sendable, Equatable {
    public let workId: String
    public let locator: String
    public let url: String?
    public let licence: String
    public let notes: String?

    public init(
        workId: String,
        locator: String,
        url: String?,
        licence: String,
        notes: String?
    ) {
        self.workId = workId
        self.locator = locator
        self.url = url
        self.licence = licence
        self.notes = notes
    }

    public enum CodingKeys: String, CodingKey {
        case workId = "work_id"
        case locator
        case url
        case licence
        case notes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.workId = try container.decode(String.self, forKey: .workId)
        self.locator = try container.decode(String.self, forKey: .locator)
        self.url = try container.decodeIfPresent(String.self, forKey: .url)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(workId, forKey: .workId)
        try container.encode(locator, forKey: .locator)
        try container.encode(url, forKey: .url)
        try container.encode(licence, forKey: .licence)
        try container.encode(notes, forKey: .notes)
    }
}

public struct LoreTranslation: Codable, Sendable, Equatable {
    public let text: String?
    public let noteTranslation: String?
    public let status: String
    public let uncertain: Bool
    public let credit: String?
    public let rights: String?
    public let sourceUrl: String?
    public let archiveUrl: String?
    public let openLicence: Bool?
    public let reviewedBy: String?
    public let reviewedDate: String?
    public let note: String?
    public let wurdaNotes: String?

    public init(
        text: String?,
        noteTranslation: String?,
        status: String,
        uncertain: Bool,
        credit: String?,
        rights: String?,
        sourceUrl: String?,
        archiveUrl: String?,
        openLicence: Bool?,
        reviewedBy: String?,
        reviewedDate: String?,
        note: String?,
        wurdaNotes: String?
    ) {
        self.text = text
        self.noteTranslation = noteTranslation
        self.status = status
        self.uncertain = uncertain
        self.credit = credit
        self.rights = rights
        self.sourceUrl = sourceUrl
        self.archiveUrl = archiveUrl
        self.openLicence = openLicence
        self.reviewedBy = reviewedBy
        self.reviewedDate = reviewedDate
        self.note = note
        self.wurdaNotes = wurdaNotes
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case noteTranslation = "note_translation"
        case status
        case uncertain
        case credit
        case rights
        case sourceUrl = "source_url"
        case archiveUrl = "archive_url"
        case openLicence = "open_licence"
        case reviewedBy = "reviewed_by"
        case reviewedDate = "reviewed_date"
        case note
        case wurdaNotes = "wurda_notes"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decodeIfPresent(String.self, forKey: .text)
        self.noteTranslation = try container.decodeIfPresent(String.self, forKey: .noteTranslation)
        self.status = try container.decode(String.self, forKey: .status)
        self.uncertain = try container.decode(Bool.self, forKey: .uncertain)
        self.credit = try container.decodeIfPresent(String.self, forKey: .credit)
        self.rights = try container.decodeIfPresent(String.self, forKey: .rights)
        self.sourceUrl = try container.decodeIfPresent(String.self, forKey: .sourceUrl)
        self.archiveUrl = try container.decodeIfPresent(String.self, forKey: .archiveUrl)
        self.openLicence = try container.decodeIfPresent(Bool.self, forKey: .openLicence)
        self.reviewedBy = try container.decodeIfPresent(String.self, forKey: .reviewedBy)
        self.reviewedDate = try container.decodeIfPresent(String.self, forKey: .reviewedDate)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
        self.wurdaNotes = try container.decodeIfPresent(String.self, forKey: .wurdaNotes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encode(noteTranslation, forKey: .noteTranslation)
        try container.encode(status, forKey: .status)
        try container.encode(uncertain, forKey: .uncertain)
        try container.encode(credit, forKey: .credit)
        try container.encode(rights, forKey: .rights)
        try container.encode(sourceUrl, forKey: .sourceUrl)
        try container.encode(archiveUrl, forKey: .archiveUrl)
        try container.encode(openLicence, forKey: .openLicence)
        try container.encode(reviewedBy, forKey: .reviewedBy)
        try container.encode(reviewedDate, forKey: .reviewedDate)
        try container.encode(note, forKey: .note)
        try container.encode(wurdaNotes, forKey: .wurdaNotes)
    }
}

public struct LoreStanzaRune: Codable, Sendable, Equatable {
    public let letterId: String?
    public let runeInSource: String?
    public let runeNameInSource: String?
    public let unmappedReason: String?
    public let note: String?

    public init(
        letterId: String?,
        runeInSource: String?,
        runeNameInSource: String?,
        unmappedReason: String?,
        note: String?
    ) {
        self.letterId = letterId
        self.runeInSource = runeInSource
        self.runeNameInSource = runeNameInSource
        self.unmappedReason = unmappedReason
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case letterId = "letter_id"
        case runeInSource = "rune_in_source"
        case runeNameInSource = "rune_name_in_source"
        case unmappedReason = "unmapped_reason"
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.letterId = try container.decodeIfPresent(String.self, forKey: .letterId)
        self.runeInSource = try container.decodeIfPresent(String.self, forKey: .runeInSource)
        self.runeNameInSource = try container.decodeIfPresent(String.self, forKey: .runeNameInSource)
        self.unmappedReason = try container.decodeIfPresent(String.self, forKey: .unmappedReason)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(letterId, forKey: .letterId)
        try container.encode(runeInSource, forKey: .runeInSource)
        try container.encode(runeNameInSource, forKey: .runeNameInSource)
        try container.encode(unmappedReason, forKey: .unmappedReason)
        try container.encode(note, forKey: .note)
    }
}

public struct LoreStanzaNote: Codable, Sendable, Equatable {
    public let kind: String
    public let text: String
    public let normalised: String?
    public let manuscript: String?
    public let translations: [String: LoreTranslation]
    public let note: String?
    public let sources: [LoreSourceRef]

    public init(
        kind: String,
        text: String,
        normalised: String?,
        manuscript: String?,
        translations: [String: LoreTranslation],
        note: String?,
        sources: [LoreSourceRef]
    ) {
        self.kind = kind
        self.text = text
        self.normalised = normalised
        self.manuscript = manuscript
        self.translations = translations
        self.note = note
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case kind
        case text
        case normalised
        case manuscript
        case translations
        case note
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.text = try container.decode(String.self, forKey: .text)
        self.normalised = try container.decodeIfPresent(String.self, forKey: .normalised)
        self.manuscript = try container.decodeIfPresent(String.self, forKey: .manuscript)
        self.translations = try container.decode([String: LoreTranslation].self, forKey: .translations)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(text, forKey: .text)
        try container.encode(normalised, forKey: .normalised)
        try container.encode(manuscript, forKey: .manuscript)
        try container.encode(translations, forKey: .translations)
        try container.encode(note, forKey: .note)
        try container.encode(sources, forKey: .sources)
    }
}

public struct LoreVariant: Codable, Sendable, Equatable {
    public let reading: String
    public let manuscript: String?
    public let changesMeaning: Bool
    public let note: String?
    public let sources: [LoreSourceRef]

    public init(
        reading: String,
        manuscript: String?,
        changesMeaning: Bool,
        note: String?,
        sources: [LoreSourceRef]
    ) {
        self.reading = reading
        self.manuscript = manuscript
        self.changesMeaning = changesMeaning
        self.note = note
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case reading
        case manuscript
        case changesMeaning = "changes_meaning"
        case note
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.reading = try container.decode(String.self, forKey: .reading)
        self.manuscript = try container.decodeIfPresent(String.self, forKey: .manuscript)
        self.changesMeaning = try container.decode(Bool.self, forKey: .changesMeaning)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(reading, forKey: .reading)
        try container.encode(manuscript, forKey: .manuscript)
        try container.encode(changesMeaning, forKey: .changesMeaning)
        try container.encode(note, forKey: .note)
        try container.encode(sources, forKey: .sources)
    }
}

public struct LoreStanza: Codable, Sendable, Equatable {
    public let id: String
    public let order: Int
    public let runes: [LoreStanzaRune]
    public let editionText: String
    public let editionLabel: String
    public let editionVerbatimPunctuation: Bool
    public let normalisedText: String?
    public let normalisedBasis: String?
    public let translations: [String: LoreTranslation]
    public let uncertain: Bool
    public let notes: String?
    public let manuscriptBasis: String?
    public let stanzaNotes: [LoreStanzaNote]
    public let variants: [LoreVariant]
    public let sources: [LoreSourceRef]

    public init(
        id: String,
        order: Int,
        runes: [LoreStanzaRune],
        editionText: String,
        editionLabel: String,
        editionVerbatimPunctuation: Bool,
        normalisedText: String?,
        normalisedBasis: String?,
        translations: [String: LoreTranslation],
        uncertain: Bool,
        notes: String?,
        manuscriptBasis: String?,
        stanzaNotes: [LoreStanzaNote],
        variants: [LoreVariant],
        sources: [LoreSourceRef]
    ) {
        self.id = id
        self.order = order
        self.runes = runes
        self.editionText = editionText
        self.editionLabel = editionLabel
        self.editionVerbatimPunctuation = editionVerbatimPunctuation
        self.normalisedText = normalisedText
        self.normalisedBasis = normalisedBasis
        self.translations = translations
        self.uncertain = uncertain
        self.notes = notes
        self.manuscriptBasis = manuscriptBasis
        self.stanzaNotes = stanzaNotes
        self.variants = variants
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case order
        case runes
        case editionText = "edition_text"
        case editionLabel = "edition_label"
        case editionVerbatimPunctuation = "edition_verbatim_punctuation"
        case normalisedText = "normalised_text"
        case normalisedBasis = "normalised_basis"
        case translations
        case uncertain
        case notes
        case manuscriptBasis = "manuscript_basis"
        case stanzaNotes = "stanza_notes"
        case variants
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.order = try container.decode(Int.self, forKey: .order)
        self.runes = try container.decode([LoreStanzaRune].self, forKey: .runes)
        self.editionText = try container.decode(String.self, forKey: .editionText)
        self.editionLabel = try container.decode(String.self, forKey: .editionLabel)
        self.editionVerbatimPunctuation = try container.decode(Bool.self, forKey: .editionVerbatimPunctuation)
        self.normalisedText = try container.decodeIfPresent(String.self, forKey: .normalisedText)
        self.normalisedBasis = try container.decodeIfPresent(String.self, forKey: .normalisedBasis)
        self.translations = try container.decode([String: LoreTranslation].self, forKey: .translations)
        self.uncertain = try container.decode(Bool.self, forKey: .uncertain)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
        self.manuscriptBasis = try container.decodeIfPresent(String.self, forKey: .manuscriptBasis)
        self.stanzaNotes = try container.decode([LoreStanzaNote].self, forKey: .stanzaNotes)
        self.variants = try container.decode([LoreVariant].self, forKey: .variants)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(order, forKey: .order)
        try container.encode(runes, forKey: .runes)
        try container.encode(editionText, forKey: .editionText)
        try container.encode(editionLabel, forKey: .editionLabel)
        try container.encode(editionVerbatimPunctuation, forKey: .editionVerbatimPunctuation)
        try container.encode(normalisedText, forKey: .normalisedText)
        try container.encode(normalisedBasis, forKey: .normalisedBasis)
        try container.encode(translations, forKey: .translations)
        try container.encode(uncertain, forKey: .uncertain)
        try container.encode(notes, forKey: .notes)
        try container.encode(manuscriptBasis, forKey: .manuscriptBasis)
        try container.encode(stanzaNotes, forKey: .stanzaNotes)
        try container.encode(variants, forKey: .variants)
        try container.encode(sources, forKey: .sources)
    }
}

public struct LorePoemSummary: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let nativeName: String?
    public let language: String
    public let date: String
    public let scriptId: String
    public let stanzaCount: Int

    public init(
        id: String,
        name: String,
        nativeName: String?,
        language: String,
        date: String,
        scriptId: String,
        stanzaCount: Int
    ) {
        self.id = id
        self.name = name
        self.nativeName = nativeName
        self.language = language
        self.date = date
        self.scriptId = scriptId
        self.stanzaCount = stanzaCount
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case nativeName = "native_name"
        case language
        case date
        case scriptId = "script_id"
        case stanzaCount = "stanza_count"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.nativeName = try container.decodeIfPresent(String.self, forKey: .nativeName)
        self.language = try container.decode(String.self, forKey: .language)
        self.date = try container.decode(String.self, forKey: .date)
        self.scriptId = try container.decode(String.self, forKey: .scriptId)
        self.stanzaCount = try container.decode(Int.self, forKey: .stanzaCount)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(nativeName, forKey: .nativeName)
        try container.encode(language, forKey: .language)
        try container.encode(date, forKey: .date)
        try container.encode(scriptId, forKey: .scriptId)
        try container.encode(stanzaCount, forKey: .stanzaCount)
    }
}

public struct LorePoem: Codable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let nativeName: String?
    public let language: String
    public let languageCode: String?
    public let date: String
    public let place: String
    public let scriptId: String
    public let scriptChoiceNote: String?
    public let manuscripts: [LoreManuscript]
    public let edition: LoreEdition
    public let sources: [LoreSourceRef]
    public let notes: String?
    public let stanzas: [LoreStanza]

    public init(
        id: String,
        name: String,
        nativeName: String?,
        language: String,
        languageCode: String?,
        date: String,
        place: String,
        scriptId: String,
        scriptChoiceNote: String?,
        manuscripts: [LoreManuscript],
        edition: LoreEdition,
        sources: [LoreSourceRef],
        notes: String?,
        stanzas: [LoreStanza]
    ) {
        self.id = id
        self.name = name
        self.nativeName = nativeName
        self.language = language
        self.languageCode = languageCode
        self.date = date
        self.place = place
        self.scriptId = scriptId
        self.scriptChoiceNote = scriptChoiceNote
        self.manuscripts = manuscripts
        self.edition = edition
        self.sources = sources
        self.notes = notes
        self.stanzas = stanzas
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case nativeName = "native_name"
        case language
        case languageCode = "language_code"
        case date
        case place
        case scriptId = "script_id"
        case scriptChoiceNote = "script_choice_note"
        case manuscripts
        case edition
        case sources
        case notes
        case stanzas
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.nativeName = try container.decodeIfPresent(String.self, forKey: .nativeName)
        self.language = try container.decode(String.self, forKey: .language)
        self.languageCode = try container.decodeIfPresent(String.self, forKey: .languageCode)
        self.date = try container.decode(String.self, forKey: .date)
        self.place = try container.decode(String.self, forKey: .place)
        self.scriptId = try container.decode(String.self, forKey: .scriptId)
        self.scriptChoiceNote = try container.decodeIfPresent(String.self, forKey: .scriptChoiceNote)
        self.manuscripts = try container.decode([LoreManuscript].self, forKey: .manuscripts)
        self.edition = try container.decode(LoreEdition.self, forKey: .edition)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
        self.stanzas = try container.decode([LoreStanza].self, forKey: .stanzas)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(nativeName, forKey: .nativeName)
        try container.encode(language, forKey: .language)
        try container.encode(languageCode, forKey: .languageCode)
        try container.encode(date, forKey: .date)
        try container.encode(place, forKey: .place)
        try container.encode(scriptId, forKey: .scriptId)
        try container.encode(scriptChoiceNote, forKey: .scriptChoiceNote)
        try container.encode(manuscripts, forKey: .manuscripts)
        try container.encode(edition, forKey: .edition)
        try container.encode(sources, forKey: .sources)
        try container.encode(notes, forKey: .notes)
        try container.encode(stanzas, forKey: .stanzas)
    }
}

public struct LoreStanzaMatch: Codable, Sendable, Equatable {
    public let poemId: String
    public let poemName: String
    public let scriptId: String
    public let stanza: LoreStanza

    public init(
        poemId: String,
        poemName: String,
        scriptId: String,
        stanza: LoreStanza
    ) {
        self.poemId = poemId
        self.poemName = poemName
        self.scriptId = scriptId
        self.stanza = stanza
    }

    public enum CodingKeys: String, CodingKey {
        case poemId = "poem_id"
        case poemName = "poem_name"
        case scriptId = "script_id"
        case stanza
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.poemId = try container.decode(String.self, forKey: .poemId)
        self.poemName = try container.decode(String.self, forKey: .poemName)
        self.scriptId = try container.decode(String.self, forKey: .scriptId)
        self.stanza = try container.decode(LoreStanza.self, forKey: .stanza)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(poemId, forKey: .poemId)
        try container.encode(poemName, forKey: .poemName)
        try container.encode(scriptId, forKey: .scriptId)
        try container.encode(stanza, forKey: .stanza)
    }
}

public struct LoreGloss: Codable, Sendable, Equatable {
    public let gloss: String?
    public let note: String?

    public init(gloss: String?, note: String?) {
        self.gloss = gloss
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case gloss
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.gloss = try container.decodeIfPresent(String.self, forKey: .gloss)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(gloss, forKey: .gloss)
        try container.encode(note, forKey: .note)
    }
}

public struct LoreLexiconRef: Codable, Sendable, Equatable {
    public let sourceId: String
    public let ref: String
    public let glossExcerpt: String?

    public init(
        sourceId: String,
        ref: String,
        glossExcerpt: String?
    ) {
        self.sourceId = sourceId
        self.ref = ref
        self.glossExcerpt = glossExcerpt
    }

    public enum CodingKeys: String, CodingKey {
        case sourceId = "source_id"
        case ref
        case glossExcerpt = "gloss_excerpt"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.sourceId = try container.decode(String.self, forKey: .sourceId)
        self.ref = try container.decode(String.self, forKey: .ref)
        self.glossExcerpt = try container.decodeIfPresent(String.self, forKey: .glossExcerpt)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sourceId, forKey: .sourceId)
        try container.encode(ref, forKey: .ref)
        try container.encode(glossExcerpt, forKey: .glossExcerpt)
    }
}

public struct LoreExplanation: Codable, Sendable, Equatable {
    public let proposal: String
    public let proposedBy: String
    public let note: String?
    public let sources: [LoreSourceRef]

    public init(
        proposal: String,
        proposedBy: String,
        note: String?,
        sources: [LoreSourceRef]
    ) {
        self.proposal = proposal
        self.proposedBy = proposedBy
        self.note = note
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case proposal
        case proposedBy = "proposed_by"
        case note
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.proposal = try container.decode(String.self, forKey: .proposal)
        self.proposedBy = try container.decode(String.self, forKey: .proposedBy)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(proposal, forKey: .proposal)
        try container.encode(proposedBy, forKey: .proposedBy)
        try container.encode(note, forKey: .note)
        try container.encode(sources, forKey: .sources)
    }
}

public struct LoreMeaning: Codable, Sendable, Equatable {
    public let letterId: String
    public let scriptId: String
    public let status: String
    public let meanings: [String: LoreGloss]
    public let lexiconRefs: [LoreLexiconRef]
    public let poemRefs: [String]
    public let competingExplanations: [LoreExplanation]
    public let unknownReason: String?
    public let sources: [LoreSourceRef]

    public init(
        letterId: String,
        scriptId: String,
        status: String,
        meanings: [String: LoreGloss],
        lexiconRefs: [LoreLexiconRef],
        poemRefs: [String],
        competingExplanations: [LoreExplanation],
        unknownReason: String?,
        sources: [LoreSourceRef]
    ) {
        self.letterId = letterId
        self.scriptId = scriptId
        self.status = status
        self.meanings = meanings
        self.lexiconRefs = lexiconRefs
        self.poemRefs = poemRefs
        self.competingExplanations = competingExplanations
        self.unknownReason = unknownReason
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case letterId = "letter_id"
        case scriptId = "script_id"
        case status
        case meanings
        case lexiconRefs = "lexicon_refs"
        case poemRefs = "poem_refs"
        case competingExplanations = "competing_explanations"
        case unknownReason = "unknown_reason"
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.letterId = try container.decode(String.self, forKey: .letterId)
        self.scriptId = try container.decode(String.self, forKey: .scriptId)
        self.status = try container.decode(String.self, forKey: .status)
        self.meanings = try container.decode([String: LoreGloss].self, forKey: .meanings)
        self.lexiconRefs = try container.decode([LoreLexiconRef].self, forKey: .lexiconRefs)
        self.poemRefs = try container.decode([String].self, forKey: .poemRefs)
        self.competingExplanations = try container.decode([LoreExplanation].self, forKey: .competingExplanations)
        self.unknownReason = try container.decodeIfPresent(String.self, forKey: .unknownReason)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(letterId, forKey: .letterId)
        try container.encode(scriptId, forKey: .scriptId)
        try container.encode(status, forKey: .status)
        try container.encode(meanings, forKey: .meanings)
        try container.encode(lexiconRefs, forKey: .lexiconRefs)
        try container.encode(poemRefs, forKey: .poemRefs)
        try container.encode(competingExplanations, forKey: .competingExplanations)
        try container.encode(unknownReason, forKey: .unknownReason)
        try container.encode(sources, forKey: .sources)
    }
}

public struct LoreKenningTranslation: Codable, Sendable, Equatable {
    public let literal: String
    public let status: String
    public let reviewedBy: String?
    public let reviewedDate: String?
    public let note: String?

    public init(
        literal: String,
        status: String,
        reviewedBy: String?,
        reviewedDate: String?,
        note: String?
    ) {
        self.literal = literal
        self.status = status
        self.reviewedBy = reviewedBy
        self.reviewedDate = reviewedDate
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case literal
        case status
        case reviewedBy = "reviewed_by"
        case reviewedDate = "reviewed_date"
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.literal = try container.decode(String.self, forKey: .literal)
        self.status = try container.decode(String.self, forKey: .status)
        self.reviewedBy = try container.decodeIfPresent(String.self, forKey: .reviewedBy)
        self.reviewedDate = try container.decodeIfPresent(String.self, forKey: .reviewedDate)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(literal, forKey: .literal)
        try container.encode(status, forKey: .status)
        try container.encode(reviewedBy, forKey: .reviewedBy)
        try container.encode(reviewedDate, forKey: .reviewedDate)
        try container.encode(note, forKey: .note)
    }
}

public struct LoreKenningWord: Codable, Sendable, Equatable {
    public let surface: String
    public let role: String?
    public let acceptedEntryIds: [String]
    public let note: String?

    public init(
        surface: String,
        role: String?,
        acceptedEntryIds: [String],
        note: String?
    ) {
        self.surface = surface
        self.role = role
        self.acceptedEntryIds = acceptedEntryIds
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case surface
        case role
        case acceptedEntryIds = "accepted_entry_ids"
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.surface = try container.decode(String.self, forKey: .surface)
        self.role = try container.decodeIfPresent(String.self, forKey: .role)
        self.acceptedEntryIds = try container.decode([String].self, forKey: .acceptedEntryIds)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(surface, forKey: .surface)
        try container.encode(role, forKey: .role)
        try container.encode(acceptedEntryIds, forKey: .acceptedEntryIds)
        try container.encode(note, forKey: .note)
    }
}

public struct LoreKenning: Codable, Sendable, Equatable {
    public let id: String
    public let sourceKind: String
    public let stanzaId: String?
    public let inscriptionId: String?
    public let inscriptionSignum: String?
    public let letterId: String?
    public let unmappedReason: String?
    public let runeValueNote: String?
    public let edition: String?
    public let normalised: String
    public let manuscript: String?
    public let kind: String
    public let kindDoubtful: Bool
    public let kindNote: String?
    public let readingUncertain: Bool
    public let uncertaintyNote: String?
    public let translations: [String: LoreKenningTranslation]
    public let words: [LoreKenningWord]
    public let sources: [LoreSourceRef]

    public init(
        id: String,
        sourceKind: String,
        stanzaId: String?,
        inscriptionId: String?,
        inscriptionSignum: String?,
        letterId: String?,
        unmappedReason: String?,
        runeValueNote: String?,
        edition: String?,
        normalised: String,
        manuscript: String?,
        kind: String,
        kindDoubtful: Bool,
        kindNote: String?,
        readingUncertain: Bool,
        uncertaintyNote: String?,
        translations: [String: LoreKenningTranslation],
        words: [LoreKenningWord],
        sources: [LoreSourceRef]
    ) {
        self.id = id
        self.sourceKind = sourceKind
        self.stanzaId = stanzaId
        self.inscriptionId = inscriptionId
        self.inscriptionSignum = inscriptionSignum
        self.letterId = letterId
        self.unmappedReason = unmappedReason
        self.runeValueNote = runeValueNote
        self.edition = edition
        self.normalised = normalised
        self.manuscript = manuscript
        self.kind = kind
        self.kindDoubtful = kindDoubtful
        self.kindNote = kindNote
        self.readingUncertain = readingUncertain
        self.uncertaintyNote = uncertaintyNote
        self.translations = translations
        self.words = words
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case sourceKind = "source_kind"
        case stanzaId = "stanza_id"
        case inscriptionId = "inscription_id"
        case inscriptionSignum = "inscription_signum"
        case letterId = "letter_id"
        case unmappedReason = "unmapped_reason"
        case runeValueNote = "rune_value_note"
        case edition
        case normalised
        case manuscript
        case kind
        case kindDoubtful = "kind_doubtful"
        case kindNote = "kind_note"
        case readingUncertain = "reading_uncertain"
        case uncertaintyNote = "uncertainty_note"
        case translations
        case words
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.sourceKind = try container.decode(String.self, forKey: .sourceKind)
        self.stanzaId = try container.decodeIfPresent(String.self, forKey: .stanzaId)
        self.inscriptionId = try container.decodeIfPresent(String.self, forKey: .inscriptionId)
        self.inscriptionSignum = try container.decodeIfPresent(String.self, forKey: .inscriptionSignum)
        self.letterId = try container.decodeIfPresent(String.self, forKey: .letterId)
        self.unmappedReason = try container.decodeIfPresent(String.self, forKey: .unmappedReason)
        self.runeValueNote = try container.decodeIfPresent(String.self, forKey: .runeValueNote)
        self.edition = try container.decodeIfPresent(String.self, forKey: .edition)
        self.normalised = try container.decode(String.self, forKey: .normalised)
        self.manuscript = try container.decodeIfPresent(String.self, forKey: .manuscript)
        self.kind = try container.decode(String.self, forKey: .kind)
        self.kindDoubtful = try container.decode(Bool.self, forKey: .kindDoubtful)
        self.kindNote = try container.decodeIfPresent(String.self, forKey: .kindNote)
        self.readingUncertain = try container.decode(Bool.self, forKey: .readingUncertain)
        self.uncertaintyNote = try container.decodeIfPresent(String.self, forKey: .uncertaintyNote)
        self.translations = try container.decode([String: LoreKenningTranslation].self, forKey: .translations)
        self.words = try container.decode([LoreKenningWord].self, forKey: .words)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(sourceKind, forKey: .sourceKind)
        try container.encode(stanzaId, forKey: .stanzaId)
        try container.encode(inscriptionId, forKey: .inscriptionId)
        try container.encode(inscriptionSignum, forKey: .inscriptionSignum)
        try container.encode(letterId, forKey: .letterId)
        try container.encode(unmappedReason, forKey: .unmappedReason)
        try container.encode(runeValueNote, forKey: .runeValueNote)
        try container.encode(edition, forKey: .edition)
        try container.encode(normalised, forKey: .normalised)
        try container.encode(manuscript, forKey: .manuscript)
        try container.encode(kind, forKey: .kind)
        try container.encode(kindDoubtful, forKey: .kindDoubtful)
        try container.encode(kindNote, forKey: .kindNote)
        try container.encode(readingUncertain, forKey: .readingUncertain)
        try container.encode(uncertaintyNote, forKey: .uncertaintyNote)
        try container.encode(translations, forKey: .translations)
        try container.encode(words, forKey: .words)
        try container.encode(sources, forKey: .sources)
    }
}

public struct RuneInscriptionRef: Codable, Sendable, Equatable {
    public let inscriptionId: String
    public let inscriptionSignum: String?
    public let kenningId: String
    public let expression: String
    public let runeValueNote: String?
    public let sources: [LoreSourceRef]

    public init(
        inscriptionId: String,
        inscriptionSignum: String?,
        kenningId: String,
        expression: String,
        runeValueNote: String?,
        sources: [LoreSourceRef]
    ) {
        self.inscriptionId = inscriptionId
        self.inscriptionSignum = inscriptionSignum
        self.kenningId = kenningId
        self.expression = expression
        self.runeValueNote = runeValueNote
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case inscriptionId = "inscription_id"
        case inscriptionSignum = "inscription_signum"
        case kenningId = "kenning_id"
        case expression
        case runeValueNote = "rune_value_note"
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.inscriptionId = try container.decode(String.self, forKey: .inscriptionId)
        self.inscriptionSignum = try container.decodeIfPresent(String.self, forKey: .inscriptionSignum)
        self.kenningId = try container.decode(String.self, forKey: .kenningId)
        self.expression = try container.decode(String.self, forKey: .expression)
        self.runeValueNote = try container.decodeIfPresent(String.self, forKey: .runeValueNote)
        self.sources = try container.decode([LoreSourceRef].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(inscriptionId, forKey: .inscriptionId)
        try container.encode(inscriptionSignum, forKey: .inscriptionSignum)
        try container.encode(kenningId, forKey: .kenningId)
        try container.encode(expression, forKey: .expression)
        try container.encode(runeValueNote, forKey: .runeValueNote)
        try container.encode(sources, forKey: .sources)
    }
}

public struct RuneFormSummary: Codable, Sendable, Equatable {
    public let id: String
    public let char: String?
    public let description: String?
    public let region: String?
    public let period: String?
    public let source: String

    public init(
        id: String,
        char: String?,
        description: String?,
        region: String?,
        period: String?,
        source: String
    ) {
        self.id = id
        self.char = char
        self.description = description
        self.region = region
        self.period = period
        self.source = source
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case char
        case description
        case region
        case period
        case source
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.char = try container.decodeIfPresent(String.self, forKey: .char)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.region = try container.decodeIfPresent(String.self, forKey: .region)
        self.period = try container.decodeIfPresent(String.self, forKey: .period)
        self.source = try container.decode(String.self, forKey: .source)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(char, forKey: .char)
        try container.encode(description, forKey: .description)
        try container.encode(region, forKey: .region)
        try container.encode(period, forKey: .period)
        try container.encode(source, forKey: .source)
    }
}

public enum RuneLinkSummaryKind: Codable, Sendable, Equatable, Hashable {
    case same
    case name
    case sign
    case derived
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .same: return "same"
        case .name: return "name"
        case .sign: return "sign"
        case .derived: return "derived"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "same": self = .same
        case "name": self = .name
        case "sign": self = .sign
        case "derived": self = .derived
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum RuneLinkSummaryDirection: Codable, Sendable, Equatable, Hashable {
    case outgoing
    case incoming
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .outgoing: return "outgoing"
        case .incoming: return "incoming"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "outgoing": self = .outgoing
        case "incoming": self = .incoming
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct RuneLinkSummary: Codable, Sendable, Equatable {
    public let letterId: String
    public let scriptId: String
    public let char: String?
    public let name: String?
    public let kind: RuneLinkSummaryKind
    public let direction: RuneLinkSummaryDirection
    public let sources: [String]
    public let note: String?

    public init(
        letterId: String,
        scriptId: String,
        char: String?,
        name: String?,
        kind: RuneLinkSummaryKind,
        direction: RuneLinkSummaryDirection,
        sources: [String],
        note: String?
    ) {
        self.letterId = letterId
        self.scriptId = scriptId
        self.char = char
        self.name = name
        self.kind = kind
        self.direction = direction
        self.sources = sources
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case letterId = "letter_id"
        case scriptId = "script_id"
        case char
        case name
        case kind
        case direction
        case sources
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.letterId = try container.decode(String.self, forKey: .letterId)
        self.scriptId = try container.decode(String.self, forKey: .scriptId)
        self.char = try container.decodeIfPresent(String.self, forKey: .char)
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.kind = try container.decode(RuneLinkSummaryKind.self, forKey: .kind)
        self.direction = try container.decode(RuneLinkSummaryDirection.self, forKey: .direction)
        self.sources = try container.decode([String].self, forKey: .sources)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(letterId, forKey: .letterId)
        try container.encode(scriptId, forKey: .scriptId)
        try container.encode(char, forKey: .char)
        try container.encode(name, forKey: .name)
        try container.encode(kind, forKey: .kind)
        try container.encode(direction, forKey: .direction)
        try container.encode(sources, forKey: .sources)
        try container.encode(note, forKey: .note)
    }
}

public struct RuneBlock: Codable, Sendable, Equatable {
    public let scriptId: String
    public let scriptName: String
    public let letterId: String
    public let char: String?
    public let forms: [RuneFormSummary]
    public let translit: String
    public let sounds: [String]
    public let names: [ScriptLetterName]
    public let meaning: LoreMeaning?
    public let meaningScriptId: String?
    public let stanzas: [LoreStanzaMatch]
    public let kennings: [LoreKenning]
    public let inscriptions: [RuneInscriptionRef]
    public let relatedRunes: [RuneLinkSummary]

    public init(
        scriptId: String,
        scriptName: String,
        letterId: String,
        char: String?,
        forms: [RuneFormSummary],
        translit: String,
        sounds: [String],
        names: [ScriptLetterName],
        meaning: LoreMeaning?,
        meaningScriptId: String?,
        stanzas: [LoreStanzaMatch],
        kennings: [LoreKenning],
        inscriptions: [RuneInscriptionRef],
        relatedRunes: [RuneLinkSummary]
    ) {
        self.scriptId = scriptId
        self.scriptName = scriptName
        self.letterId = letterId
        self.char = char
        self.forms = forms
        self.translit = translit
        self.sounds = sounds
        self.names = names
        self.meaning = meaning
        self.meaningScriptId = meaningScriptId
        self.stanzas = stanzas
        self.kennings = kennings
        self.inscriptions = inscriptions
        self.relatedRunes = relatedRunes
    }

    public enum CodingKeys: String, CodingKey {
        case scriptId = "script_id"
        case scriptName = "script_name"
        case letterId = "letter_id"
        case char
        case forms
        case translit
        case sounds
        case names
        case meaning
        case meaningScriptId = "meaning_script_id"
        case stanzas
        case kennings
        case inscriptions
        case relatedRunes = "related_runes"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.scriptId = try container.decode(String.self, forKey: .scriptId)
        self.scriptName = try container.decode(String.self, forKey: .scriptName)
        self.letterId = try container.decode(String.self, forKey: .letterId)
        self.char = try container.decodeIfPresent(String.self, forKey: .char)
        self.forms = try container.decode([RuneFormSummary].self, forKey: .forms)
        self.translit = try container.decode(String.self, forKey: .translit)
        self.sounds = try container.decode([String].self, forKey: .sounds)
        self.names = try container.decode([ScriptLetterName].self, forKey: .names)
        self.meaning = try container.decodeIfPresent(LoreMeaning.self, forKey: .meaning)
        self.meaningScriptId = try container.decodeIfPresent(String.self, forKey: .meaningScriptId)
        self.stanzas = try container.decode([LoreStanzaMatch].self, forKey: .stanzas)
        self.kennings = try container.decode([LoreKenning].self, forKey: .kennings)
        self.inscriptions = try container.decode([RuneInscriptionRef].self, forKey: .inscriptions)
        self.relatedRunes = try container.decode([RuneLinkSummary].self, forKey: .relatedRunes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(scriptId, forKey: .scriptId)
        try container.encode(scriptName, forKey: .scriptName)
        try container.encode(letterId, forKey: .letterId)
        try container.encode(char, forKey: .char)
        try container.encode(forms, forKey: .forms)
        try container.encode(translit, forKey: .translit)
        try container.encode(sounds, forKey: .sounds)
        try container.encode(names, forKey: .names)
        try container.encode(meaning, forKey: .meaning)
        try container.encode(meaningScriptId, forKey: .meaningScriptId)
        try container.encode(stanzas, forKey: .stanzas)
        try container.encode(kennings, forKey: .kennings)
        try container.encode(inscriptions, forKey: .inscriptions)
        try container.encode(relatedRunes, forKey: .relatedRunes)
    }
}

public struct RuneResult: Codable, Sendable, Equatable {
    public let query: String
    public let packInstalled: Bool
    public let packMissingNotice: String?
    public let licence: String?
    public let blocks: [RuneBlock]
    public let sources: [LoreWork]

    public init(
        query: String,
        packInstalled: Bool,
        packMissingNotice: String?,
        licence: String?,
        blocks: [RuneBlock],
        sources: [LoreWork]
    ) {
        self.query = query
        self.packInstalled = packInstalled
        self.packMissingNotice = packMissingNotice
        self.licence = licence
        self.blocks = blocks
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case query
        case packInstalled = "pack_installed"
        case packMissingNotice = "pack_missing_notice"
        case licence
        case blocks
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.query = try container.decode(String.self, forKey: .query)
        self.packInstalled = try container.decode(Bool.self, forKey: .packInstalled)
        self.packMissingNotice = try container.decodeIfPresent(String.self, forKey: .packMissingNotice)
        self.licence = try container.decodeIfPresent(String.self, forKey: .licence)
        self.blocks = try container.decode([RuneBlock].self, forKey: .blocks)
        self.sources = try container.decode([LoreWork].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(query, forKey: .query)
        try container.encode(packInstalled, forKey: .packInstalled)
        try container.encode(packMissingNotice, forKey: .packMissingNotice)
        try container.encode(licence, forKey: .licence)
        try container.encode(blocks, forKey: .blocks)
        try container.encode(sources, forKey: .sources)
    }
}

public struct PoemResult: Codable, Sendable, Equatable {
    public let poems: [LorePoemSummary]
    public let poem: LorePoem?
    public let licence: String
    public let sources: [LoreWork]

    public init(
        poems: [LorePoemSummary],
        poem: LorePoem?,
        licence: String,
        sources: [LoreWork]
    ) {
        self.poems = poems
        self.poem = poem
        self.licence = licence
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case poems
        case poem
        case licence
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.poems = try container.decode([LorePoemSummary].self, forKey: .poems)
        self.poem = try container.decodeIfPresent(LorePoem.self, forKey: .poem)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.sources = try container.decode([LoreWork].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(poems, forKey: .poems)
        try container.encode(poem, forKey: .poem)
        try container.encode(licence, forKey: .licence)
        try container.encode(sources, forKey: .sources)
    }
}

public struct KenningsResult: Codable, Sendable, Equatable {
    public let query: String
    public let includeAll: Bool
    public let licence: String
    public let matchedLetters: [String]
    public let items: [LoreKenning]
    public let sources: [LoreWork]

    public init(
        query: String,
        includeAll: Bool,
        licence: String,
        matchedLetters: [String],
        items: [LoreKenning],
        sources: [LoreWork]
    ) {
        self.query = query
        self.includeAll = includeAll
        self.licence = licence
        self.matchedLetters = matchedLetters
        self.items = items
        self.sources = sources
    }

    public enum CodingKeys: String, CodingKey {
        case query
        case includeAll = "include_all"
        case licence
        case matchedLetters = "matched_letters"
        case items
        case sources
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.query = try container.decode(String.self, forKey: .query)
        self.includeAll = try container.decode(Bool.self, forKey: .includeAll)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.matchedLetters = try container.decode([String].self, forKey: .matchedLetters)
        self.items = try container.decode([LoreKenning].self, forKey: .items)
        self.sources = try container.decode([LoreWork].self, forKey: .sources)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(query, forKey: .query)
        try container.encode(includeAll, forKey: .includeAll)
        try container.encode(licence, forKey: .licence)
        try container.encode(matchedLetters, forKey: .matchedLetters)
        try container.encode(items, forKey: .items)
        try container.encode(sources, forKey: .sources)
    }
}

public struct BuildRuneLoreResult: Codable, Sendable, Equatable {
    public let path: String
    public let sizeBytes: Int
    public let sha256: String
    public let poems: Int
    public let kennings: Int
    public let meanings: Int
    public let works: Int

    public init(
        path: String,
        sizeBytes: Int,
        sha256: String,
        poems: Int,
        kennings: Int,
        meanings: Int,
        works: Int
    ) {
        self.path = path
        self.sizeBytes = sizeBytes
        self.sha256 = sha256
        self.poems = poems
        self.kennings = kennings
        self.meanings = meanings
        self.works = works
    }

    public enum CodingKeys: String, CodingKey {
        case path
        case sizeBytes = "size_bytes"
        case sha256
        case poems
        case kennings
        case meanings
        case works
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.path = try container.decode(String.self, forKey: .path)
        self.sizeBytes = try container.decode(Int.self, forKey: .sizeBytes)
        self.sha256 = try container.decode(String.self, forKey: .sha256)
        self.poems = try container.decode(Int.self, forKey: .poems)
        self.kennings = try container.decode(Int.self, forKey: .kennings)
        self.meanings = try container.decode(Int.self, forKey: .meanings)
        self.works = try container.decode(Int.self, forKey: .works)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(path, forKey: .path)
        try container.encode(sizeBytes, forKey: .sizeBytes)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(poems, forKey: .poems)
        try container.encode(kennings, forKey: .kennings)
        try container.encode(meanings, forKey: .meanings)
        try container.encode(works, forKey: .works)
    }
}

public enum PronounceWordStatus: Codable, Sendable, Equatable, Hashable {
    case pronounced
    case undecided
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .pronounced: return "pronounced"
        case .undecided: return "undecided"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "pronounced": self = .pronounced
        case "undecided": self = .undecided
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum PronounceWordOrigin: Codable, Sendable, Equatable, Hashable {
    case wiktionary
    case rule
    case undecided
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .wiktionary: return "wiktionary"
        case .rule: return "rule"
        case .undecided: return "undecided"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "wiktionary": self = .wiktionary
        case "rule": self = .rule
        case "undecided": self = .undecided
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct PronounceWord: Codable, Sendable, Equatable {
    public let word: String
    public let status: PronounceWordStatus
    public let ipa: String?
    public let spokenIpa: String?
    public let label: String
    public let origin: PronounceWordOrigin
    public let notes: [String]
    public let sources: [String]
    public let refusalRule: String?
    public let reason: String?
    public let resolvedLemma: String?
    public let resolvedEntryId: String?
    public let resolvedSlot: String?

    public init(
        word: String,
        status: PronounceWordStatus,
        ipa: String?,
        spokenIpa: String?,
        label: String,
        origin: PronounceWordOrigin,
        notes: [String],
        sources: [String],
        refusalRule: String? = nil,
        reason: String? = nil,
        resolvedLemma: String? = nil,
        resolvedEntryId: String? = nil,
        resolvedSlot: String? = nil
    ) {
        self.word = word
        self.status = status
        self.ipa = ipa
        self.spokenIpa = spokenIpa
        self.label = label
        self.origin = origin
        self.notes = notes
        self.sources = sources
        self.refusalRule = refusalRule
        self.reason = reason
        self.resolvedLemma = resolvedLemma
        self.resolvedEntryId = resolvedEntryId
        self.resolvedSlot = resolvedSlot
    }

    public enum CodingKeys: String, CodingKey {
        case word
        case status
        case ipa
        case spokenIpa = "spoken_ipa"
        case label
        case origin
        case notes
        case sources
        case refusalRule = "refusal_rule"
        case reason
        case resolvedLemma = "resolved_lemma"
        case resolvedEntryId = "resolved_entry_id"
        case resolvedSlot = "resolved_slot"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.word = try container.decode(String.self, forKey: .word)
        self.status = try container.decode(PronounceWordStatus.self, forKey: .status)
        self.ipa = try container.decodeIfPresent(String.self, forKey: .ipa)
        self.spokenIpa = try container.decodeIfPresent(String.self, forKey: .spokenIpa)
        self.label = try container.decode(String.self, forKey: .label)
        self.origin = try container.decode(PronounceWordOrigin.self, forKey: .origin)
        self.notes = try container.decode([String].self, forKey: .notes)
        self.sources = try container.decode([String].self, forKey: .sources)
        self.refusalRule = try container.decodeIfPresent(String.self, forKey: .refusalRule)
        self.reason = try container.decodeIfPresent(String.self, forKey: .reason)
        self.resolvedLemma = try container.decodeIfPresent(String.self, forKey: .resolvedLemma)
        self.resolvedEntryId = try container.decodeIfPresent(String.self, forKey: .resolvedEntryId)
        self.resolvedSlot = try container.decodeIfPresent(String.self, forKey: .resolvedSlot)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(word, forKey: .word)
        try container.encode(status, forKey: .status)
        try container.encode(ipa, forKey: .ipa)
        try container.encode(spokenIpa, forKey: .spokenIpa)
        try container.encode(label, forKey: .label)
        try container.encode(origin, forKey: .origin)
        try container.encode(notes, forKey: .notes)
        try container.encode(sources, forKey: .sources)
        try container.encodeIfPresent(refusalRule, forKey: .refusalRule)
        try container.encodeIfPresent(reason, forKey: .reason)
        try container.encodeIfPresent(resolvedLemma, forKey: .resolvedLemma)
        try container.encodeIfPresent(resolvedEntryId, forKey: .resolvedEntryId)
        try container.encodeIfPresent(resolvedSlot, forKey: .resolvedSlot)
    }
}

public struct VoiceSpeaker: Codable, Sendable, Equatable {
    public let name: String
    public let sourceDataset: String
    public let sourceLicence: String
    public let endorsed: Bool

    public init(
        name: String,
        sourceDataset: String,
        sourceLicence: String,
        endorsed: Bool
    ) {
        self.name = name
        self.sourceDataset = sourceDataset
        self.sourceLicence = sourceLicence
        self.endorsed = endorsed
    }

    public enum CodingKeys: String, CodingKey {
        case name
        case sourceDataset = "source_dataset"
        case sourceLicence = "source_licence"
        case endorsed
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.sourceDataset = try container.decode(String.self, forKey: .sourceDataset)
        self.sourceLicence = try container.decode(String.self, forKey: .sourceLicence)
        self.endorsed = try container.decode(Bool.self, forKey: .endorsed)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(sourceDataset, forKey: .sourceDataset)
        try container.encode(sourceLicence, forKey: .sourceLicence)
        try container.encode(endorsed, forKey: .endorsed)
    }
}

public enum PronounceResultOrigin: Codable, Sendable, Equatable, Hashable {
    case wiktionary
    case rule
    case mixed
    case undecided
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .wiktionary: return "wiktionary"
        case .rule: return "rule"
        case .mixed: return "mixed"
        case .undecided: return "undecided"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "wiktionary": self = .wiktionary
        case "rule": self = .rule
        case "mixed": self = .mixed
        case "undecided": self = .undecided
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct PronounceResult: Codable, Sendable, Equatable {
    public let input: String
    public let language: String
    public let label: String
    public let ipa: String?
    public let spokenIpa: String?
    public let origin: PronounceResultOrigin
    public let licence: String?
    public let attribution: String?
    public let words: [PronounceWord]
    public let undecided: [PronounceWord]

    public init(
        input: String,
        language: String,
        label: String,
        ipa: String?,
        spokenIpa: String?,
        origin: PronounceResultOrigin,
        licence: String? = nil,
        attribution: String? = nil,
        words: [PronounceWord],
        undecided: [PronounceWord]
    ) {
        self.input = input
        self.language = language
        self.label = label
        self.ipa = ipa
        self.spokenIpa = spokenIpa
        self.origin = origin
        self.licence = licence
        self.attribution = attribution
        self.words = words
        self.undecided = undecided
    }

    public enum CodingKeys: String, CodingKey {
        case input
        case language
        case label
        case ipa
        case spokenIpa = "spoken_ipa"
        case origin
        case licence
        case attribution
        case words
        case undecided
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.input = try container.decode(String.self, forKey: .input)
        self.language = try container.decode(String.self, forKey: .language)
        self.label = try container.decode(String.self, forKey: .label)
        self.ipa = try container.decodeIfPresent(String.self, forKey: .ipa)
        self.spokenIpa = try container.decodeIfPresent(String.self, forKey: .spokenIpa)
        self.origin = try container.decode(PronounceResultOrigin.self, forKey: .origin)
        self.licence = try container.decodeIfPresent(String.self, forKey: .licence)
        self.attribution = try container.decodeIfPresent(String.self, forKey: .attribution)
        self.words = try container.decode([PronounceWord].self, forKey: .words)
        self.undecided = try container.decode([PronounceWord].self, forKey: .undecided)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(input, forKey: .input)
        try container.encode(language, forKey: .language)
        try container.encode(label, forKey: .label)
        try container.encode(ipa, forKey: .ipa)
        try container.encode(spokenIpa, forKey: .spokenIpa)
        try container.encode(origin, forKey: .origin)
        try container.encodeIfPresent(licence, forKey: .licence)
        try container.encodeIfPresent(attribution, forKey: .attribution)
        try container.encode(words, forKey: .words)
        try container.encode(undecided, forKey: .undecided)
    }
}

public struct SpeakResult: Codable, Sendable, Equatable {
    public let input: String
    public let spokenIpa: String
    public let label: String
    public let out: String?
    public let sampleRate: Int
    public let samples: Int
    public let durationSec: Double
    public let notice: String
    public let speaker: VoiceSpeaker

    public init(
        input: String,
        spokenIpa: String,
        label: String,
        out: String?,
        sampleRate: Int,
        samples: Int,
        durationSec: Double,
        notice: String,
        speaker: VoiceSpeaker
    ) {
        self.input = input
        self.spokenIpa = spokenIpa
        self.label = label
        self.out = out
        self.sampleRate = sampleRate
        self.samples = samples
        self.durationSec = durationSec
        self.notice = notice
        self.speaker = speaker
    }

    public enum CodingKeys: String, CodingKey {
        case input
        case spokenIpa = "spoken_ipa"
        case label
        case out
        case sampleRate = "sample_rate"
        case samples
        case durationSec = "duration_sec"
        case notice
        case speaker
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.input = try container.decode(String.self, forKey: .input)
        self.spokenIpa = try container.decode(String.self, forKey: .spokenIpa)
        self.label = try container.decode(String.self, forKey: .label)
        self.out = try container.decodeIfPresent(String.self, forKey: .out)
        self.sampleRate = try container.decode(Int.self, forKey: .sampleRate)
        self.samples = try container.decode(Int.self, forKey: .samples)
        self.durationSec = try container.decode(Double.self, forKey: .durationSec)
        self.notice = try container.decode(String.self, forKey: .notice)
        self.speaker = try container.decode(VoiceSpeaker.self, forKey: .speaker)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(input, forKey: .input)
        try container.encode(spokenIpa, forKey: .spokenIpa)
        try container.encode(label, forKey: .label)
        try container.encode(out, forKey: .out)
        try container.encode(sampleRate, forKey: .sampleRate)
        try container.encode(samples, forKey: .samples)
        try container.encode(durationSec, forKey: .durationSec)
        try container.encode(notice, forKey: .notice)
        try container.encode(speaker, forKey: .speaker)
    }
}

public struct DataInstallVoiceResult: Codable, Sendable, Equatable {
    public let voiceId: String
    public let packVersion: String
    public let path: String
    public let files: [String]
    public let manifestSha256: String
    public let notice: String
    public let speaker: VoiceSpeaker

    public init(
        voiceId: String,
        packVersion: String,
        path: String,
        files: [String],
        manifestSha256: String,
        notice: String,
        speaker: VoiceSpeaker
    ) {
        self.voiceId = voiceId
        self.packVersion = packVersion
        self.path = path
        self.files = files
        self.manifestSha256 = manifestSha256
        self.notice = notice
        self.speaker = speaker
    }

    public enum CodingKeys: String, CodingKey {
        case voiceId = "voice_id"
        case packVersion = "pack_version"
        case path
        case files
        case manifestSha256 = "manifest_sha256"
        case notice
        case speaker
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.voiceId = try container.decode(String.self, forKey: .voiceId)
        self.packVersion = try container.decode(String.self, forKey: .packVersion)
        self.path = try container.decode(String.self, forKey: .path)
        self.files = try container.decode([String].self, forKey: .files)
        self.manifestSha256 = try container.decode(String.self, forKey: .manifestSha256)
        self.notice = try container.decode(String.self, forKey: .notice)
        self.speaker = try container.decode(VoiceSpeaker.self, forKey: .speaker)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(voiceId, forKey: .voiceId)
        try container.encode(packVersion, forKey: .packVersion)
        try container.encode(path, forKey: .path)
        try container.encode(files, forKey: .files)
        try container.encode(manifestSha256, forKey: .manifestSha256)
        try container.encode(notice, forKey: .notice)
        try container.encode(speaker, forKey: .speaker)
    }
}

public struct BindruneCombination: Codable, Sendable, Equatable {
    public let runes: String
    public let letters: String
    public let finds: Int
    public let drawn: Bool

    public init(
        runes: String,
        letters: String,
        finds: Int,
        drawn: Bool
    ) {
        self.runes = runes
        self.letters = letters
        self.finds = finds
        self.drawn = drawn
    }

    public enum CodingKeys: String, CodingKey {
        case runes
        case letters
        case finds
        case drawn
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.runes = try container.decode(String.self, forKey: .runes)
        self.letters = try container.decode(String.self, forKey: .letters)
        self.finds = try container.decode(Int.self, forKey: .finds)
        self.drawn = try container.decode(Bool.self, forKey: .drawn)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(runes, forKey: .runes)
        try container.encode(letters, forKey: .letters)
        try container.encode(finds, forKey: .finds)
        try container.encode(drawn, forKey: .drawn)
    }
}

public struct BindrunesSource: Codable, Sendable, Equatable {
    public let database: String
    public let institution: String
    public let licence: String
    public let note: String

    public init(
        database: String,
        institution: String,
        licence: String,
        note: String
    ) {
        self.database = database
        self.institution = institution
        self.licence = licence
        self.note = note
    }

    public enum CodingKeys: String, CodingKey {
        case database
        case institution
        case licence
        case note
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.database = try container.decode(String.self, forKey: .database)
        self.institution = try container.decode(String.self, forKey: .institution)
        self.licence = try container.decode(String.self, forKey: .licence)
        self.note = try container.decode(String.self, forKey: .note)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(database, forKey: .database)
        try container.encode(institution, forKey: .institution)
        try container.encode(licence, forKey: .licence)
        try container.encode(note, forKey: .note)
    }
}

public struct BindrunesResult: Codable, Sendable, Equatable {
    public let script: String
    public let combinations: [BindruneCombination]
    public let source: BindrunesSource

    public init(
        script: String,
        combinations: [BindruneCombination],
        source: BindrunesSource
    ) {
        self.script = script
        self.combinations = combinations
        self.source = source
    }

    public enum CodingKeys: String, CodingKey {
        case script
        case combinations
        case source
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.script = try container.decode(String.self, forKey: .script)
        self.combinations = try container.decode([BindruneCombination].self, forKey: .combinations)
        self.source = try container.decode(BindrunesSource.self, forKey: .source)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(script, forKey: .script)
        try container.encode(combinations, forKey: .combinations)
        try container.encode(source, forKey: .source)
    }
}

// MARK: - Request Models

public enum SearchMode: Codable, Sendable, Equatable, Hashable {
    case auto
    case headword
    case gloss
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .auto: return "auto"
        case .headword: return "headword"
        case .gloss: return "gloss"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "auto": self = .auto
        case "headword": self = .headword
        case "gloss": self = .gloss
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum Pos: Codable, Sendable, Equatable, Hashable {
    case noun
    case propn
    case verb
    case adj
    case adv
    case pron
    case det
    case num
    case adp
    case cconj
    case part
    case intj
    case x
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .noun: return "noun"
        case .propn: return "propn"
        case .verb: return "verb"
        case .adj: return "adj"
        case .adv: return "adv"
        case .pron: return "pron"
        case .det: return "det"
        case .num: return "num"
        case .adp: return "adp"
        case .cconj: return "cconj"
        case .part: return "part"
        case .intj: return "intj"
        case .x: return "x"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "noun": self = .noun
        case "propn": self = .propn
        case "verb": self = .verb
        case "adj": self = .adj
        case "adv": self = .adv
        case "pron": self = .pron
        case "det": self = .det
        case "num": self = .num
        case "adp": self = .adp
        case "cconj": self = .cconj
        case "part": self = .part
        case "intj": self = .intj
        case "x": self = .x
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum Separator: Codable, Sendable, Equatable, Hashable {
    case none
    case space
    case singleDot
    case doubleDot
    case cross
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .none: return "none"
        case .space: return "space"
        case .singleDot: return "single-dot"
        case .doubleDot: return "double-dot"
        case .cross: return "cross"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "none": self = .none
        case "space": self = .space
        case "single-dot": self = .singleDot
        case "double-dot": self = .doubleDot
        case "cross": self = .cross
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum Direction: Codable, Sendable, Equatable, Hashable {
    case ltr
    case rtl
    case boustrophedon
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .ltr: return "ltr"
        case .rtl: return "rtl"
        case .boustrophedon: return "boustrophedon"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "ltr": self = .ltr
        case "rtl": self = .rtl
        case "boustrophedon": self = .boustrophedon
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct SearchRequest: Codable, Sendable, Equatable {
    public let query: String
    public let language: String?
    public let mode: SearchMode?
    public let limit: Int?
    public let typos: Bool?
    public let attestedOnly: Bool?

    public init(
        query: String,
        language: String? = nil,
        mode: SearchMode? = nil,
        limit: Int? = nil,
        typos: Bool? = nil,
        attestedOnly: Bool? = nil
    ) {
        self.query = query
        self.language = language
        self.mode = mode
        self.limit = limit
        self.typos = typos
        self.attestedOnly = attestedOnly
    }

    public enum CodingKeys: String, CodingKey {
        case query
        case language
        case mode
        case limit
        case typos
        case attestedOnly = "attested_only"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.query = try container.decode(String.self, forKey: .query)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.mode = try container.decodeIfPresent(SearchMode.self, forKey: .mode)
        self.limit = try container.decodeIfPresent(Int.self, forKey: .limit)
        self.typos = try container.decodeIfPresent(Bool.self, forKey: .typos)
        self.attestedOnly = try container.decodeIfPresent(Bool.self, forKey: .attestedOnly)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(query, forKey: .query)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(mode, forKey: .mode)
        try container.encodeIfPresent(limit, forKey: .limit)
        try container.encodeIfPresent(typos, forKey: .typos)
        try container.encodeIfPresent(attestedOnly, forKey: .attestedOnly)
    }
}

public struct EntryRequest: Codable, Sendable, Equatable {
    public let idOrLemma: String
    public let language: String?
    public let withRunes: Bool?

    public init(
        idOrLemma: String,
        language: String? = nil,
        withRunes: Bool? = nil
    ) {
        self.idOrLemma = idOrLemma
        self.language = language
        self.withRunes = withRunes
    }

    public enum CodingKeys: String, CodingKey {
        case idOrLemma = "id_or_lemma"
        case language
        case withRunes = "with_runes"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.idOrLemma = try container.decode(String.self, forKey: .idOrLemma)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.withRunes = try container.decodeIfPresent(Bool.self, forKey: .withRunes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(idOrLemma, forKey: .idOrLemma)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(withRunes, forKey: .withRunes)
    }
}

public struct EtymologyRequest: Codable, Sendable, Equatable {
    public let id: String
    public let maxDepth: Int?

    public init(id: String, maxDepth: Int? = nil) {
        self.id = id
        self.maxDepth = maxDepth
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case maxDepth = "max_depth"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.maxDepth = try container.decodeIfPresent(Int.self, forKey: .maxDepth)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(maxDepth, forKey: .maxDepth)
    }
}

public struct DescendantsRequest: Codable, Sendable, Equatable {
    public let id: String

    public init(id: String) {
        self.id = id
    }

    public enum CodingKeys: String, CodingKey {
        case id
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
    }
}

public struct ParadigmRequest: Codable, Sendable, Equatable {
    public let id: String

    public init(id: String) {
        self.id = id
    }

    public enum CodingKeys: String, CodingKey {
        case id
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
    }
}

public struct AnalyseRequest: Codable, Sendable, Equatable {
    public let form: String
    public let language: String?

    public init(form: String, language: String? = nil) {
        self.form = form
        self.language = language
    }

    public enum CodingKeys: String, CodingKey {
        case form
        case language
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.form = try container.decode(String.self, forKey: .form)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(form, forKey: .form)
        try container.encodeIfPresent(language, forKey: .language)
    }
}

public struct AttestsRequest: Codable, Sendable, Equatable {
    public let idOrLemma: String
    public let language: String?
    public let country: String?
    public let region: String?
    public let period: String?
    public let limit: Int?
    public let offset: Int?

    public init(
        idOrLemma: String,
        language: String? = nil,
        country: String? = nil,
        region: String? = nil,
        period: String? = nil,
        limit: Int? = nil,
        offset: Int? = nil
    ) {
        self.idOrLemma = idOrLemma
        self.language = language
        self.country = country
        self.region = region
        self.period = period
        self.limit = limit
        self.offset = offset
    }

    public enum CodingKeys: String, CodingKey {
        case idOrLemma = "id_or_lemma"
        case language
        case country
        case region
        case period
        case limit
        case offset
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.idOrLemma = try container.decode(String.self, forKey: .idOrLemma)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.country = try container.decodeIfPresent(String.self, forKey: .country)
        self.region = try container.decodeIfPresent(String.self, forKey: .region)
        self.period = try container.decodeIfPresent(String.self, forKey: .period)
        self.limit = try container.decodeIfPresent(Int.self, forKey: .limit)
        self.offset = try container.decodeIfPresent(Int.self, forKey: .offset)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(idOrLemma, forKey: .idOrLemma)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(country, forKey: .country)
        try container.encodeIfPresent(region, forKey: .region)
        try container.encodeIfPresent(period, forKey: .period)
        try container.encodeIfPresent(limit, forKey: .limit)
        try container.encodeIfPresent(offset, forKey: .offset)
    }
}

public struct WriteRequest: Codable, Sendable, Equatable {
    public let textOrId: String
    public let slot: String?
    public let pairing: String?
    public let separator: Separator?
    public let direction: Direction?
    public let maxAlternatives: Int?
    public let trace: Bool?
    public let bindrunes: Bool?

    public init(
        textOrId: String,
        slot: String? = nil,
        pairing: String? = nil,
        separator: Separator? = nil,
        direction: Direction? = nil,
        maxAlternatives: Int? = nil,
        trace: Bool? = nil,
        bindrunes: Bool? = nil
    ) {
        self.textOrId = textOrId
        self.slot = slot
        self.pairing = pairing
        self.separator = separator
        self.direction = direction
        self.maxAlternatives = maxAlternatives
        self.trace = trace
        self.bindrunes = bindrunes
    }

    public enum CodingKeys: String, CodingKey {
        case textOrId = "text_or_id"
        case slot
        case pairing
        case separator
        case direction
        case maxAlternatives = "max_alternatives"
        case trace
        case bindrunes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.textOrId = try container.decode(String.self, forKey: .textOrId)
        self.slot = try container.decodeIfPresent(String.self, forKey: .slot)
        self.pairing = try container.decodeIfPresent(String.self, forKey: .pairing)
        self.separator = try container.decodeIfPresent(Separator.self, forKey: .separator)
        self.direction = try container.decodeIfPresent(Direction.self, forKey: .direction)
        self.maxAlternatives = try container.decodeIfPresent(Int.self, forKey: .maxAlternatives)
        self.trace = try container.decodeIfPresent(Bool.self, forKey: .trace)
        self.bindrunes = try container.decodeIfPresent(Bool.self, forKey: .bindrunes)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(textOrId, forKey: .textOrId)
        try container.encodeIfPresent(slot, forKey: .slot)
        try container.encodeIfPresent(pairing, forKey: .pairing)
        try container.encodeIfPresent(separator, forKey: .separator)
        try container.encodeIfPresent(direction, forKey: .direction)
        try container.encodeIfPresent(maxAlternatives, forKey: .maxAlternatives)
        try container.encodeIfPresent(trace, forKey: .trace)
        try container.encodeIfPresent(bindrunes, forKey: .bindrunes)
    }
}

public struct ReadRequest: Codable, Sendable, Equatable {
    public let runes: String
    public let pairing: String?
    public let maxCandidates: Int?

    public init(
        runes: String,
        pairing: String? = nil,
        maxCandidates: Int? = nil
    ) {
        self.runes = runes
        self.pairing = pairing
        self.maxCandidates = maxCandidates
    }

    public enum CodingKeys: String, CodingKey {
        case runes
        case pairing
        case maxCandidates = "max_candidates"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.runes = try container.decode(String.self, forKey: .runes)
        self.pairing = try container.decodeIfPresent(String.self, forKey: .pairing)
        self.maxCandidates = try container.decodeIfPresent(Int.self, forKey: .maxCandidates)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(runes, forKey: .runes)
        try container.encodeIfPresent(pairing, forKey: .pairing)
        try container.encodeIfPresent(maxCandidates, forKey: .maxCandidates)
    }
}

public struct TranslitRequest: Codable, Sendable, Equatable {
    public let text: String
    public let script: String?
    public let reverse: Bool?

    public init(
        text: String,
        script: String? = nil,
        reverse: Bool? = nil
    ) {
        self.text = text
        self.script = script
        self.reverse = reverse
    }

    public enum CodingKeys: String, CodingKey {
        case text
        case script
        case reverse
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.script = try container.decodeIfPresent(String.self, forKey: .script)
        self.reverse = try container.decodeIfPresent(Bool.self, forKey: .reverse)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(text, forKey: .text)
        try container.encodeIfPresent(script, forKey: .script)
        try container.encodeIfPresent(reverse, forKey: .reverse)
    }
}

public struct CompareRequest: Codable, Sendable, Equatable {
    public let words: [String]
    public let language: String?

    public init(words: [String], language: String? = nil) {
        self.words = words
        self.language = language
    }

    public enum CodingKeys: String, CodingKey {
        case words
        case language
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.words = try container.decode([String].self, forKey: .words)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(words, forKey: .words)
        try container.encodeIfPresent(language, forKey: .language)
    }
}

public struct AlliterateRequest: Codable, Sendable, Equatable {
    public let word: String
    public let language: String?
    public let pos: [Pos]?
    public let limit: Int?
    public let prefixSkip: Bool?
    public let sameVowel: Bool?
    public let norse: Bool?
    public let sameRoot: Bool?

    public init(
        word: String,
        language: String? = nil,
        pos: [Pos]? = nil,
        limit: Int? = nil,
        prefixSkip: Bool? = nil,
        sameVowel: Bool? = nil,
        norse: Bool? = nil,
        sameRoot: Bool? = nil
    ) {
        self.word = word
        self.language = language
        self.pos = pos
        self.limit = limit
        self.prefixSkip = prefixSkip
        self.sameVowel = sameVowel
        self.norse = norse
        self.sameRoot = sameRoot
    }

    public enum CodingKeys: String, CodingKey {
        case word
        case language
        case pos
        case limit
        case prefixSkip = "prefix_skip"
        case sameVowel = "same_vowel"
        case norse
        case sameRoot = "same_root"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.word = try container.decode(String.self, forKey: .word)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.pos = try container.decodeIfPresent([Pos].self, forKey: .pos)
        self.limit = try container.decodeIfPresent(Int.self, forKey: .limit)
        self.prefixSkip = try container.decodeIfPresent(Bool.self, forKey: .prefixSkip)
        self.sameVowel = try container.decodeIfPresent(Bool.self, forKey: .sameVowel)
        self.norse = try container.decodeIfPresent(Bool.self, forKey: .norse)
        self.sameRoot = try container.decodeIfPresent(Bool.self, forKey: .sameRoot)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(word, forKey: .word)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(pos, forKey: .pos)
        try container.encodeIfPresent(limit, forKey: .limit)
        try container.encodeIfPresent(prefixSkip, forKey: .prefixSkip)
        try container.encodeIfPresent(sameVowel, forKey: .sameVowel)
        try container.encodeIfPresent(norse, forKey: .norse)
        try container.encodeIfPresent(sameRoot, forKey: .sameRoot)
    }
}

public struct RhymeRequest: Codable, Sendable, Equatable {
    public let word: String
    public let language: String?
    public let pos: [Pos]?
    public let limit: Int?
    public let prefixSkip: Bool?
    public let half: Bool?
    public let loose: Bool?
    public let sameRoot: Bool?

    public init(
        word: String,
        language: String? = nil,
        pos: [Pos]? = nil,
        limit: Int? = nil,
        prefixSkip: Bool? = nil,
        half: Bool? = nil,
        loose: Bool? = nil,
        sameRoot: Bool? = nil
    ) {
        self.word = word
        self.language = language
        self.pos = pos
        self.limit = limit
        self.prefixSkip = prefixSkip
        self.half = half
        self.loose = loose
        self.sameRoot = sameRoot
    }

    public enum CodingKeys: String, CodingKey {
        case word
        case language
        case pos
        case limit
        case prefixSkip = "prefix_skip"
        case half
        case loose
        case sameRoot = "same_root"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.word = try container.decode(String.self, forKey: .word)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.pos = try container.decodeIfPresent([Pos].self, forKey: .pos)
        self.limit = try container.decodeIfPresent(Int.self, forKey: .limit)
        self.prefixSkip = try container.decodeIfPresent(Bool.self, forKey: .prefixSkip)
        self.half = try container.decodeIfPresent(Bool.self, forKey: .half)
        self.loose = try container.decodeIfPresent(Bool.self, forKey: .loose)
        self.sameRoot = try container.decodeIfPresent(Bool.self, forKey: .sameRoot)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(word, forKey: .word)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(pos, forKey: .pos)
        try container.encodeIfPresent(limit, forKey: .limit)
        try container.encodeIfPresent(prefixSkip, forKey: .prefixSkip)
        try container.encodeIfPresent(half, forKey: .half)
        try container.encodeIfPresent(loose, forKey: .loose)
        try container.encodeIfPresent(sameRoot, forKey: .sameRoot)
    }
}

public struct NameRequest: Codable, Sendable, Equatable {
    public let first: String
    public let second: String
    public let female: Bool?
    public let language: String?
    public let pairing: String?

    public init(
        first: String,
        second: String,
        female: Bool? = nil,
        language: String? = nil,
        pairing: String? = nil
    ) {
        self.first = first
        self.second = second
        self.female = female
        self.language = language
        self.pairing = pairing
    }

    public enum CodingKeys: String, CodingKey {
        case first
        case second
        case female
        case language
        case pairing
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.first = try container.decode(String.self, forKey: .first)
        self.second = try container.decode(String.self, forKey: .second)
        self.female = try container.decodeIfPresent(Bool.self, forKey: .female)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.pairing = try container.decodeIfPresent(String.self, forKey: .pairing)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(first, forKey: .first)
        try container.encode(second, forKey: .second)
        try container.encodeIfPresent(female, forKey: .female)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(pairing, forKey: .pairing)
    }
}

public enum MetreStressMark: Codable, Sendable, Equatable, Hashable {
    case stressed
    case unstressed
    case unknown(String)

    public var rawValue: String {
        switch self {
        case .stressed: return "stressed"
        case .unstressed: return "unstressed"
        case .unknown(let raw): return raw
        }
    }

    public init(rawValue: String) {
        switch rawValue {
        case "stressed": self = .stressed
        case "unstressed": self = .unstressed
        default: self = .unknown(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct MetreWordInput: Codable, Sendable, Equatable {
    public let form: String
    public let entryId: String?
    public let stress: MetreStressMark?
    public let lineBreakAfter: Bool?

    public init(
        form: String,
        entryId: String? = nil,
        stress: MetreStressMark? = nil,
        lineBreakAfter: Bool? = nil
    ) {
        self.form = form
        self.entryId = entryId
        self.stress = stress
        self.lineBreakAfter = lineBreakAfter
    }

    public enum CodingKeys: String, CodingKey {
        case form
        case entryId = "entry_id"
        case stress
        case lineBreakAfter = "line_break_after"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.form = try container.decode(String.self, forKey: .form)
        self.entryId = try container.decodeIfPresent(String.self, forKey: .entryId)
        self.stress = try container.decodeIfPresent(MetreStressMark.self, forKey: .stress)
        self.lineBreakAfter = try container.decodeIfPresent(Bool.self, forKey: .lineBreakAfter)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(form, forKey: .form)
        try container.encodeIfPresent(entryId, forKey: .entryId)
        try container.encodeIfPresent(stress, forKey: .stress)
        try container.encodeIfPresent(lineBreakAfter, forKey: .lineBreakAfter)
    }
}

public struct MetreRequest: Codable, Sendable, Equatable {
    public let language: String?
    public let metre: String?
    public let text: String?
    public let words: [MetreWordInput]?
    public let inscription: String?
    public let section: String?

    public init(
        language: String? = nil,
        metre: String? = nil,
        text: String? = nil,
        words: [MetreWordInput]? = nil,
        inscription: String? = nil,
        section: String? = nil
    ) {
        self.language = language
        self.metre = metre
        self.text = text
        self.words = words
        self.inscription = inscription
        self.section = section
    }

    public enum CodingKeys: String, CodingKey {
        case language
        case metre
        case text
        case words
        case inscription
        case section
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.metre = try container.decodeIfPresent(String.self, forKey: .metre)
        self.text = try container.decodeIfPresent(String.self, forKey: .text)
        self.words = try container.decodeIfPresent([MetreWordInput].self, forKey: .words)
        self.inscription = try container.decodeIfPresent(String.self, forKey: .inscription)
        self.section = try container.decodeIfPresent(String.self, forKey: .section)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(language, forKey: .language)
        try container.encodeIfPresent(metre, forKey: .metre)
        try container.encodeIfPresent(text, forKey: .text)
        try container.encodeIfPresent(words, forKey: .words)
        try container.encodeIfPresent(inscription, forKey: .inscription)
        try container.encodeIfPresent(section, forKey: .section)
    }
}

public struct RuneRequest: Codable, Sendable, Equatable {
    public let query: String
    public let script: String?

    public init(query: String, script: String? = nil) {
        self.query = query
        self.script = script
    }

    public enum CodingKeys: String, CodingKey {
        case query
        case script
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.query = try container.decode(String.self, forKey: .query)
        self.script = try container.decodeIfPresent(String.self, forKey: .script)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(query, forKey: .query)
        try container.encodeIfPresent(script, forKey: .script)
    }
}

public struct PoemRequest: Codable, Sendable, Equatable {
    public let id: String?

    public init(id: String? = nil) {
        self.id = id
    }

    public enum CodingKeys: String, CodingKey {
        case id
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(String.self, forKey: .id)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(id, forKey: .id)
    }
}

public struct BindrunesRequest: Codable, Sendable, Equatable {
    public let script: String

    public init(script: String) {
        self.script = script
    }

    public enum CodingKeys: String, CodingKey {
        case script
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.script = try container.decode(String.self, forKey: .script)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(script, forKey: .script)
    }
}

public struct KenningsRequest: Codable, Sendable, Equatable {
    public let query: String
    public let script: String?
    public let all: Bool?

    public init(
        query: String,
        script: String? = nil,
        all: Bool? = nil
    ) {
        self.query = query
        self.script = script
        self.all = all
    }

    public enum CodingKeys: String, CodingKey {
        case query
        case script
        case all
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.query = try container.decode(String.self, forKey: .query)
        self.script = try container.decodeIfPresent(String.self, forKey: .script)
        self.all = try container.decodeIfPresent(Bool.self, forKey: .all)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(query, forKey: .query)
        try container.encodeIfPresent(script, forKey: .script)
        try container.encodeIfPresent(all, forKey: .all)
    }
}

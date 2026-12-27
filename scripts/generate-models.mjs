#!/usr/bin/env node
// Generates Sources/Wurda/Models.swift deterministically from wurda's
// schemas/cli/envelope.schema.json and schemas/cli/requests.schema.json.
// Zero external dependencies. Pass --check to fail on drift.

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(scriptDir, "..");

function parseArgs(argv) {
  let check = false;
  let schemaDir = path.join(repoRoot, "schemas/cli");
  let outPath = path.join(repoRoot, "Sources/Wurda/Models.swift");
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === "--check") {
      check = true;
    } else if (arg === "--schema-dir") {
      schemaDir = path.resolve(argv[++i]);
    } else if (arg === "--out") {
      outPath = path.resolve(argv[++i]);
    } else {
      throw new Error(`Unknown argument: ${arg}`);
    }
  }
  return { check, schemaDir, outPath };
}

const SWIFT_KEYWORDS = new Set([
  "associatedtype", "class", "deinit", "enum", "extension", "fileprivate",
  "func", "import", "init", "inout", "internal", "let", "open", "operator",
  "private", "precedencegroup", "protocol", "public", "rethrows", "static",
  "struct", "subscript", "typealias", "var", "break", "case", "catch",
  "continue", "default", "defer", "do", "else", "fallthrough", "for", "guard",
  "if", "in", "repeat", "return", "throw", "switch", "where", "while", "as",
  "false", "is", "nil", "self", "Self", "super", "throws", "true", "try",
  "description", "operator", "protocol",
]);

function escapeIdent(name) {
  if (SWIFT_KEYWORDS.has(name) && name !== "description") {
    return `\`${name}\``;
  }
  return name;
}

function snakeToCamel(s) {
  const parts = s.split(/[-_]/).filter((p) => p.length > 0);
  if (parts.length === 0) return s;
  return parts
    .map((p, idx) => {
      if (idx === 0) return p.charAt(0).toLowerCase() + p.slice(1);
      return p.charAt(0).toUpperCase() + p.slice(1);
    })
    .join("");
}

function enumCaseName(raw) {
  const cleaned = raw.replace(/[^A-Za-z0-9]+/g, "_").replace(/^_+|_+$/g, "");
  if (!cleaned) return "empty";
  let camel = snakeToCamel(cleaned);
  if (/^[0-9]/.test(camel)) camel = `value${camel}`;
  return escapeIdent(camel);
}

const SWIFT_TYPE_NAME_OVERRIDES = {
  InscriptionPhotoEntry: "CLIInscriptionPhotoEntry",
  InscriptionPhotoCredit: "CLIInscriptionPhotoCredit",
  InscriptionPhotoLink: "CLIInscriptionPhotoLink",
};

function swiftDefName(schemaName) {
  return SWIFT_TYPE_NAME_OVERRIDES[schemaName] ?? schemaName;
}

function refName(ref) {
  const prefix = "#/$defs/";
  if (!ref.startsWith(prefix)) {
    throw new Error(`Unsupported $ref: ${ref}`);
  }
  return swiftDefName(ref.slice(prefix.length));
}

function isNullableSchema(schema) {
  if (Array.isArray(schema.type) && schema.type.includes("null")) return true;
  if (Array.isArray(schema.oneOf)) {
    return schema.oneOf.some((b) => b.type === "null");
  }
  return false;
}

function unwrapNullable(schema) {
  if (Array.isArray(schema.type)) {
    const nonNull = schema.type.filter((t) => t !== "null");
    if (nonNull.length === 1) {
      return { ...schema, type: nonNull[0] };
    }
  }
  if (Array.isArray(schema.oneOf)) {
    const nonNull = schema.oneOf.filter((b) => b.type !== "null");
    if (nonNull.length === 1) {
      return nonNull[0];
    }
  }
  return schema;
}

function swiftType(schema, contextName = "") {
  if (schema.$ref) {
    return refName(schema.$ref);
  }
  const nullable = isNullableSchema(schema);
  const inner = nullable ? unwrapNullable(schema) : schema;
  const suffix = nullable ? "?" : "";

  if (inner.$ref) {
    return `${refName(inner.$ref)}${suffix}`;
  }
  if (inner.enum && inner.enum.every((v) => typeof v === "string")) {
    return contextName ? `${contextName}${suffix}` : `String${suffix}`;
  }
  if (inner.const !== undefined) {
    if (typeof inner.const === "string") return `String${suffix}`;
    if (typeof inner.const === "number") return `Int${suffix}`;
    if (typeof inner.const === "boolean") return `Bool${suffix}`;
  }
  if (Array.isArray(inner.oneOf)) {
    if (contextName === "LabelInscription") {
      return `LabelInscription${suffix}`;
    }
    return `JSONValue${suffix}`;
  }
  switch (inner.type) {
    case "string":
      return `String${suffix}`;
    case "integer":
      return `Int${suffix}`;
    case "number":
      return `Double${suffix}`;
    case "boolean":
      return `Bool${suffix}`;
    case "array": {
      const itemType = inner.items ? swiftType(inner.items, contextName) : "JSONValue";
      return `[${itemType}]${suffix}`;
    }
    case "object": {
      if (!inner.properties || Object.keys(inner.properties).length === 0) {
        if (inner.additionalProperties && typeof inner.additionalProperties === "object") {
          return `[String: ${swiftType(inner.additionalProperties)}]${suffix}`;
        }
        return `[String: JSONValue]${suffix}`;
      }
      return `[String: JSONValue]${suffix}`;
    }
    default:
      return `JSONValue${suffix}`;
  }
}

function emitStringEnum(name, values) {
  const caseNames = new Set(values.map((v) => enumCaseName(v)));
  const fallbackCase = caseNames.has("unknown") ? "unrecognized" : "unknown";
  const lines = [];
  lines.push(`public enum ${name}: Codable, Sendable, Equatable, Hashable {`);
  for (const val of values) {
    lines.push(`    case ${enumCaseName(val)}`);
  }
  lines.push(`    case ${fallbackCase}(String)`);
  lines.push("");
  lines.push(`    public var rawValue: String {`);
  lines.push(`        switch self {`);
  for (const val of values) {
    lines.push(`        case .${enumCaseName(val)}: return ${JSON.stringify(val)}`);
  }
  lines.push(`        case .${fallbackCase}(let raw): return raw`);
  lines.push(`        }`);
  lines.push(`    }`);
  lines.push("");
  lines.push(`    public init(rawValue: String) {`);
  lines.push(`        switch rawValue {`);
  for (const val of values) {
    lines.push(`        case ${JSON.stringify(val)}: self = .${enumCaseName(val)}`);
  }
  lines.push(`        default: self = .${fallbackCase}(rawValue)`);
  lines.push(`        }`);
  lines.push(`    }`);
  lines.push("");
  lines.push(`    public init(from decoder: Decoder) throws {`);
  lines.push(`        let container = try decoder.singleValueContainer()`);
  lines.push(`        self.init(rawValue: try container.decode(String.self))`);
  lines.push(`    }`);
  lines.push("");
  lines.push(`    public func encode(to encoder: Encoder) throws {`);
  lines.push(`        var container = encoder.singleValueContainer()`);
  lines.push(`        try container.encode(rawValue)`);
  lines.push(`    }`);
  lines.push(`}`);
  return lines.join("\n");
}

function emitEntryResult() {
  return `public enum EntryResult: Codable, Sendable, Equatable {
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
}`;
}

function emitCompareResult() {
  return `public enum CompareResult: Codable, Sendable, Equatable {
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
}`;
}

function emitAttestationSource() {
  return `public enum AttestationSource: Codable, Sendable, Equatable {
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
}`;
}

function emitLabelInscription() {
  return `public enum LabelInscription: Codable, Sendable, Equatable {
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
}`;
}

function emitObjectStruct(name, schema, options = { isRequest: false }) {
  const props = schema.properties ?? {};
  const required = new Set(schema.required ?? []);
  const entries = Object.entries(props);
  const extraEnums = [];

  const fields = entries.map(([jsonKey, propSchema]) => {
    const camel = snakeToCamel(jsonKey);
    const swiftProp = escapeIdent(camel);
    const isReq = required.has(jsonKey);
    const isNullable = isNullableSchema(propSchema);

    let propType = swiftType(propSchema);
    if (name === "Label" && jsonKey === "inscriptions") {
      propType = "[LabelInscription]";
    } else if (propSchema.enum && propSchema.enum.every((v) => typeof v === "string")) {
      const enumName = `${name}${camel.charAt(0).toUpperCase()}${camel.slice(1)}`;
      extraEnums.push(emitStringEnum(enumName, propSchema.enum));
      propType = enumName;
    } else if (!isReq && !propType.endsWith("?")) {
      propType = `${propType}?`;
    } else if (isReq && isNullable && !propType.endsWith("?")) {
      propType = `${propType}?`;
    }

    return { jsonKey, camel, swiftProp, propType, isReq, isNullable, isOptionalType: propType.endsWith("?") };
  });

  // Skip Equatable on WurdaError here since WurdaError is defined hand-written or generated with Error conformance.
  const lines = [];
  for (const e of extraEnums) {
    lines.push(e);
    lines.push("");
  }

  const conformances = name === "WurdaError"
    ? "Error, Codable, Sendable, Equatable"
    : "Codable, Sendable, Equatable";

  lines.push(`public struct ${name}: ${conformances} {`);
  for (const f of fields) {
    lines.push(`    public let ${f.swiftProp}: ${f.propType}`);
  }

  // Memberwise init
  lines.push("");
  if (fields.length === 0) {
    lines.push(`    public init() {}`);
  } else {
    const params = fields.map((f) => {
      let def = "";
      if (options.isRequest && !f.isReq) {
        def = " = nil";
      } else if (!f.isReq && f.isOptionalType) {
        def = " = nil";
      }
      return `${f.swiftProp}: ${f.propType}${def}`;
    });
    if (params.length <= 2) {
      lines.push(`    public init(${params.join(", ")}) {`);
    } else {
      lines.push(`    public init(`);
      params.forEach((p, idx) => {
        lines.push(`        ${p}${idx + 1 < params.length ? "," : ""}`);
      });
      lines.push(`    ) {`);
    }
    for (const f of fields) {
      lines.push(`        self.${f.swiftProp} = ${f.swiftProp}`);
    }
    lines.push(`    }`);
  }

  // CodingKeys
  lines.push("");
  lines.push(`    public enum CodingKeys: String, CodingKey {`);
  for (const f of fields) {
    if (f.camel === f.jsonKey) {
      lines.push(`        case ${escapeIdent(f.camel)}`);
    } else {
      lines.push(`        case ${escapeIdent(f.camel)} = ${JSON.stringify(f.jsonKey)}`);
    }
  }
  lines.push(`    }`);

  // Explicit init(from:) and encode(to:) for lossless null vs omitted handling
  lines.push("");
  lines.push(`    public init(from decoder: Decoder) throws {`);
  if (fields.length === 0) {
    lines.push(`        _ = try decoder.container(keyedBy: CodingKeys.self)`);
  } else {
    lines.push(`        let container = try decoder.container(keyedBy: CodingKeys.self)`);
    for (const f of fields) {
      const baseType = f.propType.endsWith("?") ? f.propType.slice(0, -1) : f.propType;
      if (f.isOptionalType) {
        lines.push(`        self.${f.swiftProp} = try container.decodeIfPresent(${baseType}.self, forKey: .${escapeIdent(f.camel)})`);
      } else {
        lines.push(`        self.${f.swiftProp} = try container.decode(${f.propType}.self, forKey: .${escapeIdent(f.camel)})`);
      }
    }
  }
  lines.push(`    }`);

  lines.push("");
  lines.push(`    public func encode(to encoder: Encoder) throws {`);
  if (fields.length === 0) {
    lines.push(`        _ = encoder.container(keyedBy: CodingKeys.self)`);
  } else {
    lines.push(`        var container = encoder.container(keyedBy: CodingKeys.self)`);
    for (const f of fields) {
      if (f.isReq && f.isNullable) {
        // Required nullable field: emit explicit JSON null when nil.
        lines.push(`        try container.encode(${f.swiftProp}, forKey: .${escapeIdent(f.camel)})`);
      } else if (f.isOptionalType) {
        // Optional field: omit key when nil.
        lines.push(`        try container.encodeIfPresent(${f.swiftProp}, forKey: .${escapeIdent(f.camel)})`);
      } else {
        lines.push(`        try container.encode(${f.swiftProp}, forKey: .${escapeIdent(f.camel)})`);
      }
    }
  }
  lines.push(`    }`);
  lines.push(`}`);
  return lines.join("\n");
}

function emitGenericUnion(name, schema) {
  return `public enum ${name}: Codable, Sendable, Equatable {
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
}`;
}

function generate(schemaDir) {
  const envelopeSchema = JSON.parse(fs.readFileSync(path.join(schemaDir, "envelope.schema.json"), "utf8"));
  const requestsSchema = JSON.parse(fs.readFileSync(path.join(schemaDir, "requests.schema.json"), "utf8"));

  const chunks = [
    "// GENERATED FILE - DO NOT EDIT.",
    "// Run `node scripts/generate-models.mjs` after updating schemas/cli/*.schema.json.",
    "",
    "import Foundation",
    "",
    "/// Arbitrary JSON value used for forward-compatible union fallbacks and untyped payloads.",
    "public enum JSONValue: Codable, Sendable, Equatable {",
    "    case string(String)",
    "    case int(Int)",
    "    case double(Double)",
    "    case bool(Bool)",
    "    case array([JSONValue])",
    "    case object([String: JSONValue])",
    "    case null",
    "",
    "    public init(from decoder: Decoder) throws {",
    "        let container = try decoder.singleValueContainer()",
    "        if container.decodeNil() {",
    "            self = .null",
    "        } else if let value = try? container.decode(Bool.self) {",
    "            self = .bool(value)",
    "        } else if let value = try? container.decode(Int.self) {",
    "            self = .int(value)",
    "        } else if let value = try? container.decode(Double.self) {",
    "            self = .double(value)",
    "        } else if let value = try? container.decode(String.self) {",
    "            self = .string(value)",
    "        } else if let value = try? container.decode([JSONValue].self) {",
    "            self = .array(value)",
    "        } else if let value = try? container.decode([String: JSONValue].self) {",
    "            self = .object(value)",
    "        } else {",
    "            throw DecodingError.dataCorruptedError(in: container, debugDescription: \"Unsupported JSON value\")",
    "        }",
    "    }",
    "",
    "    public func encode(to encoder: Encoder) throws {",
    "        var container = encoder.singleValueContainer()",
    "        switch self {",
    "        case .string(let value): try container.encode(value)",
    "        case .int(let value): try container.encode(value)",
    "        case .double(let value): try container.encode(value)",
    "        case .bool(let value): try container.encode(value)",
    "        case .array(let value): try container.encode(value)",
    "        case .object(let value): try container.encode(value)",
    "        case .null: try container.encodeNil()",
    "        }",
    "    }",
    "}",
    "",
    emitLabelInscription(),
    "",
  ];

  let emittedCount = 0;

  const emitDefs = (defs, isRequest) => {
    for (const [name, schema] of Object.entries(defs)) {
      const swiftName = swiftDefName(name);
      emittedCount++;
      if (name === "EntryResult") {
        chunks.push(emitEntryResult());
      } else if (name === "CompareResult") {
        chunks.push(emitCompareResult());
      } else if (name === "AttestationSource") {
        chunks.push(emitAttestationSource());
      } else if (schema.type === "object" && !schema.properties && schema.additionalProperties && typeof schema.additionalProperties === "object") {
        const valType = swiftType(schema.additionalProperties);
        chunks.push(`public typealias ${swiftName} = [String: ${valType}]`);
      } else if (schema.enum && schema.enum.every((v) => typeof v === "string")) {
        chunks.push(emitStringEnum(swiftName, schema.enum));
      } else if (schema.oneOf) {
        chunks.push(emitGenericUnion(swiftName, schema));
      } else if (schema.type === "object") {
        chunks.push(emitObjectStruct(swiftName, schema, { isRequest }));
      } else {
        throw new Error(`Unsupported definition ${name}: ${JSON.stringify(schema)}`);
      }
      chunks.push("");
    }
  };

  chunks.push("// MARK: - Envelope and Response Models");
  chunks.push("");
  emitDefs(envelopeSchema.$defs, false);

  chunks.push("// MARK: - Request Models");
  chunks.push("");
  emitDefs(requestsSchema.$defs, true);

  return { content: `${chunks.join("\n").trimEnd()}\n`, count: emittedCount };
}

const args = parseArgs(process.argv.slice(2));
const { content, count } = generate(args.schemaDir);

if (args.check) {
  const existing = fs.existsSync(args.outPath) ? fs.readFileSync(args.outPath, "utf8") : "";
  if (existing !== content) {
    console.error(`Drift detected in ${args.outPath}. Run: node scripts/generate-models.mjs`);
    process.exit(1);
  }
  console.log(`ok: ${args.outPath} is up to date (${count} schema types)`);
} else {
  fs.mkdirSync(path.dirname(args.outPath), { recursive: true });
  fs.writeFileSync(args.outPath, content, "utf8");
  console.log(`generated ${args.outPath} (${count} schema types)`);
}

# Wurda for Swift

Swift package wrapping the Wurda SDK for Proto-Germanic, Old Norse, Gothic, Old English and their scripts via UniFFI and a binary XCFramework.

This package ships **no data** and **no fonts**. Every app supplies its own `.wpk` pack files and matching `.minisig` signatures.

## Platforms

- iOS 16.0 or later (`arm64` device, `arm64` + `x86_64` simulator)
- macOS 13.0 or later (`arm64` + `x86_64`)
- watchOS 27.0 or later (`arm64` device and simulator only)

### Why watchOS 27.0?

Rust stable provides `aarch64-apple-watchos` and `aarch64-apple-watchos-sim`, and does not ship `arm64_32-apple-watchos`.

According to Xcode 27.2's `watchOSDevice.xcspec` (`XCBuild.framework` / `SwiftBuild.framework`), the `arm64_32` architecture carries `DeploymentTargetRange = ( "0", "27" )`, meaning apps targeting watchOS 26 or earlier must include both `arm64` and `arm64_32` slices to pass App Store validation (`ITMS-90733`). Starting with watchOS 27, Apple dropped support for the remaining `arm64_32` watches (Series 8, SE 2nd gen, Ultra 1st gen), so standard watchOS 27 builds require only `arm64`.

## Installation

Add the package in Xcode or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/andskur/wurda-swift", from: "0.6.0"),
]
```

If `swift package resolve` hangs on a Keychain prompt, pass `--disable-keychain`:

```sh
swift package resolve --disable-keychain
```

For local development against a freshly built XCFramework from `wurda/swift/scripts/build-xcframework.sh`, pass a **package-relative** `WURDA_XCFRAMEWORK_PATH`:

```sh
WURDA_LOCAL_XCFRAMEWORK=1 WURDA_XCFRAMEWORK_PATH=LocalXCFramework/WurdaFFI.xcframework swift test --disable-keychain
```

## Data Packs and Verification

| Pack | Language | Status | Size |
| --- | --- | --- | --- |
| `wurda-lexicon-gem-pro-2026.10.01-3.wpk` | Proto-Germanic (`gem-pro`) | Signed release | 4,766,611 B |
| `wurda-lexicon-non-2026.12.24-1.wpk` | Old Norse (`non`) | Unsigned preview (not committed or published) | 4,946,554 B |
| `wurda-lexicon-got-2026.12.25-1.wpk` | Gothic (`got`) | Unsigned preview (not committed or published) | 1,927,714 B |
| `wurda-lexicon-ang-2026.12.25-1.wpk` | Old English (`ang`) | Unsigned preview (not committed or published) | 6,925,125 B |
| `wurda-inscriptions-2026.12.20-1.wpk` | Elder Futhark inscriptions | Signed release | 213,032 B |

The Old Norse preview pack uses pack format 2.3 and requires the `old-norse` engine build.

### Opening one or several packs

Open one signed lexicon pack with `Wurda(lexicon:inscriptions:verify:)`, or open one pack per language with `Wurda(lexicons:inscriptions:verify:)`:

```swift
import Foundation
import Wurda

guard let pgmcURL = Bundle.main.url(forResource: "wurda-lexicon-gem-pro-2026.10.01-3", withExtension: "wpk") else {
    fatalError("Missing Proto-Germanic pack")
}
let inscriptionsURL = Bundle.main.url(forResource: "wurda-inscriptions-2026.12.20-1", withExtension: "wpk")

// Single pack (existing 0.6.0 initializer, still supported unchanged):
let single = try Wurda(lexicon: pgmcURL, inscriptions: inscriptionsURL)

// Multiple packs (one per language):
let dual = try Wurda(
    lexicons: [pgmcURL, oldNorseURL],
    inscriptions: inscriptionsURL,
    verify: .developmentOnly // Use .signed for released, signed packs.
)
```

Every pack is verified by its own sibling `<filename>.minisig` against the built-in Ed25519 release public key (`92C302CDDA0F3753`). A missing or invalid signature throws `WurdaError` with `code == .signature`. In `.developmentOnly`, any pack with a sibling `.minisig` is still verified (and an unreadable `.minisig` throws `.signature`), while unsigned packs print a warning to stderr.

Passing two lexicon packs that cover the same language throws `WurdaError` with `code == .duplicateLanguage`.

### Downloading a second pack at runtime

`Wurda` is immutable once opened. To add a second language pack after startup:

1. Download the `.wpk`, its `.minisig`, the release manifest, and the manifest `.minisig` into `Application Support/wurda/`.
2. Verify them with `Wurda.verifyRelease(manifest:manifestSig:pack:packSig:)` or `Wurda.verifyPack(_:signature:)` before moving them into place.
3. Open a new `Wurda(lexicons: [pgmcURL, nonURL], inscriptions: inscriptionsURL)` instance and swap it in.

### Languages, scripts, and rune variants

Query `catalog()` or `supportedLanguages()` to get a typed list of languages, scripts, pairings, shared `keyFamily` values, and script `fontNote` strings directly from the engine:

```swift
let catalog = try dual.catalog()
for lang in catalog.languages {
    print(lang.code, lang.name, "loaded:", lang.hasLoadedPack)
    for variant in lang.variants {
        print(" ", variant.pairingId, variant.scriptName)
        if let fontNote = variant.fontNote {
            print("   font note:", fontNote)
        }
    }
}
```

Staveless (Hälsinge) runes have no separate Unicode code points (L2/24-129). `ScriptSummary.fontNote` and `RuneVariantInfo.fontNote` report that apps need **BabelStone Runic Staveless** (OFL 1.1, mapping `m` to `U+16D8` and `R` to `U+16E6`) or another compatible staveless font to display staveless shapes. This package does not bundle any font.

## Gothic

Gothic has two variants: the Gothic alphabet (`got.gothic`, the default) and the Elder Futhark (`got.elder-futhark`, a convention of Wurda). `LanguageInfo.variants` puts a language's own writing before conventions. Gothic letters need a font with the Unicode Gothic block, such as Noto Sans Gothic, and lie outside the basic plane, so count `Character` or `unicodeScalars`, never UTF-16 units.

A table form that occurs in the Gothic Bible is `attested` and has `ParadigmForm.inText`:

```swift
let dags = try wurda.paradigm("got/dags-1")
for form in dags.rows.flatMap(\.forms) {
    if let place = form.inText, form.label.kind == .attested {
        print(form.form, place.verses.first ?? "", place.fit) // .severalCells: the text does not tell the cells apart
    }
}
print(dags.text?.edition ?? "") // Show the edition wherever verses are shown.
```

`fit == .severalWords` means that other words share the spelling, and the form stays reconstructed.

## Old English

Old English has one variant, the Anglo-Saxon runes (`ang.futhorc`, 31 signs in the script `anglo-frisian-futhorc`), and can be written and read without a pack:

```swift
let king = try wurda.write(WriteRequest(textOrId: "cyning", pairing: "ang.futhorc"))
print(king.text, king.transliteration) // ᚳᚣᚾᛁᛝ cyniŋ
```

With the preview pack, `EntryDetail.otherSpellings` lists the spellings that Wiktionary keeps on pages of their own (`cyng`, `cyningc`), and each `Sense` names its dictionary: English Wiktionary or Clark Hall (1916). Check verse with the pack open: the engine needs it to tell verbs from nouns.

## Real Release Output Examples

Captured with a release build of `wurda` on `old-norse` (`83abd65`), `wurda-lexicon-gem-pro-2026.10.01-3.wpk`, and preview pack `wurda-lexicon-non-2026.12.24-1.wpk` (SHA-256 `5754c2935ee05dee9ba4a7afc34ffdd44cf7d9abf6ee495089f1181d5673fdc1`):

```text
$ wurda --pack wurda-lexicon-gem-pro-2026.10.01-3.wpk --pack wurda-lexicon-non-2026.12.24-1.wpk --lang gem-pro search wolf --limit 3
*wulfaz   gem-pro/wulfaz-1   noun, masculine, a-stem    wolf   reconstructed
*frekô    gem-pro/freko-1    noun, masculine, an-stem   wolf   reconstructed
*wargaz   gem-pro/wargaz-1   noun, masculine, a-stem    wolf   reconstructed

$ wurda --pack wurda-lexicon-gem-pro-2026.10.01-3.wpk --pack wurda-lexicon-non-2026.12.24-1.wpk --lang non search wolf --limit 3
ulfr     non/ulfr-1     noun, masculine, a-stem    wolf   attested
vitnir   non/vitnir-1   noun, masculine, ja-stem   wolf   attested
vargr    non/vargr-1    noun, masculine, a-stem    wolf   attested
```

```text
$ wurda --pack wurda-lexicon-gem-pro-2026.10.01-3.wpk --pack wurda-lexicon-non-2026.12.24-1.wpk entry non/ulfr-1
ulfr (non/ulfr-1)  noun, masculine, a-stem  attested (English Wiktionary, Zoega (1910))
Runes: ᚢᛚᚠᛦ (ulfR)  reconstructed
1. wolf
2. wolf; ala e-m úlfa, to breed wolves for one, plan mischief (spyr ek þat frá, at Danir muni enn ala oss úlfa); fig. enemy.
Links: gmq-pro: *ᚹᚢᛚᚠᚨᛉ, gem-pro: *wulfaz (gem-pro/wulfaz-1), ine-pro: *wĺ̥kʷos, osx: wulf, ofs: wolf, ang: ƿulf, goh: wolf, got: 𐍅𐌿𐌻𐍆𐍃
```

```text
$ wurda --pack wurda-lexicon-gem-pro-2026.10.01-3.wpk --pack wurda-lexicon-non-2026.12.24-1.wpk forms non/dagr-1
dagr, noun, masculine, a-stem (non/dagr-1)

            Sg ind.  Sg def.  Pl ind.  Pl def.
Nominative  dagr     dagrinn  dagar    dagarnir
Accusative  dag      daginn   daga     dagana
Genitive    dags     dagsins  daga     daganna
Dative      degi     deginum  dǫgum    dǫgunum
```

```text
$ wurda --pack wurda-lexicon-gem-pro-2026.10.01-3.wpk --pack wurda-lexicon-non-2026.12.24-1.wpk write non/konungr-1
ᚴᚢᚾᚢᚴᛦ (non/konungr-1)   kunukR   reconstructed, no inscriptions checked yet
Variants
  Younger Futhark, long-branch                  ᚴᚢᚾᚢᚴᛦ   kunukR
  Younger Futhark, short-twig                   ᚴᚢᚿᚢᚴᛧ   kunukR
  Younger Futhark, staveless (Hälsinge runes)   ᚴᚢᚿᚢᚴᛦ   kunukR
```

## Open Time and Memory (Simulator)

Measured with `WurdaDemoTests.testMeasureOpenTimeAndMemory` (5 runs for median open time, Mach `task_vm_info.phys_footprint` delta) on **iPhone Duo (iOS 27.2 Simulator)** with signed `wurda-inscriptions-2026.12.20-1.wpk` loaded:

| Configuration | First open | Median open | Baseline footprint | After open | Delta |
| --- | --- | --- | --- | --- | --- |
| 1 lexicon pack (`gem-pro` 4,766,611 B) | 89.92 ms | 91.52 ms | 58.39 MiB | 62.94 MiB | +4.55 MiB |
| 2 lexicon packs (`gem-pro` + `non` preview 4,946,554 B) | 172.18 ms | 163.47 ms | 58.38 MiB | 67.64 MiB | +9.27 MiB |

## Demo App

`Example/WurdaDemo` provides a language picker (from `catalog().loadedLanguages`), search in both languages, an entry view showing dictionary sources, cross-language links (`non/ulfr-1` and `gem-pro/wulfaz-1`), inflection tables or missing-table reasons, and a runes view with all three Younger Futhark variants and the staveless font note. The name builder tab is Proto-Germanic only.

The unsigned Old Norse, Gothic and Old English preview packs are copied and opened **only in Debug builds**. Release builds exclude unsigned `.wpk` files in the `Copy Signed Packs` build phase and only call `Wurda(lexicon:inscriptions:verify: .signed)`.

## Licences and Attribution

- **Code** (`wurda` and `wurda-swift`): MPL-2.0.
- **Proto-Germanic lexicon pack** (`wurda-lexicon-gem-pro-2026.10.01-3.wpk`): CC BY-SA 4.0. Required attribution: `English Wiktionary contributors via kaikki.org (wiktextract; Tatu Ylonen, LREC 2022) and Wurda contributors, CC BY-SA 4.0`.
- **Old Norse preview pack** (`wurda-lexicon-non-2026.12.24-1.wpk`): CC BY-SA 4.0 (Wiktionary) and Public Domain text (Zoega 1910). Engine attribution: `English Wiktionary contributors via kaikki.org (wiktextract; Tatu Ylonen, LREC 2022), CC BY-SA 4.0; Geir T. Zoega, A Concise Dictionary of Old Icelandic (1910), public domain text; Wurda contributors`. Release mode with Zoega stays blocked until digital-text provenance is confirmed.
- **Gothic preview pack** (`wurda-lexicon-got-2026.12.25-1.wpk`): CC BY-SA 4.0 (Wiktionary). Verse numbers come from W. Streitberg, *Die gotische Bibel* (1919), in the edition of Project Wulfila, University of Antwerp. A release with verses stays blocked until the project agrees.
- **Old English preview pack** (`wurda-lexicon-ang-2026.12.25-1.wpk`): CC BY-SA 4.0 (Wiktionary) and public domain text (J. R. Clark Hall, *A Concise Anglo-Saxon Dictionary*, second edition, 1916, from Project Gutenberg no. 31543).
- **Inscriptions pack** (`wurda-inscriptions-2026.12.20-1.wpk`): ODbL-1.0 AND DbCL-1.0. Required attribution: `Based on the Scandinavian Runic-text Database, Uppsala University (ODbL), https://www.uu.se/institution/nordiska-sprak/forskning/projekt/samnordisk-runtextdatabas`.
- **Optional staveless font** (not bundled): BabelStone Runic Staveless, SIL OFL 1.1.

## Development

```sh
# Download signed data packs into Packs/ and Example/WurdaDemo/Resources/
./scripts/fetch-packs.sh

# Resolve Swift packages without hanging on Keychain prompts
swift package resolve --disable-keychain

# Check that Models.swift matches the pinned wurda schemas
node scripts/generate-models.mjs --check --schema-dir /path/to/wurda/schemas/cli

# Run tests against a local XCFramework (and optional local Old Norse preview pack)
WURDA_LOCAL_XCFRAMEWORK=1 \
WURDA_XCFRAMEWORK_PATH=LocalXCFramework/WurdaFFI.xcframework \
WURDA_OLD_NORSE_PACK=/path/to/wurda-lexicon-non-2026.12.24-1.wpk \
WURDA_REQUIRE_OLD_NORSE_PACK=1 \
WURDA_GOTHIC_FIXTURE_PACK=/path/to/fixture-got.wpk \
WURDA_OLD_ENGLISH_PACK=/path/to/wurda-lexicon-ang-2026.12.25-1.wpk \
CI=true \
swift test --disable-keychain
```

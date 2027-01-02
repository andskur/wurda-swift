# Wurda for Swift

Swift package wrapping the Wurda SDK for Proto-Germanic, Old Norse, Gothic, Old English, Old Frisian and their scripts via UniFFI and a binary XCFramework.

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
    .package(url: "https://github.com/wurdanet/wurda-swift", from: "0.12.0"),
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

| Pack | Language | Release tag | Size |
| --- | --- | --- | --- |
| `wurda-lexicon-gem-pro-2026.10.01-3.wpk` | Proto-Germanic (`gem-pro`) | `2026.10.01-3` (signed) | 4,766,611 B |
| `wurda-lexicon-non-2026.12.25-4.wpk` | Old Norse (`non`) | `non-2026.12.25-4` (signed) | 4,963,611 B |
| `wurda-lexicon-gmq-ogt-2026.12.25-4.wpk` | Old Gutnish (`gmq-ogt`), used beside Old Norse | `gmq-ogt-2026.12.25-4` (signed) | 256,212 B |
| `wurda-lexicon-got-2026.12.26-1.wpk` | Gothic (`got`) | `got-2026.12.26-1` (signed) | 1,875,885 B |
| `wurda-lexicon-ang-2026.12.26-1.wpk` | Old English (`ang`) | `ang-2026.12.26-1` (signed) | 6,926,116 B |
| `wurda-lexicon-ofs-2026.12.26-1.wpk` | Old Frisian (`ofs`) | `ofs-2026.12.26-1` (signed) | 919,190 B |
| `wurda-inscriptions-2026.12.20-1.wpk` | Elder Futhark inscriptions (Scandinavia) | `2026.12.20-1` (signed) | 213,032 B |
| `wurda-inscriptions-continental-2026.12.27-1.wpk` | Elder Futhark inscriptions (continental) | `2026.12.27-1` (signed) | 155,300 B |
| `wurda-inscriptions-viking-age-2026.12.25-4.wpk` | Viking Age Scandinavia inscriptions | `viking-age-2026.12.25-4` (signed) | 832,425 B |
| `wurda-inscriptions-medieval-2026.12.25-4.wpk` | Medieval Scandinavia and North Atlantic inscriptions | `medieval-2026.12.25-4` (signed) | 402,333 B |
| `wurda-inscriptions-gotland-medieval-2026.12.25-4.wpk` | Gotland medieval inscriptions | `gotland-medieval-2026.12.25-4` (signed) | 94,404 B |

The signed packs are listed in `packs.json` with their SHA-256 digests. The Old Norse pack uses format 2.4 and requires `wurda 0.8.0` or newer. When the Old Gutnish pack (`gmq-ogt`) is opened with the Old Norse pack, `EntryDetail.regional` holds the words from Gotland that belong to an Old Norse word, with their places in *Guta lag* and *Guta saga*, and Gutnish words have their own entries with `EntryDetail.textEvidence`. With the Viking Age and medieval Gotland inscriptions packs open as well, `RegionalEvidence.carvedOn` counts the Gotland inscriptions that carry the word and lists its carved spellings.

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

// Several inscriptions packs, as an array:
let withFinds = try Wurda(
    lexicons: [pgmcURL, oldNorseURL, oldGutnishURL],
    inscriptions: [vikingAgeURL, gotlandMedievalURL],
    verify: .developmentOnly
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

The first published Gothic pack has no verses, and its table forms are reconstructed. With a pack that has verses, a table form that occurs in the Gothic Bible is `attested` and has `ParadigmForm.inText`:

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

## Old Frisian

- Many meanings come from Karl von Richthofen's *Altfriesisches Wörterbuch* (1840) and are German. `GlossItem.lang` is `"de"` for them, so show the language next to the text.
- `EntryDetail.otherSpellings` lists further spellings of the headword.
- Runes use the pairing `ofs.anglo-frisian-futhorc`. They are a convention of Wurda, because Old Frisian is known from manuscripts in Latin letters.
- There are no verse rules: `alliterate`, `rhyme` and `metre` throw an error for `ofs`.

## Real Release Output Examples

Captured with the released `wurda 0.8.0` CLI (`v0.8.0`) and signed `wurda-lexicon-non-2026.12.25-4.wpk` (SHA-256 `0d7d8b9046f40b0cece7599d86fd523925d25d41cf927aea564eb183ca245a64`):

```text
$ wurda --lang non search wolf --limit 3
ulfr     non/ulfr-1     noun, masculine, a-stem    wolf   attested
vitnir   non/vitnir-1   noun, masculine, ja-stem   wolf   attested
vargr    non/vargr-1    noun, masculine, a-stem    wolf   attested
```

```text
$ wurda entry non/ulfr-1
ulfr (non/ulfr-1)  noun, masculine, a-stem  attested (English Wiktionary, Zoega (1910))
Runes: ᚢᛚᚠᛦ (ulfR)  reconstructed
1. wolf
2. wolf; ala e-m úlfa, to breed wolves for one, plan mischief (spyr ek þat frá, at Danir muni enn ala oss úlfa); fig. enemy.
Etymology: From Proto-Norse *ᚹᚢᛚᚠᚨᛉ (*wulfaʀ) (attested in compound names), from Proto-Germanic *wulfaz, from Proto-Indo-European *wĺ̥kʷos. Compare Old Saxon wulf, Old Frisian wolf, Old English ƿulf, wulf, Old High German wolf, Gothic 𐍅𐌿𐌻𐍆𐍃 (wulfs).
Links: gmq-pro: *ᚹᚢᛚᚠᚨᛉ, gem-pro: *wulfaz (gem-pro/wulfaz-1), ine-pro: *wĺ̥kʷos, osx: wulf, ofs: wolf, ang: ƿulf, goh: wolf, got: 𐍅𐌿𐌻𐍆𐍃
```

```text
$ wurda forms non/dagr-1
dagr, noun, masculine, a-stem (non/dagr-1)

            Sg ind.  Sg def.  Pl ind.  Pl def.
Nominative  dagr     dagrinn  dagar    dagarnir
Accusative  dag      daginn   daga     dagana
Genitive    dags     dagsins  daga     daganna
Dative      degi     deginum  dǫgum    dǫgunum
```

```text
$ wurda write non/konungr-1
ᚴᚢᚾᚢᚴᛦ (non/konungr-1)   kunukR   reconstructed, no inscriptions checked yet
Variants
  Younger Futhark, long-branch                  ᚴᚢᚾᚢᚴᛦ    kunukR
  Younger Futhark, short-twig                   ᚴᚢᚿᚢᚴᛧ    kunukR
  Younger Futhark, staveless (Hälsinge runes)   ᚴᚢᚿᚢᚴᛦ    kunukR
  Medieval runes                                ᚴᚮᚿᚢᚿᚵᚱ   konungr
```

Captured with the released `wurda 0.12.0` CLI (`v0.12.0`) and signed `wurda-lexicon-ofs-2026.12.26-1.wpk` (SHA-256 `aa63acb98e23f48e03b0079790e97d2e78a84a80123d6504c8b20d3757b49bb0`):

```text
$ wurda --lang ofs entry kening
kening (ofs/kening-1)  noun, masculine, a-stem  attested (English Wiktionary, Richthofen (1840))
Runes: ᚳᛖᚾᛁᛝ (ceniŋ)  reconstructed
1. king
2. German: könig
Also spelled: keneg, keneng, kenig, kinig, kining, konig, koning
Etymology: From Proto-West Germanic *kuning, from Proto-Germanic *kuningaz.
Links: gmw-pro: *kuning, gem-pro: *kuningaz (gem-pro/kuningaz-1)
Descendants: frr: köning, frr: kining, frr: Köning, stq: Kening, fy: kening
Sources: Wiktionary: kening (https://en.wiktionary.org/wiki/kening, dump 2026-10-01); Richthofen (1840), p. 870; Wiktionary: Reconstruction:Proto-West Germanic/kuning (https://en.wiktionary.org/wiki/Reconstruction:Proto-West_Germanic/kuning, dump 2026-10-01) (imported)
```

```text
$ wurda --lang ofs write kening
ᚳᛖᚾᛁᛝ   ceniŋ   reconstructed, no inscriptions checked yet

Trace
  k e n i n g   sounds from kening
  ffu.ng        n g -> ᛝ (ng is written with one rune (ing))
  ᚳ ᛖ ᚾ ᛁ ᛝ     letters

Alternative
  ᚳᛖᚾᛁᚾᚷ   cening   with ng two (ffu.ng-two)

Basis: Old Frisian in the Anglo-Saxon futhorc: This rendering is a convention of Wurda. Pairing ofs.anglo-frisian-futhorc, profiles 1.0.0.
```

## Open Time and Memory (Simulator)

Measured with `WurdaDemoTests.testMeasureOpenTimeAndMemory` (5 runs for median open time, Mach `task_vm_info.phys_footprint` delta) on **iPhone Duo (iOS 27.2 Simulator)** with signed `wurda-inscriptions-2026.12.20-1.wpk` loaded:

| Configuration | First open | Median open | Baseline footprint | After open | Delta |
| --- | --- | --- | --- | --- | --- |
| 1 lexicon pack (`gem-pro` 4,766,611 B) | 89.92 ms | 91.52 ms | 58.39 MiB | 62.94 MiB | +4.55 MiB |
| 2 lexicon packs (`gem-pro` + `non` preview 4,946,554 B) | 172.18 ms | 163.47 ms | 58.38 MiB | 67.64 MiB | +9.27 MiB |

## Demo App

`Example/WurdaDemo` provides a language picker (from `catalog().loadedLanguages`), search in both languages, an entry view showing dictionary sources, cross-language links (`non/ulfr-1` and `gem-pro/wulfaz-1`), inflection tables or missing-table reasons, and a runes view with all three Younger Futhark variants and the staveless font note. The name builder tab is Proto-Germanic only.

The signed Gothic, Old English and Old Frisian packs are verified like the other lexicon packs. Release builds exclude unsigned `.wpk` files in the `Copy Signed Packs` build phase and only call `Wurda(lexicon:inscriptions:verify: .signed)`.

### Inscription photos

`InscriptionPhotos` reads the photo collection built in `wurda-inscriptions` (a folder with `photos.json` and WebP files). It is a separate download; this package does not contain it.

```swift
let photos = try InscriptionPhotos(folder: photosFolder)
for photo in photos.photos(for: "dr-207") {
    print(photo.credit, photo.sourceURL, photos.fileURL(for: photo) as Any)
}
```

Some pictures from Wikimedia Commons are not in the folder. For these `fileURL(for:)` is `nil`, and `photo.remoteURL` is the address to load them from.

Every picture has its own licence. Show `credit` next to it, with links to `licenceURL` and `sourceURL`.

## Licences and Attribution

- **Code** (`wurda` and `wurda-swift`): MPL-2.0.
- **Proto-Germanic lexicon pack** (`wurda-lexicon-gem-pro-2026.10.01-3.wpk`): CC BY-SA 4.0. Required attribution: `English Wiktionary contributors via kaikki.org (wiktextract; Tatu Ylonen, LREC 2022) and Wurda contributors, CC BY-SA 4.0`.
- **Old Gutnish pack** (`wurda-lexicon-gmq-ogt-2026.12.25-4.wpk`): Public Domain text (Hugo Pipping, *Guta lag och Guta saga jämte ordbok*, 1905-1907) with English meanings by Wurda contributors, CC BY-SA 4.0.
- **Old Norse pack** (`wurda-lexicon-non-2026.12.25-4.wpk`): CC BY-SA 4.0 (Wiktionary) and Geir T. Zoëga, *A Concise Dictionary of Old Icelandic* (Oxford: Clarendon Press, 1910, public domain book; scans by Sean Crist for the Germanic Lexicon Project; digital text via Northvegr, Tim Stridmann, and npm package `old-icelandic-zoega` 1.2.5; no licence is stated for the digital text).
- **Inscriptions packs** (`2026.12.20-1`, `2026.12.27-1`, `viking-age-2026.12.25-4`, `medieval-2026.12.25-4`, `gotland-medieval-2026.12.25-4`): ODbL-1.0 AND DbCL-1.0. Required attribution: `Based on the Scandinavian Runic-text Database, Uppsala University (ODbL), https://www.uu.se/institution/nordiska-sprak/forskning/projekt/samnordisk-runtextdatabas`.
- **Gothic lexicon pack** (`wurda-lexicon-got-2026.12.26-1.wpk`): CC BY-SA 4.0 (English Wiktionary contributors via kaikki.org, wiktextract; Tatu Ylonen, LREC 2022; and Wurda contributors). No Bible verses are included in this release.
- **Old English lexicon pack** (`wurda-lexicon-ang-2026.12.26-1.wpk`): CC BY-SA 4.0 (Wiktionary) and public domain text (J. R. Clark Hall, *A Concise Anglo-Saxon Dictionary*, second edition, 1916, from Project Gutenberg no. 31543).
- **Old Frisian lexicon pack** (`wurda-lexicon-ofs-2026.12.26-1.wpk`): CC BY-SA 4.0 (Wiktionary) and public domain text (Karl von Richthofen, *Altfriesisches Wörterbuch*, 1840).
- **Optional staveless font** (not bundled): BabelStone Runic Staveless, SIL OFL 1.1.

## Development

```sh
# Download signed data packs into Packs/ and Example/WurdaDemo/Resources/
./scripts/fetch-packs.sh

# Resolve Swift packages without hanging on Keychain prompts
swift package resolve --disable-keychain

# Check that Models.swift matches the pinned wurda schemas
node scripts/generate-models.mjs --check --schema-dir /path/to/wurda/schemas/cli

# Run tests against all eleven signed packs (fail if any pack is missing)
WURDA_REQUIRE_ALL_PACKS=1 \
CI=true \
swift test --disable-keychain
```

# Wurda for Swift

Swift package wrapping the Wurda Proto-Germanic and runic SDK via UniFFI and a binary XCFramework.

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
    .package(url: "https://github.com/andskur/wurda-swift", from: "0.4.1"),
]
```

For local development against a freshly built XCFramework from `wurda/swift/scripts/build-xcframework.sh`:

```sh
WURDA_LOCAL_XCFRAMEWORK=1 WURDA_XCFRAMEWORK_PATH=/path/to/WurdaFFI.xcframework swift test
```

## Data Packs and Verification

This package ships **no data**. Every app supplies its own signed `.wpk` pack files and matching `.minisig` signature files.

### Bundling packs in an app

1. Add the signed `.wpk` and `.wpk.minisig` files to your app target's resources (never commit packs to this repository).
2. Open them with `Wurda(lexicon:inscriptions:verify:)`, which defaults to `.signed` and verifies each sibling `.minisig` against the built-in Ed25519 release public key (`92C302CDDA0F3753`) before opening the pack with hash checks enabled:

```swift
import Foundation
import Wurda

guard let lexiconURL = Bundle.main.url(forResource: "wurda-lexicon-gem-pro-2026.10.01-3", withExtension: "wpk") else {
    fatalError("Missing lexicon pack")
}
let inscriptionsURL = Bundle.main.url(forResource: "wurda-inscriptions-2026.12.20-1", withExtension: "wpk")

let wurda = try Wurda(lexicon: lexiconURL, inscriptions: inscriptionsURL)
let hits = try wurda.search(SearchRequest(query: "wolf", limit: 3))
let runes = try wurda.write(WriteRequest(textOrId: "wulfaz"))
```

A missing or invalid signature throws `WurdaError` with `code == .signature`. Passing `verify: .developmentOnly` lets an unsigned pack open with a warning printed to stderr.

### Downloading packs at runtime

Store downloaded packs and their `.minisig` files in `Application Support/wurda/` (from `FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)`). Verify them with `Wurda.verifyRelease(manifest:manifestSig:pack:packSig:)` or `Wurda.verifyPack(_:signature:)` before moving them into place.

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
- **Lexicon pack** (`wurda-lexicon-gem-pro-2026.10.01-3.wpk`): CC BY-SA 4.0. Required attribution: `English Wiktionary contributors via kaikki.org (wiktextract; Tatu Ylonen, LREC 2022) and Wurda contributors, CC BY-SA 4.0`.
- **Inscriptions pack** (`wurda-inscriptions-2026.12.20-1.wpk`): ODbL-1.0 AND DbCL-1.0. Required attribution: `Based on the Scandinavian Runic-text Database, Uppsala University (ODbL), https://www.uu.se/institution/nordiska-sprak/forskning/projekt/samnordisk-runtextdatabas`.

## Development

```sh
# Download signed data packs into Packs/ and Example/WurdaDemo/Resources/
./scripts/fetch-packs.sh

# Check that Models.swift matches the pinned wurda schemas
node scripts/generate-models.mjs --check --schema-dir /path/to/wurda/schemas/cli

# Run tests against a local XCFramework
WURDA_LOCAL_XCFRAMEWORK=1 WURDA_XCFRAMEWORK_PATH=/path/to/WurdaFFI.xcframework swift test
```

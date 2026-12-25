import Foundation
import XCTest
@testable import Wurda

final class InscriptionPhotosTests: XCTestCase {
    private func collection(formatVersion: Int = 1, file: String = "dr-207-1.webp") throws -> InscriptionPhotos {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("wurda-photos-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        let json = """
        {
          "format_version": \(formatVersion),
          "version": "2026.12.25-1",
          "counts": {"photos": 1, "inscriptions_with_photos": 1, "links": 1},
          "inscriptions": {
            "dr-207": {
              "signum": "DR 207",
              "photos": [{
                "file": "\(file)", "width": 1200, "height": 800, "bytes": 1, "sha256": "00",
                "kind": "photo", "caption": null, "creator": "A. Photographer",
                "institution": "Nationalmuseet", "licence": "CC BY-SA 4.0",
                "licence_url": "https://creativecommons.org/licenses/by-sa/4.0/",
                "source_name": "National Museum of Denmark (Nationalmuseet)",
                "source_url": "https://samlinger.natmus.dk/do/asset/4148",
                "changes": "resized", "also_shows": []
              }, {
                "file": null, "width": 960, "height": 640, "bytes": 0, "sha256": null,
                "remote_url": "https://upload.wikimedia.org/wikipedia/commons/a/ab/Comb.jpg",
                "kind": "photo", "caption": null, "creator": "B. Photographer",
                "institution": null, "licence": "CC0 1.0",
                "licence_url": "https://creativecommons.org/publicdomain/zero/1.0/",
                "source_name": "Wikimedia Commons",
                "source_url": "https://commons.wikimedia.org/wiki/File:Comb.jpg",
                "changes": "unchanged", "also_shows": []
              }],
              "link": null
            },
            "sg-1": {
              "signum": "SG-1",
              "photos": [],
              "link": {"label": "RuneS", "url": "https://www.runesdb.de/en/find/1"}
            }
          }
        }
        """
        try Data(json.utf8).write(to: folder.appendingPathComponent("photos.json"))
        return try InscriptionPhotos(folder: folder)
    }

    func testPhotoCarriesItsCredit() throws {
        let photos = try collection()
        let photo = try XCTUnwrap(photos.photos(for: "dr-207").first)
        XCTAssertEqual(photos.version, "2026.12.25-1")
        XCTAssertEqual(photo.credit, "Photo: A. Photographer, Nationalmuseet. CC BY-SA 4.0, resized.")
        XCTAssertEqual(photo.sourceURL.absoluteString, "https://samlinger.natmus.dk/do/asset/4148")
        XCTAssertEqual(photos.fileURL(for: photo)?.lastPathComponent, "dr-207-1.webp")
    }

    func testPictureOnWikimediaHasNoFile() throws {
        let photos = try collection()
        let all = photos.photos(for: "dr-207")
        XCTAssertNil(all[0].remoteURL)
        let remote = try XCTUnwrap(all.last)
        XCTAssertNil(photos.fileURL(for: remote))
        XCTAssertEqual(remote.remoteURL?.host, "upload.wikimedia.org")
    }

    func testLinkWhenThereIsNoOpenPhoto() throws {
        let photos = try collection()
        XCTAssertEqual(photos.photos(for: "sg-1"), [])
        XCTAssertEqual(photos.link(for: "sg-1")?.label, "RuneS")
        XCTAssertNil(photos.link(for: "dr-207"))
        XCTAssertEqual(photos.photos(for: "unknown"), [])
    }

    func testFileOutsideTheFolderIsRefused() throws {
        let photos = try collection(file: "../secret.webp")
        let photo = try XCTUnwrap(photos.photos(for: "dr-207").first)
        XCTAssertNil(photos.fileURL(for: photo))
    }

    func testNewerFormatIsRefused() {
        XCTAssertThrowsError(try collection(formatVersion: 2)) { error in
            XCTAssertEqual(error as? InscriptionPhotos.LoadError, .unsupportedFormat(2))
        }
    }
}

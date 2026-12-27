import Foundation

/// One openly licensed picture of an inscription, with the credit its licence asks for.
public struct InscriptionPhoto: Decodable, Sendable, Equatable {
    public enum Kind: String, Decodable, Sendable {
        case photo
        case drawing
        /// A photo of a modern copy, for example of the lost Gallehus horn.
        case copy
    }

    /// File name inside the photo collection, for example `dr-207-1.webp`,
    /// or `nil` when the collection only points to `remoteURL`.
    public let file: String?
    /// Address on Wikimedia's servers of a picture that the collection does not
    /// contain. Loading it needs a connection and shows Wikimedia the user's IP address.
    public let remoteURL: URL?
    public let width: Int
    public let height: Int
    public let kind: Kind
    /// Title given by the source, in the language of the source.
    public let caption: String?
    public let creator: String?
    public let institution: String?
    public let licence: String
    public let licenceURL: URL
    public let sourceName: String
    public let sourceURL: URL
    /// What was changed compared with the source, for example "resized".
    public let changes: String
    /// Other signa that the source says are in the same picture.
    public let alsoShows: [String]

    private enum CodingKeys: String, CodingKey {
        case file, width, height, kind, caption, creator, institution, licence, changes
        case remoteURL = "remote_url"
        case licenceURL = "licence_url"
        case sourceName = "source_name"
        case sourceURL = "source_url"
        case alsoShows = "also_shows"
    }

    /// Credit line to show next to the picture, together with links to
    /// `licenceURL` and `sourceURL`.
    public var credit: String {
        let label = kind == .drawing ? "Drawing" : "Photo"
        let names = [creator, institution].compactMap { $0 }.joined(separator: ", ")
        return "\(label): \(names.isEmpty ? sourceName : names). \(licence), \(changes)."
    }
}

/// A page elsewhere that shows pictures which are not openly licensed.
public struct InscriptionPhotoLink: Decodable, Sendable, Equatable {
    public let label: String
    public let url: URL
}

/// The inscription photo collection: a folder with `photos.json` and WebP files.
///
/// The collection is a separate, optional download. The package does not
/// contain it and does not download it.
public struct InscriptionPhotos: Sendable {
    public enum LoadError: Error, Equatable {
        case unsupportedFormat(Int)
    }

    private struct Entry: Decodable, Sendable {
        let photos: [InscriptionPhoto]
        let link: InscriptionPhotoLink?
    }

    private struct Format: Decodable {
        let formatVersion: Int

        enum CodingKeys: String, CodingKey {
            case formatVersion = "format_version"
        }
    }

    private struct Index: Decodable {
        let version: String
        let inscriptions: [String: Entry]
    }

    /// Version of the collection, for example `2026.12.25-1`.
    public let version: String
    /// Folder that holds `photos.json` and the pictures.
    public let folder: URL
    private let entries: [String: Entry]

    /// Reads `photos.json` in `folder`.
    public init(folder: URL) throws {
        let data = try Data(contentsOf: folder.appendingPathComponent("photos.json"))
        let format = try JSONDecoder().decode(Format.self, from: data).formatVersion
        guard format == 1 else { throw LoadError.unsupportedFormat(format) }
        let index = try JSONDecoder().decode(Index.self, from: data)
        self.version = index.version
        self.folder = folder
        self.entries = index.inscriptions
    }

    /// Photos of an inscription, best first. `id` is the stable ID, for example `dr-207`.
    public func photos(for id: String) -> [InscriptionPhoto] {
        entries[id]?.photos ?? []
    }

    /// Where to find pictures of an inscription that has no openly licensed photo.
    public func link(for id: String) -> InscriptionPhotoLink? {
        entries[id]?.link
    }

    /// Location of the picture file. It is `nil` when the index names a file
    /// outside the folder, or when the picture is only at `remoteURL`.
    public func fileURL(for photo: InscriptionPhoto) -> URL? {
        guard let file = photo.file, !file.contains("/"), !file.hasPrefix(".") else { return nil }
        return folder.appendingPathComponent(file)
    }
}

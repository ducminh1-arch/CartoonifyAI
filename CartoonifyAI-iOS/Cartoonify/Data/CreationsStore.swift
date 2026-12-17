import Foundation
import UIKit

public struct CreationItem: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let resultFileName: String
    public let originalFileName: String
    public let styleId: String
    public let backgroundTemplate: String
    public let createdAt: Date

    public init(
        id: String,
        resultFileName: String,
        originalFileName: String,
        styleId: String,
        backgroundTemplate: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.resultFileName = resultFileName
        self.originalFileName = originalFileName
        self.styleId = styleId
        self.backgroundTemplate = backgroundTemplate
        self.createdAt = createdAt
    }
}

public final class CreationsStore {
    public let directoryURL: URL
    private let indexURL: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(directoryURL: URL? = nil, fileManager: FileManager = .default) {
        self.fileManager = fileManager
        if let directoryURL {
            self.directoryURL = directoryURL
        } else {
            let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
                ?? fileManager.temporaryDirectory
            self.directoryURL = appSupport.appendingPathComponent("CartoonifyCreations", isDirectory: true)
        }
        self.indexURL = self.directoryURL.appendingPathComponent("creations.json")

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec

        try? fileManager.createDirectory(at: self.directoryURL, withIntermediateDirectories: true)
    }

    public func loadAll() -> [CreationItem] {
        guard fileManager.fileExists(atPath: indexURL.path),
              let data = try? Data(contentsOf: indexURL),
              let items = try? decoder.decode([CreationItem].self, from: data) else {
            return []
        }
        return items
    }

    @discardableResult
    public func saveCreation(
        resultImage: UIImage,
        originalImage: UIImage,
        styleId: String,
        backgroundTemplate: String
    ) throws -> CreationItem {
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)

        let id = "creation_\(Int(Date().timeIntervalSince1970 * 1000))_\(UUID().uuidString.prefix(6))"
        let resultName = "\(id)_result.jpg"
        let origName = "\(id)_orig.jpg"

        let resultURL = directoryURL.appendingPathComponent(resultName)
        let origURL = directoryURL.appendingPathComponent(origName)

        guard let resultData = resultImage.jpegData(compressionQuality: 0.92) ?? resultImage.pngData() else {
            throw NSError(domain: "CreationsStore", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode result image"])
        }
        guard let origData = originalImage.jpegData(compressionQuality: 0.92) ?? originalImage.pngData() else {
            throw NSError(domain: "CreationsStore", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to encode original image"])
        }

        try resultData.write(to: resultURL, options: .atomic)
        try origData.write(to: origURL, options: .atomic)

        let item = CreationItem(
            id: id,
            resultFileName: resultName,
            originalFileName: origName,
            styleId: styleId,
            backgroundTemplate: backgroundTemplate,
            createdAt: Date()
        )

        var updated = loadAll()
        updated.insert(item, at: 0)
        try writeIndex(updated)
        return item
    }

    @discardableResult
    public func deleteCreation(id: String) throws -> [CreationItem] {
        let existing = loadAll()
        if let target = existing.first(where: { $0.id == id }) {
            try? fileManager.removeItem(at: resultFileURL(for: target))
            try? fileManager.removeItem(at: originalFileURL(for: target))
        }
        let updated = existing.filter { $0.id != id }
        try writeIndex(updated)
        return updated
    }

    @discardableResult
    public func clearAll() throws -> [CreationItem] {
        let existing = loadAll()
        for item in existing {
            try? fileManager.removeItem(at: resultFileURL(for: item))
            try? fileManager.removeItem(at: originalFileURL(for: item))
        }
        try writeIndex([])
        return []
    }

    public func totalDiskUsageBytes() -> UInt64 {
        guard let contents = try? fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: [.fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }
        var total: UInt64 = 0
        for fileURL in contents {
            if let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
               let fileSize = values.fileSize {
                total += UInt64(max(0, fileSize))
            }
        }
        return total
    }

    public func resultFileURL(for item: CreationItem) -> URL {
        directoryURL.appendingPathComponent(item.resultFileName)
    }

    public func originalFileURL(for item: CreationItem) -> URL {
        directoryURL.appendingPathComponent(item.originalFileName)
    }

    public func loadResultImage(for item: CreationItem) -> UIImage? {
        UIImage(contentsOfFile: resultFileURL(for: item).path)
    }

    public func loadOriginalImage(for item: CreationItem) -> UIImage? {
        UIImage(contentsOfFile: originalFileURL(for: item).path)
    }

    private func writeIndex(_ items: [CreationItem]) throws {
        let data = try encoder.encode(items)
        try data.write(to: indexURL, options: .atomic)
    }
}

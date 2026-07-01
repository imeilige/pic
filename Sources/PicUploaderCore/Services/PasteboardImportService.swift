import AppKit
import Foundation

public struct PasteboardImportResult: Equatable, Sendable {
    public let fileURLs: [URL]
    public let temporaryFileURLs: [URL]

    public init(fileURLs: [URL], temporaryFileURLs: [URL] = []) {
        self.fileURLs = fileURLs
        self.temporaryFileURLs = temporaryFileURLs
    }

    public var isEmpty: Bool {
        fileURLs.isEmpty
    }
}

public struct PasteboardImportService: Sendable {
    private let temporaryDirectory: URL
    private let dateProvider: @Sendable () -> Date
    private let idProvider: @Sendable () -> String

    public init(
        temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        dateProvider: @escaping @Sendable () -> Date = { Date() },
        idProvider: @escaping @Sendable () -> String = { UUID().uuidString.lowercased() }
    ) {
        self.temporaryDirectory = temporaryDirectory
        self.dateProvider = dateProvider
        self.idProvider = idProvider
    }

    @MainActor
    public func importUploadableItems(from pasteboard: NSPasteboard = .general) throws -> PasteboardImportResult {
        let fileURLs = readFileURLs(from: pasteboard)
        if !fileURLs.isEmpty {
            return PasteboardImportResult(fileURLs: fileURLs)
        }
        guard let imageData = readImagePNGData(from: pasteboard) else {
            return PasteboardImportResult(fileURLs: [])
        }
        let tempURL = try writeTemporaryPNG(imageData)
        return PasteboardImportResult(fileURLs: [tempURL], temporaryFileURLs: [tempURL])
    }

    @MainActor
    private func readFileURLs(from pasteboard: NSPasteboard) -> [URL] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        let objects = pasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL]
        return objects?.filter(\.isFileURL) ?? []
    }

    @MainActor
    private func readImagePNGData(from pasteboard: NSPasteboard) -> Data? {
        if let data = pasteboard.data(forType: .png) {
            return data
        }
        if let data = pasteboard.data(forType: .tiff), let image = NSImage(data: data) {
            return image.pngData
        }
        if let image = NSImage(pasteboard: pasteboard) {
            return image.pngData
        }
        return nil
    }

    private func writeTemporaryPNG(_ data: Data) throws -> URL {
        let timestamp = Int(dateProvider().timeIntervalSince1970)
        let fileName = "pasted-\(timestamp)-\(idProvider()).png"
        let url = temporaryDirectory.appendingPathComponent(fileName)
        try data.write(to: url, options: .atomic)
        return url
    }
}

private extension NSImage {
    var pngData: Data? {
        guard let tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffRepresentation) else {
            return nil
        }
        return bitmap.representation(using: .png, properties: [:])
    }
}

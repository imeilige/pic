import AppKit
import XCTest
@testable import PicUploaderCore

final class PasteboardImportServiceTests: XCTestCase {
    @MainActor
    func testImportsFileURLsFromPasteboard() throws {
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("PicUploaderTests.fileURLs.\(UUID().uuidString)"))
        pasteboard.clearContents()
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("pic-uploader-test-\(UUID().uuidString).txt")
        try "test".write(to: fileURL, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: fileURL) }

        XCTAssertTrue(pasteboard.writeObjects([fileURL as NSURL]))

        let result = try PasteboardImportService().importUploadableItems(from: pasteboard)

        XCTAssertEqual(result.fileURLs, [fileURL])
        XCTAssertTrue(result.temporaryFileURLs.isEmpty)
    }

    @MainActor
    func testImportsImageDataAsTemporaryPNG() throws {
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("PicUploaderTests.image.\(UUID().uuidString)"))
        pasteboard.clearContents()
        let image = NSImage(size: NSSize(width: 2, height: 2))
        image.lockFocus()
        NSColor.red.setFill()
        NSRect(x: 0, y: 0, width: 2, height: 2).fill()
        image.unlockFocus()
        let pngData = try XCTUnwrap(image.testPNGData)
        pasteboard.setData(pngData, forType: .png)

        let service = PasteboardImportService(
            dateProvider: { Date(timeIntervalSince1970: 1_800_000_000) },
            idProvider: { "fixed-id" }
        )
        let result = try service.importUploadableItems(from: pasteboard)
        defer { result.temporaryFileURLs.forEach { try? FileManager.default.removeItem(at: $0) } }

        XCTAssertEqual(result.fileURLs.count, 1)
        XCTAssertEqual(result.temporaryFileURLs, result.fileURLs)
        XCTAssertEqual(result.fileURLs[0].pathExtension, "png")
        XCTAssertTrue(FileManager.default.fileExists(atPath: result.fileURLs[0].path))
    }

    @MainActor
    func testTextOnlyPasteboardReturnsEmptyResult() throws {
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("PicUploaderTests.text.\(UUID().uuidString)"))
        pasteboard.clearContents()
        pasteboard.setString("hello", forType: .string)

        let result = try PasteboardImportService().importUploadableItems(from: pasteboard)

        XCTAssertTrue(result.isEmpty)
        XCTAssertTrue(result.temporaryFileURLs.isEmpty)
    }
}

private extension NSImage {
    var testPNGData: Data? {
        guard let tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffRepresentation) else {
            return nil
        }
        return bitmap.representation(using: .png, properties: [:])
    }
}

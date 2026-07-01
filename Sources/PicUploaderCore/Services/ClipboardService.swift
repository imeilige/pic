import AppKit
import Foundation

public struct ClipboardService: Sendable {
    public init() {}

    @MainActor
    public func copyURLs(_ urls: [String]) {
        guard !urls.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(urls.joined(separator: "\n"), forType: .string)
    }
}

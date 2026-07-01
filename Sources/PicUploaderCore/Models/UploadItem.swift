import Foundation

public enum UploadItemStatus: Equatable, Sendable {
    case pending
    case uploading
    case succeeded(String)
    case failed(String)
}

public struct UploadItem: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let fileURL: URL
    public var status: UploadItemStatus

    public init(id: UUID = UUID(), fileURL: URL, status: UploadItemStatus = .pending) {
        self.id = id
        self.fileURL = fileURL
        self.status = status
    }
}

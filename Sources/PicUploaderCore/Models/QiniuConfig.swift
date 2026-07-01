import Foundation

public struct QiniuConfig: Codable, Equatable, Sendable {
    public var accessKey: String
    public var bucket: String
    public var uploadHost: String
    public var cdnBaseURL: String
    public var objectPrefix: String

    public init(
        accessKey: String = "",
        bucket: String = "",
        uploadHost: String = "https://up.qiniup.com",
        cdnBaseURL: String = "",
        objectPrefix: String = ""
    ) {
        self.accessKey = accessKey
        self.bucket = bucket
        self.uploadHost = uploadHost
        self.cdnBaseURL = cdnBaseURL
        self.objectPrefix = objectPrefix
    }

    public var normalized: QiniuConfig {
        QiniuConfig(
            accessKey: accessKey.trimmingCharacters(in: .whitespacesAndNewlines),
            bucket: bucket.trimmingCharacters(in: .whitespacesAndNewlines),
            uploadHost: Self.normalizedBaseURL(uploadHost),
            cdnBaseURL: Self.normalizedBaseURL(cdnBaseURL),
            objectPrefix: Self.normalizedPrefix(objectPrefix)
        )
    }

    public var isCompleteWithoutSecret: Bool {
        let config = normalized
        return !config.accessKey.isEmpty
            && !config.bucket.isEmpty
            && URL(string: config.uploadHost)?.scheme != nil
            && URL(string: config.cdnBaseURL)?.scheme != nil
    }

    private static func normalizedBaseURL(_ value: String) -> String {
        var result = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !result.isEmpty else { return result }
        if !result.lowercased().hasPrefix("http://") && !result.lowercased().hasPrefix("https://") {
            result = "https://" + result
        }
        while result.hasSuffix("/") {
            result.removeLast()
        }
        return result
    }

    private static func normalizedPrefix(_ value: String) -> String {
        var result = value.trimmingCharacters(in: .whitespacesAndNewlines)
        while result.hasPrefix("/") {
            result.removeFirst()
        }
        while result.hasSuffix("/") {
            result.removeLast()
        }
        return result
    }
}

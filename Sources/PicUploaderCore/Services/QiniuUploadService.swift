import Foundation

public struct QiniuUploadResult: Equatable, Sendable {
    public let objectKey: String
    public let cdnURL: String
    public let hash: String?
}

public final class QiniuUploadService: Sendable {
    private let session: URLSession
    private let signer: QiniuTokenSigner
    private let objectKeyGenerator: ObjectKeyGenerator

    public init(
        session: URLSession = .shared,
        signer: QiniuTokenSigner = QiniuTokenSigner(),
        objectKeyGenerator: ObjectKeyGenerator = ObjectKeyGenerator()
    ) {
        self.session = session
        self.signer = signer
        self.objectKeyGenerator = objectKeyGenerator
    }

    public func upload(fileURL: URL, config: QiniuConfig, secretKey: String) async throws -> QiniuUploadResult {
        let normalized = config.normalized
        guard !normalized.accessKey.isEmpty else { throw UploadError.missingConfigField("Access Key") }
        guard !normalized.bucket.isEmpty else { throw UploadError.missingConfigField("Bucket") }
        guard !secretKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw UploadError.missingSecretKey }
        guard let uploadURL = URL(string: normalized.uploadHost) else { throw UploadError.invalidUploadHost }
        guard URL(string: normalized.cdnBaseURL) != nil else { throw UploadError.invalidCDNBaseURL }

        let objectKey = objectKeyGenerator.makeObjectKey(for: fileURL, prefix: normalized.objectPrefix)
        let token = try signer.makeUploadToken(
            accessKey: normalized.accessKey,
            secretKey: secretKey,
            bucket: normalized.bucket,
            objectKey: objectKey
        )
        let fileData: Data
        do {
            fileData = try Data(contentsOf: fileURL)
        } catch {
            throw UploadError.cannotReadFile(fileURL.lastPathComponent)
        }

        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: uploadURL)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = makeMultipartBody(
            boundary: boundary,
            token: token,
            objectKey: objectKey,
            fileName: fileURL.lastPathComponent,
            fileData: fileData
        )

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw UploadError.invalidResponse }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw UploadError.qiniuRejected(statusCode: httpResponse.statusCode, message: parseErrorMessage(from: data))
        }

        let decoded = try? JSONDecoder().decode(QiniuResponse.self, from: data)
        return QiniuUploadResult(
            objectKey: decoded?.key ?? objectKey,
            cdnURL: Self.makeCDNURL(baseURL: normalized.cdnBaseURL, objectKey: decoded?.key ?? objectKey),
            hash: decoded?.hash
        )
    }

    public static func makeCDNURL(baseURL: String, objectKey: String) -> String {
        let normalizedBase = QiniuConfig(accessKey: "", bucket: "", uploadHost: "", cdnBaseURL: baseURL).normalized.cdnBaseURL
        let encodedPath = objectKey
            .split(separator: "/", omittingEmptySubsequences: false)
            .map { segment in
                String(segment).addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? String(segment)
            }
            .joined(separator: "/")
        return "\(normalizedBase)/\(encodedPath)"
    }

    private func makeMultipartBody(
        boundary: String,
        token: String,
        objectKey: String,
        fileName: String,
        fileData: Data
    ) -> Data {
        var data = Data()
        appendField(name: "token", value: token, boundary: boundary, to: &data)
        appendField(name: "key", value: objectKey, boundary: boundary, to: &data)
        data.appendString("--\(boundary)\r\n")
        data.appendString("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n")
        data.appendString("Content-Type: application/octet-stream\r\n\r\n")
        data.append(fileData)
        data.appendString("\r\n")
        data.appendString("--\(boundary)--\r\n")
        return data
    }

    private func appendField(name: String, value: String, boundary: String, to data: inout Data) {
        data.appendString("--\(boundary)\r\n")
        data.appendString("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n")
        data.appendString("\(value)\r\n")
    }

    private func parseErrorMessage(from data: Data) -> String {
        if let decoded = try? JSONDecoder().decode(QiniuErrorResponse.self, from: data) {
            return decoded.error
        }
        return String(data: data, encoding: .utf8) ?? ""
    }
}

private struct QiniuResponse: Decodable {
    let key: String?
    let hash: String?
}

private struct QiniuErrorResponse: Decodable {
    let error: String
}

private extension Data {
    mutating func appendString(_ string: String) {
        append(Data(string.utf8))
    }
}

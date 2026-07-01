import CryptoKit
import Foundation

public struct QiniuTokenSigner: Sendable {
    public init() {}

    public func makeUploadToken(
        accessKey: String,
        secretKey: String,
        bucket: String,
        objectKey: String,
        deadline: Date = Date().addingTimeInterval(3600)
    ) throws -> String {
        let policy = PutPolicy(
            scope: "\(bucket):\(objectKey)",
            deadline: Int(deadline.timeIntervalSince1970)
        )
        let policyData = try JSONEncoder().encode(policy)
        let encodedPolicy = Base64URL.encode(policyData)
        let signature = HMAC<Insecure.SHA1>.authenticationCode(
            for: Data(encodedPolicy.utf8),
            using: SymmetricKey(data: Data(secretKey.utf8))
        )
        let encodedSignature = Base64URL.encode(Data(signature))
        return "\(accessKey):\(encodedSignature):\(encodedPolicy)"
    }
}

private struct PutPolicy: Encodable {
    let scope: String
    let deadline: Int
}

import Foundation

public enum UploadError: LocalizedError, Equatable {
    case missingConfigField(String)
    case missingSecretKey
    case invalidUploadHost
    case invalidCDNBaseURL
    case cannotReadFile(String)
    case tokenSigningFailed
    case qiniuRejected(statusCode: Int, message: String)
    case invalidResponse

    public var errorDescription: String? {
        switch self {
        case .missingConfigField(let field):
            "缺少配置：\(field)"
        case .missingSecretKey:
            "缺少 Secret Key"
        case .invalidUploadHost:
            "上传节点地址无效"
        case .invalidCDNBaseURL:
            "CDN 域名无效"
        case .cannotReadFile(let name):
            "无法读取文件：\(name)"
        case .tokenSigningFailed:
            "生成上传凭证失败"
        case .qiniuRejected(_, let message):
            message.isEmpty ? "七牛云拒绝了上传" : message
        case .invalidResponse:
            "上传响应无效"
        }
    }
}

import Foundation
import ServiceManagement

struct LaunchAtLoginService {
    var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    var statusText: String {
        switch SMAppService.mainApp.status {
        case .enabled:
            return "已开启登录时自动启动"
        case .notRegistered:
            return "未开启登录时自动启动"
        case .requiresApproval:
            return "需要在系统设置中允许登录项"
        case .notFound:
            return "请从 PicUploader.app 运行后再设置"
        @unknown default:
            return "登录项状态未知"
        }
    }

    func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}

import PicUploaderCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject var configStore: ConfigStore
    let keychainStore: KeychainStore

    @State private var accessKey = ""
    @State private var bucket = ""
    @State private var uploadHost = ""
    @State private var cdnBaseURL = ""
    @State private var objectPrefix = ""
    @State private var secretKey = ""
    @State private var message = ""
    @State private var launchAtLogin = false
    @State private var launchAtLoginMessage = ""

    private let launchAtLoginService = LaunchAtLoginService()

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("七牛云设置")
                .font(.title3.bold())

            Form {
                TextField("Access Key", text: $accessKey)
                SecureField(secretPlaceholder, text: $secretKey)
                TextField("Bucket", text: $bucket)
                TextField("上传节点", text: $uploadHost)
                TextField("CDN 域名", text: $cdnBaseURL)
                TextField("对象路径前缀（可选）", text: $objectPrefix)
            }
            .formStyle(.grouped)

            Toggle("登录时自动启动", isOn: $launchAtLogin)
                .onChange(of: launchAtLogin) { newValue in
                    setLaunchAtLogin(newValue)
                }

            if !launchAtLoginMessage.isEmpty {
                Text(launchAtLoginMessage)
                    .font(.caption)
                    .foregroundStyle(launchAtLoginMessage.contains("失败") ? .red : .secondary)
            }

            if !message.isEmpty {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(message.contains("失败") ? .red : .secondary)
            }

            HStack {
                Button("清除 Secret Key", action: clearSecret)
                Spacer()
                Button("保存", action: save)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(22)
        .frame(width: 520, height: 480)
        .onAppear(perform: load)
    }

    private var secretPlaceholder: String {
        keychainStore.readSecret() == nil ? "Secret Key" : "Secret Key 已保存，留空则不修改"
    }

    private func load() {
        let config = configStore.config
        accessKey = config.accessKey
        bucket = config.bucket
        uploadHost = config.uploadHost
        cdnBaseURL = config.cdnBaseURL
        objectPrefix = config.objectPrefix
        launchAtLogin = launchAtLoginService.isEnabled
        launchAtLoginMessage = launchAtLoginService.statusText
    }

    private func save() {
        let config = QiniuConfig(
            accessKey: accessKey,
            bucket: bucket,
            uploadHost: uploadHost,
            cdnBaseURL: cdnBaseURL,
            objectPrefix: objectPrefix
        ).normalized
        configStore.save(config)

        let trimmedSecret = secretKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedSecret.isEmpty {
            do {
                try keychainStore.saveSecret(trimmedSecret)
                secretKey = ""
            } catch {
                message = "保存失败：\(error.localizedDescription)"
                return
            }
        }
        message = "已保存"
    }

    private func clearSecret() {
        do {
            try keychainStore.deleteSecret()
            secretKey = ""
            message = "Secret Key 已清除"
        } catch {
            message = "清除失败：\(error.localizedDescription)"
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            try launchAtLoginService.setEnabled(enabled)
            launchAtLogin = launchAtLoginService.isEnabled
            launchAtLoginMessage = launchAtLoginService.statusText
        } catch {
            launchAtLogin = launchAtLoginService.isEnabled
            launchAtLoginMessage = "设置登录项失败：\(error.localizedDescription)"
        }
    }
}

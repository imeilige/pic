import Foundation

@MainActor
public final class UploadViewModel: ObservableObject {
    @Published public private(set) var items: [UploadItem] = []
    @Published public private(set) var statusText: String = "拖拽文件到这里上传"
    @Published public private(set) var isUploading = false

    private let configStore: ConfigStore
    private let keychainStore: KeychainStore
    private let uploadService: QiniuUploadService
    private let clipboardService: ClipboardService
    private let pasteboardImportService: PasteboardImportService

    public init(
        configStore: ConfigStore,
        keychainStore: KeychainStore = KeychainStore(),
        uploadService: QiniuUploadService = QiniuUploadService(),
        clipboardService: ClipboardService = ClipboardService(),
        pasteboardImportService: PasteboardImportService = PasteboardImportService()
    ) {
        self.configStore = configStore
        self.keychainStore = keychainStore
        self.uploadService = uploadService
        self.clipboardService = clipboardService
        self.pasteboardImportService = pasteboardImportService
    }

    public var hasConfig: Bool {
        configStore.config.isCompleteWithoutSecret && keychainStore.readSecret() != nil
    }

    public func upload(fileURLs: [URL], temporaryFileURLs: [URL] = []) {
        let regularFiles = fileURLs.filter { url in
            (try? url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true
        }
        guard !regularFiles.isEmpty else {
            deleteTemporaryFiles(temporaryFileURLs)
            statusText = "请选择文件，不支持文件夹"
            return
        }
        guard !isUploading else {
            deleteTemporaryFiles(temporaryFileURLs)
            statusText = "上传中，请稍后再试"
            return
        }

        items = regularFiles.map { UploadItem(fileURL: $0) }
        Task { await uploadCurrentItems(temporaryFileURLs: temporaryFileURLs) }
    }

    public func uploadPastedItems() {
        do {
            let result = try pasteboardImportService.importUploadableItems()
            guard !result.isEmpty else {
                statusText = "剪贴板没有可上传的文件或图片"
                return
            }
            upload(fileURLs: result.fileURLs, temporaryFileURLs: result.temporaryFileURLs)
        } catch {
            statusText = "读取剪贴板失败：\(error.localizedDescription)"
        }
    }

    private func uploadCurrentItems(temporaryFileURLs: [URL]) async {
        isUploading = true
        defer {
            isUploading = false
            deleteTemporaryFiles(temporaryFileURLs)
        }

        let config = configStore.config.normalized
        guard config.isCompleteWithoutSecret else {
            statusText = "请先完成七牛云配置"
            return
        }
        guard let secretKey = keychainStore.readSecret(), !secretKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusText = "请先设置 Secret Key"
            return
        }

        var copiedURLs: [String] = []
        for index in items.indices {
            items[index].status = .uploading
            statusText = "正在上传 \(index + 1)/\(items.count)"
            let fileURL = items[index].fileURL
            let shouldStopAccess = fileURL.startAccessingSecurityScopedResource()
            defer {
                if shouldStopAccess {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }

            do {
                let result = try await uploadService.upload(fileURL: fileURL, config: config, secretKey: secretKey)
                copiedURLs.append(result.cdnURL)
                items[index].status = .succeeded(result.cdnURL)
            } catch {
                items[index].status = .failed(error.localizedDescription)
            }
        }

        if copiedURLs.isEmpty {
            statusText = "上传失败，剪贴板未改变"
        } else {
            clipboardService.copyURLs(copiedURLs)
            let failedCount = items.filter {
                if case .failed = $0.status { return true }
                return false
            }.count
            statusText = failedCount == 0 ? "已复制 \(copiedURLs.count) 个链接" : "已复制 \(copiedURLs.count) 个链接，\(failedCount) 个失败"
        }
    }

    private func deleteTemporaryFiles(_ fileURLs: [URL]) {
        for fileURL in fileURLs {
            try? FileManager.default.removeItem(at: fileURL)
        }
    }
}

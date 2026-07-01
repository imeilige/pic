import PicUploaderCore
import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var uploadViewModel: UploadViewModel
    @ObservedObject var configStore: ConfigStore
    let openSettings: () -> Void
    let quit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            DropZoneView(
                isUploading: uploadViewModel.isUploading,
                onDropFiles: { urls in
                    uploadViewModel.upload(fileURLs: urls)
                },
                onPaste: {
                    uploadViewModel.uploadPastedItems()
                }
            )
            status
            Spacer(minLength: 0)
            Divider()
            footer
        }
        .padding(14)
        .frame(width: 360, height: 300)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("PicUploader")
                    .font(.headline)
                Text(configStore.config.isCompleteWithoutSecret ? "七牛云已配置" : "需要配置七牛云")
                    .font(.caption)
                    .foregroundColor(configStore.config.isCompleteWithoutSecret ? .secondary : .orange)
            }
            Spacer()
            Image(systemName: uploadViewModel.hasConfig ? "checkmark.circle.fill" : "exclamationmark.circle")
                .foregroundStyle(uploadViewModel.hasConfig ? .green : .orange)
        }
    }

    private var status: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(uploadViewModel.statusText)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if !uploadViewModel.items.isEmpty {
                Text(latestItemText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    private var latestItemText: String {
        guard let item = uploadViewModel.items.last else { return "" }
        switch item.status {
        case .pending:
            return item.fileURL.lastPathComponent
        case .uploading:
            return "正在上传：\(item.fileURL.lastPathComponent)"
        case .succeeded(let url):
            return url
        case .failed(let message):
            return message
        }
    }

    private var footer: some View {
        HStack {
            Button(action: openSettings) {
                Label("设置...", systemImage: "gearshape")
            }
            .buttonStyle(.plain)
            Spacer()
            Button(action: quit) {
                Label("退出", systemImage: "power")
            }
            .buttonStyle(.plain)
        }
        .font(.callout)
    }
}

import SwiftUI
import UniformTypeIdentifiers

struct DropZoneView: View {
    let isUploading: Bool
    let onDropFiles: ([URL]) -> Void
    let onPaste: () -> Void

    @State private var isTargeted = false

    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [7, 6]))
            .foregroundStyle(isTargeted ? .blue : .secondary.opacity(0.55))
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isTargeted ? Color.blue.opacity(0.08) : Color.gray.opacity(0.06))
            )
            .overlay {
                VStack(spacing: 8) {
                    Image(systemName: isUploading ? "arrow.triangle.2.circlepath" : "doc.badge.plus")
                        .font(.system(size: 24))
                    Text(isUploading ? "上传中..." : "拖拽文件到这里，或按 ⌘V 粘贴")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
            .overlay {
                PasteShortcutView(onPaste: onPaste)
                    .frame(width: 1, height: 1)
                    .opacity(0.01)
            }
            .frame(height: 160)
            .contentShape(Rectangle())
            .onTapGesture {
                NSApp.keyWindow?.makeFirstResponder(nil)
            }
            .onDrop(of: [UTType.fileURL.identifier], isTargeted: $isTargeted) { providers in
                loadFileURLs(from: providers)
                return true
            }
    }

    private func loadFileURLs(from providers: [NSItemProvider]) {
        let fileProviders = providers.filter { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }
        var urls = Array<URL?>(repeating: nil, count: fileProviders.count)
        let lock = NSLock()
        let group = DispatchGroup()

        for (index, provider) in fileProviders.enumerated() {
            group.enter()
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                defer { group.leave() }
                let url: URL?
                if let data = item as? Data,
                   let string = String(data: data, encoding: .utf8) {
                    url = URL(string: string)
                } else {
                    url = item as? URL
                }
                lock.lock()
                urls[index] = url
                lock.unlock()
            }
        }

        group.notify(queue: .main) {
            onDropFiles(urls.compactMap { $0 })
        }
    }
}

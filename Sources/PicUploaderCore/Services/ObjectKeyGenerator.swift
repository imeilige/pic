import Foundation

public struct ObjectKeyGenerator: Sendable {
    private let calendar: Calendar
    private let dateProvider: @Sendable () -> Date
    private let idProvider: @Sendable () -> String

    public init(
        calendar: Calendar = Calendar(identifier: .gregorian),
        dateProvider: @escaping @Sendable () -> Date = { Date() },
        idProvider: @escaping @Sendable () -> String = { String(UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased().prefix(8)) }
    ) {
        self.calendar = calendar
        self.dateProvider = dateProvider
        self.idProvider = idProvider
    }

    public func makeObjectKey(for fileURL: URL, prefix: String) -> String {
        let date = dateProvider()
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let ext = sanitizedExtension(fileURL.pathExtension)
        let generatedName = String(
            format: "%02d%02d%02d-%@.%@",
            components.hour ?? 0,
            components.minute ?? 0,
            components.second ?? 0,
            sanitizedID(idProvider()),
            ext
        )
        let datedPath = String(
            format: "%04d/%02d/%02d/%@",
            components.year ?? 1970,
            components.month ?? 1,
            components.day ?? 1,
            generatedName
        )
        let normalizedPrefix = QiniuConfig(accessKey: "", bucket: "", cdnBaseURL: "", objectPrefix: prefix).normalized.objectPrefix
        return [normalizedPrefix, datedPath]
            .filter { !$0.isEmpty }
            .joined(separator: "/")
    }

    private func sanitizedExtension(_ value: String) -> String {
        let result = value.lowercased().filter { $0.isLetter || $0.isNumber }
        return result.isEmpty ? "bin" : result
    }

    private func sanitizedID(_ value: String) -> String {
        let result = value.lowercased().filter { $0.isLetter || $0.isNumber }
        return String(result.prefix(8)).padding(toLength: 8, withPad: "0", startingAt: 0)
    }
}

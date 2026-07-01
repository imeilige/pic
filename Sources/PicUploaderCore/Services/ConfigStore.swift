import Foundation

@MainActor
public final class ConfigStore: ObservableObject {
    private let defaults: UserDefaults
    private let key: String

    @Published public var config: QiniuConfig

    public init(defaults: UserDefaults = .standard, key: String = "qiniu.config") {
        self.defaults = defaults
        self.key = key
        self.config = Self.load(defaults: defaults, key: key)
    }

    public func save(_ config: QiniuConfig) {
        let normalized = config.normalized
        self.config = normalized
        guard let data = try? JSONEncoder().encode(normalized) else { return }
        defaults.set(data, forKey: key)
    }

    private static func load(defaults: UserDefaults, key: String) -> QiniuConfig {
        guard let data = defaults.data(forKey: key),
              let config = try? JSONDecoder().decode(QiniuConfig.self, from: data) else {
            return QiniuConfig()
        }
        return config.normalized
    }
}

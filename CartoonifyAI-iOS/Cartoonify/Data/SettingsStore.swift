import Foundation
import Combine

public enum ExportResolution: String, CaseIterable, Identifiable, Codable, Sendable {
    case hd720 = "720p"
    case fhd1080 = "1080p"
    case uhd2k = "2K Ultra"

    public var id: String { rawValue }

    public var label: String { rawValue }

    public var maxDimension: Int {
        switch self {
        case .hd720: return 720
        case .fhd1080: return 1080
        case .uhd2k: return 1440
        }
    }
}

public enum SubscriptionPlan: String, CaseIterable, Identifiable, Sendable {
    case annual
    case monthly

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .annual: return "Annual PRO"
        case .monthly: return "Monthly PRO"
        }
    }

    public var price: String {
        switch self {
        case .annual: return "$29.99 / year"
        case .monthly: return "$5.99 / month"
        }
    }

    public var subtitle: String {
        switch self {
        case .annual: return "$2.49/mo · 7-day free trial"
        case .monthly: return "Cancel anytime"
        }
    }

    public var savingsBadge: String? {
        switch self {
        case .annual: return "SAVE 58%"
        case .monthly: return nil
        }
    }
}

public final class SettingsStore: ObservableObject {
    public enum Keys {
        public static let useCoreML = "cartoonify_use_coreml"
        public static let defaultFaceAlign = "cartoonify_default_face_align"
        public static let defaultShowLandmarks = "cartoonify_default_show_landmarks"
        public static let exportResolution = "cartoonify_export_resolution"
        public static let isProUnlocked = "cartoonify_pro_unlocked"
    }

    private let defaults: UserDefaults

    @Published public var useCoreML: Bool {
        didSet { defaults.set(useCoreML, forKey: Keys.useCoreML) }
    }

    @Published public var defaultFaceAlign: Bool {
        didSet { defaults.set(defaultFaceAlign, forKey: Keys.defaultFaceAlign) }
    }

    @Published public var defaultShowLandmarks: Bool {
        didSet { defaults.set(defaultShowLandmarks, forKey: Keys.defaultShowLandmarks) }
    }

    @Published public var exportResolution: ExportResolution {
        didSet { defaults.set(exportResolution.rawValue, forKey: Keys.exportResolution) }
    }

    @Published public var isProUnlocked: Bool {
        didSet { defaults.set(isProUnlocked, forKey: Keys.isProUnlocked) }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if defaults.object(forKey: Keys.useCoreML) != nil {
            self.useCoreML = defaults.bool(forKey: Keys.useCoreML)
        } else {
            self.useCoreML = false
        }

        if defaults.object(forKey: Keys.defaultFaceAlign) != nil {
            self.defaultFaceAlign = defaults.bool(forKey: Keys.defaultFaceAlign)
        } else {
            self.defaultFaceAlign = true
        }

        if defaults.object(forKey: Keys.defaultShowLandmarks) != nil {
            self.defaultShowLandmarks = defaults.bool(forKey: Keys.defaultShowLandmarks)
        } else {
            self.defaultShowLandmarks = false
        }

        if let rawRes = defaults.string(forKey: Keys.exportResolution),
           let parsed = ExportResolution(rawValue: rawRes) {
            self.exportResolution = parsed
        } else {
            self.exportResolution = .fhd1080
        }

        if defaults.object(forKey: Keys.isProUnlocked) != nil {
            self.isProUnlocked = defaults.bool(forKey: Keys.isProUnlocked)
        } else {
            self.isProUnlocked = false
        }
    }
}

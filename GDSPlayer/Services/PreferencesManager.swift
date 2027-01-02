import Foundation

@MainActor
final class PreferencesManager {
    static let shared = PreferencesManager()

    private let musicServiceKey = "selectedMusicService"
    private let showVinylIconKey = "showVinylIcon"
    private let clickToPlayKey = "clickToPlay"

    private init() {}

    #if APP_STORE
    var shareAnalytics: Bool {
        get { UserDefaults.standard.bool(forKey: "shareAnalytics") }
        set { UserDefaults.standard.set(newValue, forKey: "shareAnalytics") }
    }
    #endif

    var selectedMusicService: MusicService {
        get {
            guard let rawValue = UserDefaults.standard.string(forKey: musicServiceKey),
                  let service = MusicService(rawValue: rawValue) else {
                return .appleMusic
            }

            return service
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: musicServiceKey)
        }
    }

    var showVinylIcon: Bool {
        get {
            if UserDefaults.standard.object(forKey: showVinylIconKey) == nil {
                return true
            }

            return UserDefaults.standard.bool(forKey: showVinylIconKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: showVinylIconKey)
        }
    }

    var clickToPlay: Bool {
        get {
            if UserDefaults.standard.object(forKey: clickToPlayKey) == nil {
                return true
            }

            return UserDefaults.standard.bool(forKey: clickToPlayKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: clickToPlayKey)
        }
    }
}

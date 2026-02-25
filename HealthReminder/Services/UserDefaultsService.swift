import Foundation

final class UserDefaultsService {
    static let shared = UserDefaultsService()
    
    private let settingsKey = "com.healthreminder.userSettings"
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    func save(_ settings: UserSettings) {
        do {
            let data = try JSONEncoder().encode(settings)
            defaults.set(data, forKey: settingsKey)
        } catch {
            print("Failed to save settings: \(error)")
        }
    }
    
    func loadSettings() -> UserSettings {
        guard let data = defaults.data(forKey: settingsKey) else {
            return .default
        }
        
        do {
            return try JSONDecoder().decode(UserSettings.self, from: data)
        } catch {
            print("Failed to load settings: \(error)")
            return .default
        }
    }
}

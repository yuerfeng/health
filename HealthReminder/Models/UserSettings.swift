import Foundation

struct UserSettings: Codable, Equatable {
    var workIntervalMinutes: Int
    var restIntervalMinutes: Int
    var launchAtLogin: Bool
    
    static let `default` = UserSettings(
        workIntervalMinutes: 25,
        restIntervalMinutes: 5,
        launchAtLogin: false
    )
    
    var workIntervalSeconds: Int {
        workIntervalMinutes * 60
    }
    
    var restIntervalSeconds: Int {
        restIntervalMinutes * 60
    }
}

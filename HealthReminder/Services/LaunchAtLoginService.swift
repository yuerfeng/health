import Foundation

final class LaunchAtLoginService {
    static let shared = LaunchAtLoginService()
    
    private let bundleIdentifier = "com.healthreminder.app"
    
    private var launchAgentURL: URL {
        let libraryURL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library")
            .appendingPathComponent("LaunchAgents")
        return libraryURL.appendingPathComponent("\(bundleIdentifier).plist")
    }
    
    private init() {}
    
    var isEnabled: Bool {
        FileManager.default.fileExists(atPath: launchAgentURL.path)
    }
    
    func setEnabled(_ enabled: Bool) {
        if enabled {
            createLaunchAgent()
        } else {
            removeLaunchAgent()
        }
    }
    
    private func createLaunchAgent() {
        guard let appPath = Bundle.main.executablePath else { return }
        
        let parentDir = launchAgentURL.deletingLastPathComponent().path
        if !FileManager.default.fileExists(atPath: parentDir) {
            try? FileManager.default.createDirectory(atPath: parentDir, withIntermediateDirectories: true)
        }
        
        let plist: [String: Any] = [
            "Label": bundleIdentifier,
            "ProgramArguments": [appPath],
            "RunAtLoad": true,
            "KeepAlive": false
        ]
        
        let data = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try? data?.write(to: launchAgentURL)
    }
    
    private func removeLaunchAgent() {
        try? FileManager.default.removeItem(at: launchAgentURL)
    }
}

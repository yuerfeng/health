import Foundation
import Combine

final class TimerViewModel: ObservableObject {
    @Published private(set) var currentState: TimerState = .idle
    @Published private(set) var settings: UserSettings
    
    private var timer: Timer?
    private let userDefaultsService: UserDefaultsService
    
    var onRestStart: (() -> Void)?
    var onRestEnd: (() -> Void)?
    
    init(userDefaultsService: UserDefaultsService = .shared) {
        self.userDefaultsService = userDefaultsService
        self.settings = userDefaultsService.loadSettings()
    }
    
    func reloadSettings() {
        settings = userDefaultsService.loadSettings()
    }
    
    func startWork() {
        stopTimer()
        currentState = .working(remainingSeconds: settings.workIntervalSeconds)
        startTimer()
    }
    
    func startRest() {
        stopTimer()
        currentState = .resting(remainingSeconds: settings.restIntervalSeconds)
        onRestStart?()
        startTimer()
    }
    
    func pause() {
        guard !currentState.isPaused && !currentState.isIdle else { return }
        
        stopTimer()
        
        switch currentState {
        case .working(let seconds):
            currentState = .paused(previousState: .working(remainingSeconds: seconds))
        case .resting(let seconds):
            currentState = .paused(previousState: .resting(remainingSeconds: seconds))
        default:
            break
        }
    }
    
    func resume() {
        guard case .paused(let previousState) = currentState else { return }
        
        switch previousState {
        case .working(let seconds):
            currentState = .working(remainingSeconds: seconds)
        case .resting(let seconds):
            currentState = .resting(remainingSeconds: seconds)
        }
        
        startTimer()
    }
    
    func skip() {
        stopTimer()
        
        switch currentState {
        case .working, .paused(.working):
            startRest()
        case .resting, .paused(.resting):
            onRestEnd?()
            startWork()
        case .idle:
            break
        }
    }
    
    func stop() {
        stopTimer()
        onRestEnd?()
        currentState = .idle
    }
    
    func togglePause() {
        if currentState.isPaused {
            resume()
        } else if !currentState.isIdle {
            pause()
        }
    }
    
    var formattedRemainingTime: String {
        let seconds = currentState.remainingSeconds
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
    
    var progress: Double {
        switch currentState {
        case .idle:
            return 0
        case .working(let remaining):
            let total = settings.workIntervalSeconds
            return Double(total - remaining) / Double(total)
        case .resting(let remaining):
            let total = settings.restIntervalSeconds
            return Double(total - remaining) / Double(total)
        case .paused(let previousState):
            switch previousState {
            case .working(let remaining):
                let total = settings.workIntervalSeconds
                return Double(total - remaining) / Double(total)
            case .resting(let remaining):
                let total = settings.restIntervalSeconds
                return Double(total - remaining) / Double(total)
            }
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func tick() {
        switch currentState {
        case .working(let remaining):
            if remaining > 1 {
                currentState = .working(remainingSeconds: remaining - 1)
            } else {
                startRest()
            }
        case .resting(let remaining):
            if remaining > 1 {
                currentState = .resting(remainingSeconds: remaining - 1)
            } else {
                onRestEnd?()
                startWork()
            }
        default:
            break
        }
    }
}

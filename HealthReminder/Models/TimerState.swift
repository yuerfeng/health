import Foundation

enum TimerState: Equatable {
    case idle
    case working(remainingSeconds: Int)
    case resting(remainingSeconds: Int)
    case paused(previousState: PausedState)
    
    enum PausedState: Equatable {
        case working(remainingSeconds: Int)
        case resting(remainingSeconds: Int)
    }
    
    var isIdle: Bool {
        if case .idle = self { return true }
        return false
    }
    
    var isWorking: Bool {
        if case .working = self { return true }
        return false
    }
    
    var isResting: Bool {
        if case .resting = self { return true }
        return false
    }
    
    var isPaused: Bool {
        if case .paused = self { return true }
        return false
    }
    
    var remainingSeconds: Int {
        switch self {
        case .idle:
            return 0
        case .working(let seconds), .resting(let seconds):
            return seconds
        case .paused(let previousState):
            switch previousState {
            case .working(let seconds), .resting(let seconds):
                return seconds
            }
        }
    }
    
    var displayText: String {
        switch self {
        case .idle:
            return "空闲"
        case .working:
            return "工作中"
        case .resting:
            return "休息中"
        case .paused:
            return "已暂停"
        }
    }
}

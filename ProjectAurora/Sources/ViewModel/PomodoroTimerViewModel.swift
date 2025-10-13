import Foundation

@MainActor
final class PomodoroTimerViewModel: ObservableObject {
    enum State {
        case idle
        case running
        case paused
        case finished
    }

    @Published private(set) var state: State = .idle
    @Published var durationMinutes: Int {
        didSet {
            if durationMinutes < 5 {
                durationMinutes = 5
                return
            } else if durationMinutes > 120 {
                durationMinutes = 120
                return
            }

            if oldValue != durationMinutes, state == .idle {
                remainingSeconds = durationMinutes * 60
            }
        }
    }

    @Published private(set) var remainingSeconds: Int

    private var timer: Timer?

    init(defaultMinutes: Int) {
        let sanitized = Self.clampMinutes(defaultMinutes)
        self.durationMinutes = sanitized
        self.remainingSeconds = sanitized * 60
    }

    deinit {
        timer?.invalidate()
    }

    func setDuration(_ minutes: Int) {
        let clamped = Self.clampMinutes(minutes)
        durationMinutes = clamped
        if state == .idle {
            remainingSeconds = clamped * 60
        }
    }

    func start() {
        remainingSeconds = durationMinutes * 60
        guard remainingSeconds > 0 else {
            remainingSeconds = durationMinutes * 60
            return
        }
        state = .running
        scheduleTimer()
    }

    func pause() {
        guard state == .running else { return }
        timer?.invalidate()
        timer = nil
        state = .paused
    }

    func resume() {
        guard state == .paused else { return }
        state = .running
        scheduleTimer()
    }

    func reset() {
        timer?.invalidate()
        timer = nil
        remainingSeconds = durationMinutes * 60
        state = .idle
    }

    func skipToEnd() {
        timer?.invalidate()
        timer = nil
        remainingSeconds = 0
        state = .finished
    }

    var totalSeconds: Int {
        max(durationMinutes * 60, 1)
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return 1 - Double(remainingSeconds) / Double(totalSeconds)
    }

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            self?.tick(timer: timer)
        }
        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func tick(timer: Timer) {
        guard remainingSeconds > 0 else {
            timer.invalidate()
            state = .finished
            return
        }
        remainingSeconds -= 1
        if remainingSeconds <= 0 {
            timer.invalidate()
            state = .finished
        }
    }

    private static func clampMinutes(_ minutes: Int) -> Int {
        return min(max(minutes, 5), 120)
    }
}

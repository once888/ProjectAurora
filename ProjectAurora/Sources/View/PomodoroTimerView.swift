import SwiftUI
import CoreData

enum PomodoroTimerResult {
    case completed(minutes: Int)
    case unfinished(minutes: Int)
}

struct PomodoroTimerPage: View {
    @Environment(\.dismiss) private var dismiss

    @ObservedObject private var timerViewModel: PomodoroTimerViewModel
    @Binding private var task: AuroraTask

    var onResult: (PomodoroTimerResult) -> Void

    @State private var didTriggerCompletion = false
    @State private var showCompletionPrompt = false

    init(task: Binding<AuroraTask>, onResult: @escaping (PomodoroTimerResult) -> Void) {
        self._task = task
        self.onResult = onResult
        self._timerViewModel = ObservedObject(wrappedValue: PomodoroTimerViewModel(defaultMinutes: task.wrappedValue.focusDurationMinutes))
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.99, green: 0.92, blue: 0.96), Color(red: 0.93, green: 0.97, blue: 1.0)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                topBar
                ringSection
                dynamicSection
                Spacer(minLength: 0)
                controlSection
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .onAppear {
            didTriggerCompletion = false
            showCompletionPrompt = false
            timerViewModel.setDuration(task.focusDurationMinutes)
        }
        .onDisappear {
            timerViewModel.reset()
        }
        .onChange(of: timerViewModel.durationMinutes) { newValue in
            if timerViewModel.state == .idle || timerViewModel.state == .paused {
                task.focusDurationMinutes = newValue
            }
        }
        .onChange(of: timerViewModel.state) { state in
            guard state == .finished, !didTriggerCompletion else { return }
            didTriggerCompletion = true
            task.focusDurationMinutes = timerViewModel.durationMinutes
            SoundManager.play("complete.mp3")
            showCompletionPrompt = true
        }
        .alert(isPresented: $showCompletionPrompt) {
            Alert(
                title: Text("番茄钟完成"),
                message: Text(alertMessageText),
                primaryButton: .default(Text("已完成 ✅")) {
                    handleCompletionConfirmed()
                },
                secondaryButton: .cancel(Text(willReachTargetThisSession ? "继续累计" : "还未完成")) {
                    handleCompletionMarkedUnfinished()
                }
            )
        }
        .navigationBarHidden(true)
    }

    // MARK: - Layout

    private var topBar: some View {
        HStack {
            Button(action: exitTimer) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("返回")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(red: 0.33, green: 0.35, blue: 0.41))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.9))
                .clipShape(Capsule())
            }

            Spacer()

            Text("番茄钟")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(red: 0.33, green: 0.35, blue: 0.41))

            Spacer()

            statusBadge
        }
    }

    private var statusBadge: some View {
        let label: String
        let tint: Color
        switch timerViewModel.state {
        case .idle:
            label = "待开始"
            tint = Color.gray.opacity(0.5)
        case .running:
            label = "专注中"
            tint = Color(red: 0.97, green: 0.45, blue: 0.45)
        case .paused:
            label = "已暂停"
            tint = Color.orange.opacity(0.8)
        case .finished:
            label = "完成"
            tint = Color.green.opacity(0.8)
        }

        return Text(label)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(tint)
            .clipShape(Capsule())
            .shadow(color: tint.opacity(0.3), radius: 8, x: 0, y: 4)
    }

    private var ringSection: some View {
        VStack(spacing: 24) {
            ZStack {
                PomodoroRingView(
                    completedSegments: completedPomodoros,
                    totalSegments: totalPomodoros,
                    runningProgress: runningSegmentProgress
                )
                .frame(height: 280)

                VStack(spacing: 6) {
                    Text(timeString)
                        .font(.system(size: 48, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(Color(red: 0.20, green: 0.22, blue: 0.27))
                    Text("番茄进度  \(min(nextPomodoroCount, totalPomodoros))/\(totalPomodoros)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.46, green: 0.48, blue: 0.56))
                }
            }

            progressBadge
        }
    }

    private var dynamicSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            switch timerViewModel.state {
            case .idle:
                idleConfiguration
            case .paused:
                pausedSection
            case .running:
                runningSection
            case .finished:
                completionSection
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.white.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 18, x: 0, y: 10)
    }

    private var controlSection: some View {
        VStack(spacing: 14) {
            switch timerViewModel.state {
            case .idle:
                Button(action: timerViewModel.start) {
                    Text("开始专注")
                        .pomodoroPrimaryButtonStyle()
                }

                Button(action: exitTimer) {
                    Text("稍后再说")
                        .pomodoroSecondaryButtonStyle()
                }

            case .running:
                HStack(spacing: 12) {
                    Button(action: timerViewModel.pause) {
                        Text("暂停")
                            .pomodoroSecondaryButtonStyle()
                    }

                    Button(action: timerViewModel.skipToEnd) {
                        Text("提前完成")
                            .pomodoroPrimaryButtonStyle()
                    }
                }

            case .paused:
                HStack(spacing: 12) {
                    Button(action: timerViewModel.resume) {
                        Text("继续专注")
                            .pomodoroPrimaryButtonStyle()
                    }

                    Button(action: exitTimer) {
                        Text("结束本轮")
                            .pomodoroSecondaryButtonStyle()
                    }
                }

            case .finished:
                Button(action: handleCompletionConfirmed) {
                    Text("记录为完成")
                        .pomodoroPrimaryButtonStyle()
                }

                Button(action: handleCompletionMarkedUnfinished) {
                    Text("未完成，继续加油")
                        .pomodoroSecondaryButtonStyle()
                }
            }
        }
    }

    // MARK: - Sections

    private var idleConfiguration: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("设置本轮时长")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(red: 0.23, green: 0.25, blue: 0.30))

            Stepper(value: $timerViewModel.durationMinutes, in: 5...120, step: 5) {
                Text("\(timerViewModel.durationMinutes) 分钟")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.28, green: 0.30, blue: 0.36))
            }

            Text("建议控制在 25-45 分钟之间，让专注与休息形成节奏。")
                .font(.system(size: 13))
                .foregroundColor(Color(red: 0.53, green: 0.55, blue: 0.63))
        }
    }

    private var pausedSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("已暂停")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(red: 0.28, green: 0.30, blue: 0.36))
            Text("喝口水、舒展身体，再回来继续完成这个番茄。")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.53, green: 0.55, blue: 0.63))
        }
    }

    private var runningSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("保持节奏")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(red: 0.28, green: 0.30, blue: 0.36))
            Text(progressReminderText)
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.53, green: 0.55, blue: 0.63))
        }
    }

    private var completionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("本轮完成！")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(red: 0.28, green: 0.30, blue: 0.36))
            Text(completionSummaryText)
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.53, green: 0.55, blue: 0.63))
        }
    }

    private var progressBadge: some View {
        let remainingText: String = willReachTargetThisSession ? "本轮结束即可达成目标" : "之后还需 \(remainingAfterNext) 次"

        return HStack(spacing: 12) {
            Label {
                Text("进度 \(currentPomodoroCount)/\(targetPomodoroCount)")
            } icon: {
                Image(systemName: "flame.fill")
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(Color(red: 0.33, green: 0.35, blue: 0.41))

            Text(remainingText)
                .font(.system(size: 12))
                .foregroundColor(Color(red: 0.52, green: 0.53, blue: 0.61))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(Color.white.opacity(0.85))
        )
    }

    // MARK: - Actions

    private func exitTimer() {
        timerViewModel.reset()
        dismiss()
    }

    private func handleCompletionConfirmed() {
        let minutes = timerViewModel.durationMinutes
        onResult(.completed(minutes: minutes))
        dismiss()
    }

    private func handleCompletionMarkedUnfinished() {
        let minutes = timerViewModel.durationMinutes
        onResult(.unfinished(minutes: minutes))
        dismiss()
    }

    private var timeString: String {
        let remaining = timerViewModel.remainingSeconds
        let minutes = remaining / 60
        let seconds = remaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var progressReminderText: String {
        if willReachTargetThisSession {
            return "这一轮结束后，就能完成任务。坚持到最后一秒！"
        }
        return "已完成 \(currentPomodoroCount) 次番茄，这一轮会将总数提升至 \(nextPomodoroCount)/\(targetPomodoroCount)。"
    }

    private var alertMessageText: String {
        let minutes = timerViewModel.durationMinutes
        if willReachTargetThisSession {
            return "我们已记录 \(minutes) 分钟专注，这是第 \(nextPomodoroCount)/\(targetPomodoroCount) 次番茄，恭喜达成目标！"
        }
        return "我们已记录 \(minutes) 分钟专注，进度将来到 \(nextPomodoroCount)/\(targetPomodoroCount)。"
    }

    private var completionSummaryText: String {
        let minutes = timerViewModel.durationMinutes
        if willReachTargetThisSession {
            return "这轮花费了 \(minutes) 分钟，番茄次数累积到 \(nextPomodoroCount)/\(targetPomodoroCount)。去记录产出或安排下一轮吧。"
        }
        return "这轮花费了 \(minutes) 分钟。离目标还差 \(remainingAfterNext) 次番茄，现在就规划下一轮。"
    }

    private var currentPomodoroCount: Int {
        max(0, task.completedPomodoros)
    }

    private var targetPomodoroCount: Int {
        max(1, task.targetPomodoros)
    }

    private var nextPomodoroCount: Int {
        currentPomodoroCount + 1
    }

    private var remainingAfterNext: Int {
        max(targetPomodoroCount - nextPomodoroCount, 0)
    }

    private var willReachTargetThisSession: Bool {
        nextPomodoroCount >= targetPomodoroCount
    }

    private var totalPomodoros: Int {
        max(targetPomodoroCount, 1)
    }

    private var completedPomodoros: Int {
        min(currentPomodoroCount, totalPomodoros)
    }

    private var runningSegmentProgress: Double {
        guard timerViewModel.state == .running else { return timerViewModel.state == .finished ? 1 : 0 }
        return min(max(timerViewModel.progress, 0), 1)
    }
}

private struct PomodoroRingView: View {
    let completedSegments: Int
    let totalSegments: Int
    let runningProgress: Double

    private let activeColor = Color(red: 1.0, green: 0.35, blue: 0.35)
    private let backgroundColor = Color(red: 1.0, green: 0.71, blue: 0.71).opacity(0.18)

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                ForEach(0..<totalSegments, id: \.self) { index in
                    let start = Double(index) / Double(totalSegments)
                    let end = Double(index + 1) / Double(totalSegments)

                    PomodoroSegmentShape(startFraction: start, endFraction: end)
                        .fill(backgroundColor)

                    let fillFraction = fraction(for: index)

                    if fillFraction > 0 {
                        PomodoroSegmentShape(startFraction: start, endFraction: start + (end - start) * fillFraction)
                            .fill(activeColor)
                    }
                }

                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.56, height: size * 0.56)
            }
            .frame(width: size, height: size)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func fraction(for index: Int) -> Double {
        if index < completedSegments {
            return 1
        }
        if index == completedSegments, completedSegments < totalSegments {
            return runningProgress
        }
        return 0
    }
}

private struct PomodoroSegmentShape: Shape {
    let startFraction: Double
    let endFraction: Double

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2

        var path = Path()
        path.move(to: center)
        let startAngle = Angle(degrees: startFraction * 360 - 90)
        let endAngle = Angle(degrees: endFraction * 360 - 90)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        return path
    }
}

private extension View {
    func pomodoroPrimaryButtonStyle() -> some View {
        self
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color(red: 1.0, green: 0.43, blue: 0.47), Color(red: 0.93, green: 0.30, blue: 0.39)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Color(red: 1.0, green: 0.43, blue: 0.47).opacity(0.35), radius: 12, x: 0, y: 8)
    }

    func pomodoroSecondaryButtonStyle() -> some View {
        self
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(Color(red: 0.33, green: 0.35, blue: 0.41))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color(red: 0.78, green: 0.80, blue: 0.85), lineWidth: 1.2)
                    .background(Color.white.opacity(0.9))
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview {
    struct PomodoroPreview: View {
        @State var task = AuroraTask(title: "撰写周报", focusDurationMinutes: 30, completedPomodoros: 1, targetPomodoros: 4)
        var body: some View {
            NavigationStack {
                PomodoroTimerPage(task: $task) { _ in }
            }
        }
    }

    return PomodoroPreview()
}

import SwiftUI

/// Lists the user's tasks with premium visuals and delightful completion feedback.
@MainActor
struct TasksView: View {
    @StateObject private var viewModel: TasksViewModel
    @State private var pomodoroTaskID: UUID?

    @MainActor
    init(viewModel: TasksViewModel? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel ?? TasksViewModel())
    }

    var body: some View {
        ZStack {
            BreathingGradientView()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    header

                    LazyVStack(spacing: 18) {
                        ForEach(viewModelTasks) { task in
                            TaskRowView(
                                task: task,
                                isPomodoroEnabled: viewModel.isPomodoroEnabled,
                                onToggle: {
                                    if task.isCompleted {
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                            viewModel.reopenTask(task)
                                        }
                                    } else if viewModel.isPomodoroEnabled {
                                        pomodoroTaskID = task.id
                                    } else {
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                            viewModel.markTaskCompletedManually(task)
                                        }
                                    }
                                },
                                onAnimationCompleted: {
                                    viewModel.clearCompletionFlag(for: task)
                                },
                                isHighlighted: viewModel.lastCompletedTaskID == task.id,
                                onDelete: {
                                    viewModel.removeTask(task)
                                }
                            )
                            .transition(.asymmetric(
                                insertion: .scale.combined(with: .opacity),
                                removal: .move(edge: .trailing).combined(with: .opacity)
                            ))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    viewModel.removeTask(task)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 40)
            }
        }
        .navigationDestination(item: $pomodoroTaskID) { taskID in
            if let binding = binding(for: taskID) {
                PomodoroTimerPage(task: binding) { result in
                    let snapshot = binding.wrappedValue
                    switch result {
                    case .completed(let minutes):
                        viewModel.markTaskCompleted(snapshot, minutes: minutes)
                    case .unfinished(let minutes):
                        viewModel.recordUnfinishedSession(for: snapshot, minutes: minutes)
                    }
                    pomodoroTaskID = nil
                }
            } else {
                Text("未找到任务")
                    .font(.headline)
                    .padding()
            }
        }
    }

    private var viewModelTasks: [AuroraTask] {
        viewModel.tasks
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.isPomodoroEnabled ? "今日番茄清单" : "今日任务清单")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.94))
            Text(viewModel.isPomodoroEnabled ? "写下想做的事，启动番茄钟，让专注和成就感同步反馈。" : "写下想做的事，轻点即可标记完成，保持节奏。")
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.72))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 16)
    }
}

private struct TaskRowView: View {
    let task: AuroraTask
    let isPomodoroEnabled: Bool
    let onToggle: () -> Void
    let onAnimationCompleted: () -> Void
    let isHighlighted: Bool
    let onDelete: () -> Void
    
    @State private var isLongPressing = false

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            checkboxButton
            
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(task.isCompleted ? Color.white.opacity(0.5) : Color.white.opacity(0.95))
                    .strikethrough(task.isCompleted, pattern: .solid, color: Color.white.opacity(0.4))
                    .lineLimit(2)
                
                Text(statusLine)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.65))
            }
            
            Spacer()
            
            if isLongPressing {
                deleteButton
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(isLongPressing ? 0.4 : 0.2), lineWidth: isLongPressing ? 1 : 0.5)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if !isLongPressing {
                handleTap()
            } else {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isLongPressing = false
                }
            }
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isLongPressing = true
            }
        }
        .contentShape(Rectangle())
        .onChange(of: task.isCompleted) { isCompleted in
            handleCompletionChange(isCompleted)
        }
    }

    private var checkboxButton: some View {
        Button(action: handleTap) {
            ZStack {
                Circle()
                    .strokeBorder(task.isCompleted ? Color.white : Color.white.opacity(0.3), lineWidth: 2)
                    .background(
                        Circle()
                            .fill(task.isCompleted ? Color.white.opacity(0.15) : Color.clear)
                    )
                
                if task.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.white)
                }
            }
            .frame(width: 22, height: 22)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
    
    private var deleteButton: some View {
        Button(action: {
            onDelete()
            isLongPressing = false
        }) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 28))
                .foregroundStyle(.white.opacity(0.85))
                .symbolRenderingMode(.hierarchical)
        }
        .buttonStyle(.plain)
    }
    
    private var cardBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.white.opacity(isHighlighted ? 0.2 : 0.12),
                    Color.white.opacity(isHighlighted ? 0.15 : 0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .blur(radius: 0.5)
            
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial.opacity(0.6))
        }
    }

    private var statusLine: String {
        guard isPomodoroEnabled else {
            return task.isCompleted ? "任务已完成 · 可轻触重新开启" : "轻触勾选完成任务"
        }
        let capped = min(task.completedPomodoros, task.targetPomodoros)
        let progress = "\(capped)/\(task.targetPomodoros)"
        if task.isCompleted {
            return "番茄完成 \(progress) · 最后一轮 \(task.focusDurationMinutes) 分钟"
        } else {
            let remaining = max(task.targetPomodoros - task.completedPomodoros, 0)
            if remaining > 0 {
                return "番茄进度 \(progress)，还差 \(remaining) 次 · 下一次 \(task.focusDurationMinutes) 分钟"
            } else {
                return "番茄进度 \(progress) · 可随时完成"
            }
        }
    }

    private var formattedTimestamp: String? {
        guard task.isCompleted, let date = task.completedAt else { return nil }
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return "完成于 " + formatter.string(from: date)
    }

    private func handleTap() {
        onToggle()
    }

    private func handleCompletionChange(_ isCompleted: Bool) {
        guard isCompleted else { return }
        SoundManager.play("complete.mp3")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            onAnimationCompleted()
        }
    }
}

private extension TasksView {
    func binding(for id: UUID) -> Binding<AuroraTask>? {
        guard let task = viewModel.task(for: id) else { return nil }
        return viewModel.binding(for: task)
    }
}

struct TasksView_Previews: PreviewProvider {
    static var previews: some View {
        let container = PersistenceController.inMemoryContainer()
        let context = container.viewContext
        AuroraTask.sampleData.enumerated().forEach { index, sample in
            let entity = TaskEntity(context: context)
            entity.update(from: sample)
            entity.createdAt = Date()
            entity.orderIndex = Int16(index)
        }
        try? context.save()

        let viewModel = TasksViewModel(
            taskRepository: CoreDataTaskRepository(container: container),
            pomodoroRepository: CoreDataPomodoroRepository(container: container)
        )
        return NavigationStack {
            TasksView(viewModel: viewModel)
                .preferredColorScheme(.dark)
        }
    }
}

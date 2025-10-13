import SwiftUI

@MainActor
struct ExploreView: View {

    @StateObject private var viewModel: ExploreViewModel
    @ObservedObject private var tasksViewModel: TasksViewModel
    @State private var pomodoroTaskID: UUID?

    init(viewModel: ExploreViewModel, tasksViewModel: TasksViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _tasksViewModel = ObservedObject(wrappedValue: tasksViewModel)
    }

    var body: some View {
        List {
            tasksSection

            Section {
                Text(viewModel.resultSummary)
                    .font(.footnote)
                    .foregroundColor(Theme.Colors.secondaryText)
            }

            if viewModel.sections.isEmpty {
                Section {
                    emptyState
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, Theme.Spacing.large)
                }
            } else {
                ForEach(viewModel.sections) { section in
                    Section(header: sectionHeader(for: section)) {
                        if !section.completedRecords.isEmpty {
                            historyGroup(
                                title: "已完成番茄",
                                systemImage: "checkmark.seal.fill",
                                tint: Theme.Colors.accent,
                                records: section.completedRecords
                            )
                        }

                        if !section.unfinishedRecords.isEmpty {
                            historyGroup(
                                title: "待继续的任务",
                                systemImage: "arrow.uturn.left",
                                tint: LinearGradient(
                                    colors: [Theme.Colors.primaryText.opacity(0.65), Theme.Colors.secondaryText],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                records: section.unfinishedRecords
                            )
                        }
                    }
                }
            }
        }
#if os(iOS)
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
#elseif os(tvOS)
        .listStyle(.insetGrouped)
#elseif os(macOS)
        .listStyle(.automatic)
#endif
        .background(Theme.Colors.background)
        .navigationTitle("发现")
        .searchable(text: $viewModel.query, prompt: "搜索任务或番茄记录")
        .navigationDestination(item: $pomodoroTaskID) { taskID in
            if let binding = binding(for: taskID) {
                PomodoroTimerPage(task: binding) { result in
                    let snapshot = binding.wrappedValue
                    switch result {
                    case .completed(let minutes):
                        tasksViewModel.markTaskCompleted(snapshot, minutes: minutes)
                    case .unfinished(let minutes):
                        tasksViewModel.recordUnfinishedSession(for: snapshot, minutes: minutes)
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

    private var tasksSection: some View {
        Section {
            if tasksViewModel.tasks.isEmpty {
                emptyTasksPlaceholder
            } else {
                ForEach(tasksViewModel.tasks) { task in
                    taskRow(for: task)
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)
                        ))
                }
            }
        } header: {
            Label("我的任务", systemImage: "checklist")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.Colors.accent)
        }
    }

    private func sectionHeader(for section: TaskHistorySection) -> some View {
        Text(section.headerTitle)
            .font(Theme.Fonts.headline)
            .foregroundColor(Theme.Colors.primaryText)
    }

    private func historyGroup<S: ShapeStyle>(
        title: String,
        systemImage: String,
        tint: S,
        records: [TaskHistoryRecord]
    ) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)

            ForEach(records) { record in
                historyRow(for: record)
            }
        }
        .padding(.vertical, Theme.Spacing.small)
    }

    private func historyRow(for record: TaskHistoryRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(record.title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.Colors.primaryText)
                    .lineLimit(2)
                Spacer()
                Text(Self.timeFormatter.string(from: record.occurredAt))
                    .font(.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }

            statusBadge(for: record)

            HStack(spacing: 12) {
                Label("\(record.durationMinutes) 分钟", systemImage: "timer")
                Label("番茄 \(record.pomodoroCount)", systemImage: "flame.fill")
            }
            .font(.footnote.weight(.semibold))
            .foregroundColor(Theme.Colors.secondaryText)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.Colors.surface.opacity(0.9))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.Colors.elevatedSurface.opacity(0.4), lineWidth: 1)
        )
    }

    private func taskRow(for task: AuroraTask) -> some View {
        TaskRowWithLongPress(
            task: task,
            isPomodoroEnabled: tasksViewModel.isPomodoroEnabled,
            onTap: { triggerTaskAction(for: task) },
            onDelete: { 
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    tasksViewModel.removeTask(task)
                }
            }
        )
    }
}

// MARK: - Supporting Views
private struct TaskRowWithLongPress: View {
    let task: AuroraTask
    let isPomodoroEnabled: Bool
    let onTap: () -> Void
    let onDelete: () -> Void
    
    @State private var isLongPressing = false
    
    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            taskCheckbox
            
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(task.isCompleted ? Theme.Colors.primaryText.opacity(0.5) : Theme.Colors.primaryText)
                    .strikethrough(task.isCompleted, pattern: .solid, color: Theme.Colors.primaryText.opacity(0.3))
                    .lineLimit(2)

                Text(taskProgressLine)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Theme.Colors.secondaryText)
            }

            Spacer()

            if isLongPressing {
                deleteButton
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.Colors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Theme.Colors.primaryText.opacity(isLongPressing ? 0.2 : 0.08), lineWidth: isLongPressing ? 1 : 0.5)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if isLongPressing {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isLongPressing = false
                }
            } else {
                onTap()
            }
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isLongPressing = true
            }
        }
    }
    
    private var taskCheckbox: some View {
        ZStack {
            Circle()
                .strokeBorder(task.isCompleted ? Theme.Colors.accentColor : Color.primary.opacity(0.2), lineWidth: 2)
                .background(
                    Circle()
                        .fill(task.isCompleted ? Theme.Colors.accentColor.opacity(0.1) : Color.clear)
                )
            
            if task.isCompleted {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.Colors.accentColor)
            }
        }
        .frame(width: 22, height: 22)
    }
    
    private var deleteButton: some View {
        Button(action: {
            onDelete()
            isLongPressing = false
        }) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 28))
                .foregroundStyle(.red)
                .symbolRenderingMode(.hierarchical)
        }
        .buttonStyle(.plain)
    }
    
    private var taskProgressLine: String {
        guard isPomodoroEnabled else {
            return task.isCompleted ? "任务已完成 · 轻触重新开启" : "轻触勾选完成任务"
        }
        if task.isCompleted {
            return "已完成 · \(task.completedPomodoros) 个番茄钟"
        }
        return "\(task.completedPomodoros)/\(task.targetPomodoros) 番茄钟"
    }
}

// MARK: - ExploreView Extension
extension ExploreView {
    private var emptyTasksPlaceholder: some View {
        VStack(spacing: Theme.Spacing.small) {
            Image(systemName: "square.and.pencil")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(Theme.Colors.accent)
            Text("暂无任务")
                .font(.headline)
                .foregroundColor(Theme.Colors.primaryText)
            Text("在首页新建的任务会同步显示在这里，方便快速浏览。")
                .font(.footnote)
                .foregroundColor(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, Theme.Spacing.large)
    }

    private func statusBadge(for record: TaskHistoryRecord) -> some View {
        let colors = badgeColors(for: record.status)
        return Text(record.status.displayName)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(colors.background)
            )
            .foregroundColor(colors.foreground)
    }

    private func badgeColors(for status: TaskHistoryRecord.Status) -> (foreground: Color, background: Color) {
        switch status {
        case .completed:
            return (foreground: Color.green.opacity(0.85), background: Color.green.opacity(0.18))
        case .unfinished:
            return (foreground: Color.orange.opacity(0.85), background: Color.orange.opacity(0.18))
        }
    }

    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.medium) {
            Image(systemName: "square.and.pencil")
                .font(.system(size: 34, weight: .medium))
                .foregroundColor(Color.accentColor)
            Text("还没有番茄记录")
                .font(Theme.Fonts.title2)
                .foregroundColor(Theme.Colors.primaryText)
            Text("完成一次番茄钟或标记任务后，这里会按日期展示你的所有成绩与待完成事项。")
                .font(.footnote)
                .foregroundColor(Theme.Colors.secondaryText)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Theme.Spacing.large)
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private func triggerTaskAction(for task: AuroraTask) {
        if task.isCompleted {
            tasksViewModel.reopenTask(task)
            return
        }

        if tasksViewModel.isPomodoroEnabled {
            pomodoroTaskID = task.id
            return
        }

        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            tasksViewModel.markTaskCompletedManually(task)
        }
    }

    private func binding(for id: UUID) -> Binding<AuroraTask>? {
        guard let task = tasksViewModel.task(for: id) else { return nil }
        return tasksViewModel.binding(for: task)
    }
}

#Preview {
    let container = PersistenceController.inMemoryContainer()
    let context = container.viewContext
    AuroraTask.sampleData.enumerated().forEach { index, sample in
        let entity = TaskEntity(context: context)
        entity.update(from: sample)
        entity.createdAt = Date()
        entity.orderIndex = Int16(index)
    }
    try? context.save()

    let tasksViewModel = TasksViewModel(
        taskRepository: CoreDataTaskRepository(container: container),
        pomodoroRepository: CoreDataPomodoroRepository(container: container)
    )

    return NavigationView {
        ExploreView(
            viewModel: ExploreViewModel(pomodoroRepository: CoreDataPomodoroRepository(container: container)),
            tasksViewModel: tasksViewModel
        )
    }
}

import SwiftUI

struct HomeView: View {

    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var tasksViewModel: TasksViewModel
    let pricingConfiguration: TemplatePricingConfiguration?
    let subscriptionStatus: SubscriptionStatus
    let onUpgrade: () -> Void

    @State private var activeSheet: ActiveSheet?
    @State private var pomodoroTaskID: UUID?
    @State private var activeCardInfo: CardInfo?
    @State private var creationTitle: String = ""
    @State private var creationFocusMinutes: Int = 25
    @State private var creationTargetPomodoros: Int = 1
    @FocusState private var isCreationTitleFocused: Bool

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    tasksSection
                    if let configuration = pricingConfiguration,
                       let primary = primaryPricingPlan(for: configuration) {
                        pricingStatusCard(for: configuration, primaryPlan: primary)
                    }
                    ForEach(viewModel.sections) { section in
                        sectionView(section)
                    }
                }
                .padding(.horizontal, Theme.Spacing.large)
                .padding(.vertical, Theme.Spacing.xlarge)
            }
            .background(Theme.Colors.background)
            .blur(radius: shouldLockContent ? 2 : 0)
            .allowsHitTesting(!shouldLockContent)

            if let configuration = pricingConfiguration,
               let primary = primaryPricingPlan(for: configuration),
               shouldLockContent {
                lockedOverlay(for: configuration, primaryPlan: primary)
                    .transition(.opacity.combined(with: .scale))
                    .padding(.horizontal, Theme.Spacing.large)
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.88), value: shouldLockContent)
        .background(Theme.Colors.background)
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .newTask:
                newTaskSheet
            }
        }
        .onAppear {
            viewModel.refresh(with: tasksViewModel.tasks)
        }
        .onReceive(tasksViewModel.$tasks) { tasks in
            viewModel.refresh(with: tasks)
        }
        .sheet(item: $activeCardInfo) { info in
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(info.title)
                            .font(.title3.weight(.semibold))
                        switch info.content {
                        case .message(let message):
                            Text(message)
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        case .tasks(let tasks):
                            if tasks.isEmpty {
                                Text("今天所有任务都已经完成，干得漂亮！")
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                            } else {
                                VStack(alignment: .leading, spacing: 14) {
                                    ForEach(tasks) { task in
                                        Button {
                                            activeCardInfo = nil
                                            triggerTaskAction(for: task)
                                        } label: {
                                            taskDetailCard(for: task)
                                            .padding(12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .fill(Theme.Colors.elevatedSurface.opacity(0.9))
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
                .navigationTitle(info.title)
                .toolbar {
#if os(iOS) || os(tvOS)
                    ToolbarItem(placement: .cancellationAction) {
                        Button("完成") { activeCardInfo = nil }
                    }
#endif
                }
            }
            .presentationDetents([.medium, .large])
        }
        .navigationDestination(item: $pomodoroTaskID) { taskID in
            if let binding = binding(for: taskID) {
                PomodoroTimerPage(task: binding) { result in
                    let taskSnapshot = binding.wrappedValue
                    switch result {
                    case .completed(let minutes):
                        tasksViewModel.markTaskCompleted(taskSnapshot, minutes: minutes)
                    case .unfinished(let minutes):
                        tasksViewModel.recordUnfinishedSession(for: taskSnapshot, minutes: minutes)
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
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tasksViewModel.isPomodoroEnabled ? "今日番茄清单" : "今日任务清单")
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.Colors.primaryText)
                    Text(tasksViewModel.isPomodoroEnabled ? "先写下想完成的事，再用番茄钟推进进度。" : "写下想完成的事，轻点即可标记完成。")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
                Spacer()
                Button(action: { activeSheet = .newTask }) {
                    Label("新建任务", systemImage: "plus.circle.fill")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.Colors.accentColor)
            }

            if tasksViewModel.tasks.isEmpty {
                emptyTaskState
            } else {
                LazyVStack(spacing: 14) {
                    ForEach(tasksViewModel.tasks) { task in
                        HomeTaskRow(
                            task: task,
                            isPomodoroEnabled: tasksViewModel.isPomodoroEnabled,
                            isHighlighted: tasksViewModel.lastCompletedTaskID == task.id,
                            onToggle: { handleTaskSelection(task) },
                            onClearHighlight: { tasksViewModel.clearCompletionFlag(for: task) },
                            onDelete: {
                                tasksViewModel.removeTask(task)
                            }
                        )
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)
                        ))
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                tasksViewModel.removeTask(task)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.Colors.surface)
        )
    }

    private var emptyTaskState: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("今天还没有任务")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.Colors.primaryText)
            Text("点击右上角的“新建任务”，为你的番茄钟安排第一件事吧。")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.Colors.secondaryText)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Theme.Colors.secondaryText.opacity(0.18), lineWidth: 1.2)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Theme.Colors.elevatedSurface.opacity(0.65))
                )
        )
    }

    private func sectionView(_ section: HomeViewModel.Section) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(section.title)
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.primaryText)
                if let subtitle = section.subtitle {
                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
            }

            LazyVStack(spacing: 12) {
                ForEach(section.cards) { card in
                    cardView(card)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.Colors.surface)
        )
    }

    private func cardView(_ card: HomeViewModel.Card) -> some View {
        Button(action: { handleCardTap(card) }) {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: card.icon)
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .foregroundStyle(accentGradient(for: card.accent))
                    .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 6) {
                    Text(card.title)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.Colors.primaryText)
                    Text(card.subtitle)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                }

                Spacer()

                if card.action.hasInteraction {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText.opacity(0.6))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Theme.Colors.elevatedSurface)
            )
        }
        .buttonStyle(.plain)
    }

    private var newTaskSheet: some View {
        NavigationStack {
            Form {
                Section(header: Text("任务内容")) {
                    TextField("例如：整理会议纪要", text: $creationTitle)
                        .focused($isCreationTitleFocused)
                }

                Section(header: Text("计划专注时长"), footer: Text("建议控制在 25-45 分钟之间，保持节奏。")) {
                    Stepper(value: $creationFocusMinutes, in: 5...120, step: 5) {
                        Text("\(creationFocusMinutes) 分钟")
                    }
                }

                Section(header: Text("预计番茄数量"), footer: Text("完成预估次数后我们会自动勾选任务，仍可随时手动调整。")) {
                    Stepper(value: $creationTargetPomodoros, in: 1...12) {
                        Text("\(creationTargetPomodoros) 次番茄")
                    }
                }
            }
            .navigationTitle("新建任务")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        resetCreationForm()
                        activeSheet = nil
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        createTask()
                    }
                    .disabled(!isCreationValid)
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    isCreationTitleFocused = true
                }
            }
        }
    }

    private func accentGradient(for accent: HomeViewModel.Card.Accent) -> LinearGradient {
        switch accent {
        case .blue:
            return viewModel.activeTheme.gradient
        case .green:
            return LinearGradient(colors: [viewModel.activeTheme.primaryColor.opacity(0.85), Color(hex: "#27AE60")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .orange:
            return LinearGradient(colors: [viewModel.activeTheme.primaryColor.opacity(0.8), Color(hex: "#FF7E5F")], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .purple:
            return LinearGradient(colors: [viewModel.activeTheme.primaryColor, viewModel.activeTheme.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .pink:
            return LinearGradient(colors: [viewModel.activeTheme.secondaryColor, Color(hex: "#FAD0C4")], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    private var shouldLockContent: Bool {
        guard let configuration = pricingConfiguration,
              primaryPricingPlan(for: configuration) != nil else { return false }
        return !subscriptionStatus.isActive
    }

    private func primaryPricingPlan(for configuration: TemplatePricingConfiguration) -> TemplatePricingPlan? {
        configuration.defaultPlan ?? configuration.plans.first
    }

    private func additionalPlans(for configuration: TemplatePricingConfiguration, excluding plan: TemplatePricingPlan) -> [TemplatePricingPlan] {
        configuration.plans.filter { $0.id != plan.id }
    }

    private func pricingStatusCard(for configuration: TemplatePricingConfiguration, primaryPlan: TemplatePricingPlan) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if subscriptionStatus.isActive {
                Text("高级模板已解锁 ✅")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.primaryText)

                Text("当前默认方案：\(primaryPlan.billingCycle.displayName) · \(priceLine(for: primaryPlan))。祝你创作顺利！")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText)
            } else {
                Text("高级模板已准备就绪 🪄")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.primaryText)

                Text("解锁即可使用完整体验（自动化、序列动作等高级功能）。")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText)

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(priceLine(for: primaryPlan))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.Colors.accent)

                    Text(primaryPlan.billingCycle.displayName)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                }

                Button(action: onUpgrade) {
                    Text("立即解锁高级功能")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.Colors.accentColor)
            }

            let otherPlans = additionalPlans(for: configuration, excluding: primaryPlan)
            if !otherPlans.isEmpty {
                Divider()
                    .padding(.vertical, 6)

                Text("其他可选方案")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(otherPlans) { plan in
                        Text("• \(plan.billingCycle.displayName)：\(priceLine(for: plan))")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.Colors.secondaryText.opacity(0.85))
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.Colors.surface)
                .shadow(color: Color.black.opacity(0.12), radius: 20, x: 0, y: 12)
        )
    }

    private func lockedOverlay(for configuration: TemplatePricingConfiguration, primaryPlan: TemplatePricingPlan) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.shield")
                .font(.system(size: 40, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.Colors.accent)

            Text("订阅即可解锁模板")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.Colors.primaryText)

            Text("默认方案为 \(primaryPlan.billingCycle.displayName) · \(priceLine(for: primaryPlan))。解锁后即可体验所有内容。")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.Colors.secondaryText)

            let otherPlans = additionalPlans(for: configuration, excluding: primaryPlan)
            if !otherPlans.isEmpty {
                VStack(alignment: .center, spacing: 6) {
                    Text("还提供以下选项：")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                    ForEach(otherPlans) { plan in
                        Text("· \(plan.billingCycle.displayName) · \(priceLine(for: plan))")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.Colors.secondaryText.opacity(0.85))
                    }
                }
            }

            Button(action: onUpgrade) {
                Text("查看付费方案")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 36)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.Colors.accentColor)

            Button(action: onUpgrade) {
                Text("我已有序列号，去激活")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
            }
            .tint(Theme.Colors.secondaryText)
        }
        .padding(.vertical, 48)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.18), radius: 30, x: 0, y: 18)
        )
        .padding(.top, 120)
    }

    private func priceLine(for plan: TemplatePricingPlan) -> String {
        let formatted = String(format: "%.2f", plan.amount)
        return "\(plan.currency.symbol)\(formatted)"
    }

    private func handleTaskSelection(_ task: AuroraTask) {
        triggerTaskAction(for: task)
    }

    private func binding(for id: UUID) -> Binding<AuroraTask>? {
        guard let task = tasksViewModel.task(for: id) else { return nil }
        return tasksViewModel.binding(for: task)
    }

    private func createTask() {
        guard isCreationValid else { return }
        let title = creationTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        tasksViewModel.addTask(
            title: title,
            focusMinutes: creationFocusMinutes,
            targetPomodoros: creationTargetPomodoros
        )
        resetCreationForm()
        activeSheet = nil
    }

    private func resetCreationForm() {
        creationTitle = ""
        creationFocusMinutes = 25
        creationTargetPomodoros = 1
        isCreationTitleFocused = false
    }

    private var isCreationValid: Bool {
        !creationTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && creationTargetPomodoros >= 1
    }

    private func handleCardTap(_ card: HomeViewModel.Card) {
        switch card.action {
        case .openTask(let taskID):
            if let task = tasksViewModel.task(for: taskID) {
                triggerTaskAction(for: task)
            } else {
                activeCardInfo = CardInfo(
                    title: "任务不存在",
                    content: .message("该任务可能已经完成或被删除，请刷新列表后重试。")
                )
            }
        case .showInfo(let title, let message):
            activeCardInfo = CardInfo(title: title, content: .message(message))
        case .showPendingTasks(let tasks):
            activeCardInfo = CardInfo(title: "待办任务", content: .tasks(tasks))
        case .none:
            break
        }
    }

    private func taskDetailCard(for task: AuroraTask) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(task.title)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.Colors.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(taskDetailText(for: task))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func taskDetailText(for task: AuroraTask) -> String {
        guard tasksViewModel.isPomodoroEnabled else {
            return task.isCompleted ? "任务已完成 · 可重新开启" : "轻触勾选完成任务"
        }

        let remaining = max(task.targetPomodoros - task.completedPomodoros, 0)
        let progress = "\(min(task.completedPomodoros, task.targetPomodoros))/\(task.targetPomodoros)"
        let focus = "\(task.focusDurationMinutes) 分钟 / 次"

        return remaining > 0
            ? "番茄进度 \(progress)，还差 \(remaining) 次 · \(focus)"
            : "即将完成 · \(focus)"
    }

    private func triggerTaskAction(for task: AuroraTask) {
        if task.isCompleted {
            tasksViewModel.reopenTask(task)
        } else if tasksViewModel.isPomodoroEnabled {
            pomodoroTaskID = task.id
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                tasksViewModel.markTaskCompletedManually(task)
            }
        }
    }
}

private extension HomeView {
    enum ActiveSheet: Identifiable {
        case newTask

        var id: String {
            "newTask"
        }
    }

    struct CardInfo: Identifiable {
        enum Content {
            case message(String)
            case tasks([AuroraTask])
        }

        let id = UUID()
        let title: String
        let content: Content
    }
}

private struct HomeTaskRow: View {
    let task: AuroraTask
    let isPomodoroEnabled: Bool
    let isHighlighted: Bool
    let onToggle: () -> Void
    let onClearHighlight: () -> Void
    let onDelete: () -> Void
    
    @State private var isLongPressing = false

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            checkboxButton
            
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(task.isCompleted ? Color.primary.opacity(0.4) : Color.primary)
                    .strikethrough(task.isCompleted, pattern: .solid, color: Color.primary.opacity(0.3))
                    .lineLimit(2)
                
                Text(taskProgressText)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color.secondary)
            }
            
            Spacer()
            
            if isLongPressing {
                deleteButton
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(borderColor, lineWidth: isLongPressing ? 1 : 0.5)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if !isLongPressing {
                handleTap()
            }
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isLongPressing = true
            }
        }
        .onChange(of: task.isCompleted) { isCompleted in
            handleCompletionChange(isCompleted)
        }
    }

    private var checkboxButton: some View {
        Button(action: handleTap) {
            ZStack {
                Circle()
                    .strokeBorder(task.isCompleted ? Theme.Colors.accentColor : Color.primary.opacity(0.25), lineWidth: 2)
                    .background(
                        Circle()
                            .fill(task.isCompleted ? Theme.Colors.accentColor : Color.clear)
                    )
                
                if task.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .frame(width: 24, height: 24)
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
                .foregroundStyle(.red)
                .symbolRenderingMode(.hierarchical)
        }
        .buttonStyle(.plain)
    }
    
    private var backgroundColor: Color {
        if isHighlighted {
            return Theme.Colors.accentColor.opacity(0.05)
        }
        #if canImport(UIKit)
        return Color(uiColor: .systemBackground)
        #elseif canImport(AppKit)
        return Color(nsColor: .windowBackgroundColor)
        #else
        return Color.white
        #endif
    }
    
    private var borderColor: Color {
        if isHighlighted {
            return Theme.Colors.accentColor.opacity(0.2)
        }
        return Color.primary.opacity(0.08)
    }
    
    private var taskProgressText: String {
        guard isPomodoroEnabled else {
            return task.isCompleted ? "任务已完成 · 轻触可重新开启" : "轻触勾选完成任务"
        }
        let progress = "\(min(task.completedPomodoros, task.targetPomodoros))/\(task.targetPomodoros)"
        return "番茄 \(progress) · \(task.focusDurationMinutes)分钟"
    }

    private var completedTimestamp: String? {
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            onClearHighlight()
        }
    }
}

#Preview {
    let viewModel = HomeViewModel()
    let templatePack = StaticTemplatePackRepository().template(for: .todo)
    viewModel.applyTemplateContext(templatePack: templatePack, preference: nil)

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
    viewModel.refresh(with: tasksViewModel.tasks)

    let previewConfiguration = TemplatePricingConfiguration(
        currency: .cny,
        plans: [
            TemplatePricingPlan(amount: 18, currency: .cny, billingCycle: .monthly),
            TemplatePricingPlan(amount: 168, currency: .cny, billingCycle: .yearly),
            TemplatePricingPlan(amount: 299, currency: .cny, billingCycle: .oneTime)
        ],
        defaultCycle: .yearly
    )

    return HomeView(
        viewModel: viewModel,
        tasksViewModel: tasksViewModel,
        pricingConfiguration: previewConfiguration,
        subscriptionStatus: .notSubscribed,
        onUpgrade: {}
    )
}

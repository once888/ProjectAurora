import Combine
import Foundation
import SwiftUI

@MainActor
final class TasksViewModel: ObservableObject {
    @Published private(set) var tasks: [AuroraTask] = []
    @Published var lastCompletedTaskID: UUID?
    @Published private(set) var isPomodoroEnabled: Bool = true

    private let taskRepository: TaskRepository
    private let pomodoroRepository: PomodoroRepository
    private let referenceDate: Date
    private var cancellables = Set<AnyCancellable>()
    private var didSeedDefaults = false

    init(
        taskRepository: TaskRepository = CoreDataTaskRepository(),
        pomodoroRepository: PomodoroRepository = CoreDataPomodoroRepository(),
        referenceDate: Date = Date()
    ) {
        self.taskRepository = taskRepository
        self.pomodoroRepository = pomodoroRepository
        self.referenceDate = referenceDate

        taskRepository.tasksPublisher(for: referenceDate)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tasks in
                guard let self else { return }
                if tasks.isEmpty && !didSeedDefaults {
                    seedDefaultTasks()
                } else {
                    self.tasks = tasks
                }
            }
            .store(in: &cancellables)
    }

    func updatePomodoroEnabled(_ isEnabled: Bool) {
        guard isPomodoroEnabled != isEnabled else { return }
        isPomodoroEnabled = isEnabled
    }

    func markTaskCompleted(_ task: AuroraTask, minutes: Int) {
        Task {
            let nextCount = task.completedPomodoros + 1
            try? await taskRepository.recordPomodoro(taskID: task.id, minutes: minutes, markCompleted: true)
            let record = TaskHistoryRecord(
                taskID: task.id,
                title: task.title,
                occurredAt: Date(),
                durationMinutes: minutes,
                pomodoroCount: nextCount,
                status: .completed
            )
            try? await pomodoroRepository.recordSession(record)
            await MainActor.run {
                lastCompletedTaskID = task.id
            }
        }
    }

    func markTaskCompletedManually(_ task: AuroraTask) {
        guard !task.isCompleted else { return }
        Task {
            var updated = task
            updated.isCompleted = true
            updated.completedAt = Date()
            try? await taskRepository.update(task: updated)
            await MainActor.run {
                lastCompletedTaskID = task.id
            }
        }
    }

    func reopenTask(_ task: AuroraTask) {
        Task {
            try? await taskRepository.reopen(taskID: task.id)
            await MainActor.run {
                if lastCompletedTaskID == task.id {
                    lastCompletedTaskID = nil
                }
            }
        }
    }

    func updateFocusDuration(for task: AuroraTask, minutes: Int) {
        var updated = task
        updated.focusDurationMinutes = max(5, minutes)
        Task {
            try? await taskRepository.update(task: updated)
        }
    }

    func addTask(title: String, focusMinutes: Int = 25, targetPomodoros: Int = 1) {
        Task {
            try? await taskRepository.addTask(
                title: title,
                focusMinutes: focusMinutes,
                targetPomodoros: max(1, targetPomodoros),
                date: referenceDate
            )
        }
    }

    func removeTask(_ task: AuroraTask) {
        Task {
            do {
                try await taskRepository.delete(taskID: task.id)
                await MainActor.run {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        tasks.removeAll { $0.id == task.id }
                    }
                    if lastCompletedTaskID == task.id {
                        lastCompletedTaskID = nil
                    }
                }
            } catch {
                #if DEBUG
                print("⚠️ Failed to delete task \(task.id): \(error)")
                #endif
            }
        }
    }

    func clearCompletionFlag(for task: AuroraTask) {
        guard lastCompletedTaskID == task.id else { return }
        lastCompletedTaskID = nil
    }

    func recordUnfinishedSession(for task: AuroraTask, minutes: Int) {
        Task {
            let nextCount = task.completedPomodoros + 1
            let reachedTarget = nextCount >= task.targetPomodoros
            try? await taskRepository.recordPomodoro(taskID: task.id, minutes: minutes, markCompleted: reachedTarget)
            let record = TaskHistoryRecord(
                taskID: task.id,
                title: task.title,
                occurredAt: Date(),
                durationMinutes: max(5, minutes),
                pomodoroCount: nextCount,
                status: reachedTarget ? .completed : .unfinished
            )
            try? await pomodoroRepository.recordSession(record)
            if reachedTarget {
                await MainActor.run {
                    lastCompletedTaskID = task.id
                }
            }
        }
    }

    func task(for id: UUID) -> AuroraTask? {
        tasks.first { $0.id == id }
    }

    func binding(for task: AuroraTask) -> Binding<AuroraTask> {
        Binding<AuroraTask>(
            get: { [weak self] in
                self?.task(for: task.id) ?? task
            },
            set: { [weak self] updated in
                guard let self else { return }
                Task {
                    try? await self.taskRepository.update(task: updated)
                }
            }
        )
    }
}

private extension TasksViewModel {
    func seedDefaultTasks() {
        didSeedDefaults = true
        Task {
            for task in AuroraTask.sampleData {
                try? await taskRepository.addTask(
                    title: task.title,
                    focusMinutes: task.focusDurationMinutes,
                    targetPomodoros: task.targetPomodoros,
                    date: referenceDate
                )
            }
        }
    }
}

// ViewModels/TaskViewModel.swift
// Central ViewModel holding all tasks, schedule, and analytics state.
// Views bind to @Published properties; logic stays here, never in Views.

import Foundation
import Combine
import SwiftUI

@MainActor
final class TaskViewModel: ObservableObject {

    // MARK: - Published State
    @Published var tasks: [StudyTask] = []
    @Published var schedule: [ScheduledDay] = []
    @Published var subjectAnalytics: [SubjectAnalytics] = []
    @Published var weeklyHours: [(day: String, hours: Double)] = []
    @Published var readinessScore: Double = 0.0
    @Published var isGeneratingPlan: Bool = false

    // MARK: - Services
    private let schedulingService = SchedulingService()
    private let analyticsService  = AnalyticsService()
    private let storage           = StorageService.shared

    // MARK: - Computed helpers
    var todayTasks: [StudyTask] {
        tasks.filter {
            guard let scheduled = $0.scheduledDate else { return false }
            return Calendar.current.isDateInToday(scheduled)
        }
    }

    var completedToday: Int {
        todayTasks.filter { $0.status == .completed }.count
    }

    var studyTimeToday: Double {
        todayTasks.filter { $0.status == .completed }.reduce(0) { $0 + $1.estimatedHours }
    }

    var todayProgressPercentage: Double {
        guard !todayTasks.isEmpty else { return 0 }
        return Double(completedToday) / Double(todayTasks.count)
    }

    var upcomingDeadlines: [StudyTask] {
        tasks
            .filter { $0.status != .completed }
            .sorted { $0.deadline < $1.deadline }
            .prefix(5)
            .map { $0 }
    }

    var weakAreas: [String] {
        analyticsService.weakAreas(from: subjectAnalytics)
    }

    var overallCompletion: Double {
        analyticsService.overallCompletion(from: tasks)
    }

    // MARK: - Init
    init() {
        loadData()
    }

    // MARK: - Data Loading

    private func loadData() {
        tasks = storage.loadTasks()
        refreshDerivedState()
    }

    /// Recomputes schedule, analytics, and readiness from current tasks.
    func refreshDerivedState() {
        schedule        = schedulingService.generateSchedule(for: tasks)
        subjectAnalytics = analyticsService.subjectAnalytics(from: tasks)
        weeklyHours     = analyticsService.weeklyHours(from: tasks)
        readinessScore  = schedulingService.readinessScore(for: tasks)
        storage.saveTasks(tasks)
    }

    // MARK: - Task Operations

    func addTask(_ task: StudyTask) {
        tasks.append(task)
        NotificationService.shared.scheduleReminder(for: task)
        refreshDerivedState()
    }

    func toggleCompletion(taskID: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        if tasks[index].status == .completed {
            tasks[index].status = .pending
            tasks[index].completedAt = nil
        } else {
            tasks[index].status = .completed
            tasks[index].completedAt = Date()
        }
        withAnimation(.spring(response: 0.4)) {
            refreshDerivedState()
        }
    }

    func deleteTask(id: UUID) {
        tasks.removeAll { $0.id == id }
        NotificationService.shared.cancelReminder(for: id)
        refreshDerivedState()
    }

    /// Adaptive reschedule: moves a missed task forward and boosts priority.
    func rescheduleTask(id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        schedulingService.reschedule(task: &tasks[index], existingSchedule: &schedule)
        storage.saveTasks(tasks)
    }

    // MARK: - Generate Plan (async for loading state)

    func generatePlan(for newTask: StudyTask) async {
        isGeneratingPlan = true
        // Simulate a brief "thinking" moment for UX polish
        try? await Task.sleep(nanoseconds: 600_000_000) // 0.6s
        addTask(newTask)
        isGeneratingPlan = false
    }

    // MARK: - Reset Demo
    func resetToSampleData() {
        storage.clearAll()
        tasks = SampleData.tasks
        refreshDerivedState()
    }
}

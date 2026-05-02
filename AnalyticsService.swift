// Services/AnalyticsService.swift
// Computes per-subject analytics, weekly trends, and weak-area insights.

import Foundation

final class AnalyticsService {

    // MARK: - Subject Analytics

    func subjectAnalytics(from tasks: [StudyTask]) -> [SubjectAnalytics] {
        // Group tasks by subject name
        let grouped = Dictionary(grouping: tasks, by: \.subject)

        return grouped.map { subject, tasks in
            let completed = tasks.filter { $0.status == .completed }
            return SubjectAnalytics(
                subject: subject,
                totalTasks: tasks.count,
                completedTasks: completed.count,
                totalHours: tasks.reduce(0) { $0 + $1.estimatedHours },
                completedHours: completed.reduce(0) { $0 + $1.estimatedHours }
            )
        }
        .sorted { $0.completionPercentage < $1.completionPercentage } // weakest first
    }

    // MARK: - Weekly Study Hours

    /// Returns an array of (dayName, hours) for the past 7 days.
    func weeklyHours(from tasks: [StudyTask]) -> [(day: String, hours: Double)] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"

        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: -6 + offset, to: Date())!
            let dayStart = calendar.startOfDay(for: date)
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!

            let hours = tasks
                .filter { $0.status == .completed }
                .filter {
                    guard let completedAt = $0.completedAt else { return false }
                    return completedAt >= dayStart && completedAt < dayEnd
                }
                .reduce(0) { $0 + $1.estimatedHours }

            return (formatter.string(from: date), hours)
        }
    }

    // MARK: - Weak Area Insights

    /// Returns subjects where completion rate is below 50%.
    func weakAreas(from analytics: [SubjectAnalytics]) -> [String] {
        analytics
            .filter { $0.completionPercentage < 0.5 && $0.totalTasks > 0 }
            .map { $0.subject }
    }

    // MARK: - Overall Completion

    func overallCompletion(from tasks: [StudyTask]) -> Double {
        guard !tasks.isEmpty else { return 0 }
        let done = tasks.filter { $0.status == .completed }.count
        return Double(done) / Double(tasks.count)
    }
}

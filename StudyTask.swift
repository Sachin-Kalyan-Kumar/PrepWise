// Models/StudyTask.swift
// Core data models for PrepWise.

import Foundation
import SwiftUI

// MARK: - Difficulty Level
enum Difficulty: String, Codable, CaseIterable {
    case easy   = "Easy"
    case medium = "Medium"
    case hard   = "Hard"

    /// Numeric weight used in the scheduling algorithm.
    var weight: Double {
        switch self {
        case .easy:   return 1.0
        case .medium: return 1.5
        case .hard:   return 2.0
        }
    }

    var color: Color {
        switch self {
        case .easy:   return .green
        case .medium: return Color.orange
        case .hard:   return .red
        }
    }

    var icon: String {
        switch self {
        case .easy:   return "tortoise.fill"
        case .medium: return "hare.fill"
        case .hard:   return "bolt.fill"
        }
    }
}

// MARK: - Task Status
enum TaskStatus: String, Codable {
    case pending    = "Pending"
    case inProgress = "In Progress"
    case completed  = "Completed"
    case overdue    = "Overdue"

    var color: Color {
        switch self {
        case .pending:    return .blue
        case .inProgress: return Color.orange
        case .completed:  return .green
        case .overdue:    return .red
        }
    }
}

// MARK: - Study Task
struct StudyTask: Identifiable, Codable {
    var id: UUID = UUID()
    var subject: String
    var topic: String
    var difficulty: Difficulty
    var deadline: Date
    var estimatedHours: Double
    var status: TaskStatus = .pending
    var completedAt: Date?
    var scheduledDate: Date?
    var priorityScore: Double = 0.0

    /// Whether the task is past its deadline and not completed.
    var isOverdue: Bool {
        status != .completed && deadline < Date()
    }

    /// Remaining days until deadline.
    var daysUntilDeadline: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
    }

    /// Accent color based on urgency/status.
    var accentColor: Color {
        if status == .completed { return .green }
        if isOverdue { return .red }
        if daysUntilDeadline <= 3 { return Color.orange }
        return Color("Indigo") // custom asset, falls back gracefully
    }
}

// MARK: - Scheduled Day
/// Groups tasks assigned to a specific calendar date.
struct ScheduledDay: Identifiable {
    var id: Date { date }
    var date: Date
    var tasks: [StudyTask]

    var totalHours: Double {
        tasks.reduce(0) { $0 + $1.estimatedHours }
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
}

// MARK: - Subject Analytics
struct SubjectAnalytics: Identifiable {
    var id: String { subject }
    var subject: String
    var totalTasks: Int
    var completedTasks: Int
    var totalHours: Double
    var completedHours: Double

    var completionPercentage: Double {
        guard totalTasks > 0 else { return 0 }
        return Double(completedTasks) / Double(totalTasks)
    }
}

// MARK: - Pomodoro Session
struct PomodoroSession: Identifiable {
    var id = UUID()
    var subject: String
    var startedAt: Date
    var completedAt: Date?
    var durationMinutes: Int = 25

    var isCompleted: Bool { completedAt != nil }
}

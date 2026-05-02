// Services/SchedulingService.swift
// ─────────────────────────────────────────────────────────────────
// PrepWise Intelligent Scheduling Engine
//
// ALGORITHM OVERVIEW
// ──────────────────
// Given a list of StudyTasks, the engine:
//
//  1. Calculates days remaining until each task's deadline.
//  2. Assigns a PRIORITY SCORE:
//        priority = (1 / max(daysLeft, 1)) * 10  +  difficulty.weight * 2
//     A task due tomorrow with Hard difficulty scores highest.
//
//  3. Sorts tasks by priority (highest first).
//
//  4. Distributes each task's estimatedHours across available days
//     before its deadline, respecting a per-day cap (dailyHourLimit).
//
//  5. Returns an array of ScheduledDay objects ready for display.
//
// ADAPTIVE RESCHEDULING
// ─────────────────────
// If a task is not completed by its scheduled date:
//  - It is moved to the next available day.
//  - Its priority score is boosted by +1.5 per day missed.
//  - The remaining schedule is recalculated.
// ─────────────────────────────────────────────────────────────────

import Foundation

final class SchedulingService {

    // Maximum study hours allowed per calendar day.
    var dailyHourLimit: Double = 6.0

    // Days of the week available for study (1=Sun … 7=Sat, using Calendar.weekday).
    var studyDays: Set<Int> = [2, 3, 4, 5, 6] // Mon–Fri by default

    // MARK: - Public API

    /// Generates a full schedule from a list of tasks.
    func generateSchedule(for tasks: [StudyTask]) -> [ScheduledDay] {
        let scoredTasks = assignPriorityScores(to: tasks)
            .sorted { $0.priorityScore > $1.priorityScore }

        var dayBuckets: [Date: [StudyTask]] = [:]
        var dayHoursUsed: [Date: Double] = [:]

        for task in scoredTasks {
            guard task.status != .completed else { continue }
            let availableDays = availableStudyDays(from: Date(), upTo: task.deadline)

            var hoursRemaining = task.estimatedHours

            for day in availableDays {
                if hoursRemaining <= 0 { break }
                let used = dayHoursUsed[day] ?? 0.0
                let capacity = dailyHourLimit - used
                if capacity <= 0 { continue }

                let allocated = min(hoursRemaining, capacity)
                hoursRemaining -= allocated
                dayHoursUsed[day, default: 0] += allocated

                // Create a slot with adjusted estimated hours
                var slot = task
                slot.scheduledDate = day
                slot.estimatedHours = allocated
                dayBuckets[day, default: []].append(slot)
            }
        }

        // Build and return sorted ScheduledDay objects.
        return dayBuckets
            .sorted { $0.key < $1.key }
            .map { ScheduledDay(date: $0.key, tasks: $0.value) }
    }

    /// Reschedules a missed task: bumps priority and finds next open slot.
    func reschedule(task: inout StudyTask, existingSchedule: inout [ScheduledDay]) {
        // Boost priority score for the missed task
        task.priorityScore += 1.5
        task.deadline = Calendar.current.date(byAdding: .day, value: 1, to: task.deadline) ?? task.deadline

        // Regenerate full schedule with updated task list
        let allTasks = existingSchedule.flatMap(\.tasks) + [task]
        existingSchedule = generateSchedule(for: allTasks)
    }

    // MARK: - Readiness Score

    /// Returns exam readiness as a value 0.0–1.0.
    /// Based on: % tasks completed + time buffer remaining.
    func readinessScore(for tasks: [StudyTask]) -> Double {
        guard !tasks.isEmpty else { return 0.0 }

        let completed = tasks.filter { $0.status == .completed }.count
        let completionRatio = Double(completed) / Double(tasks.count)

        // Penalise if any task is overdue
        let overdueCount = tasks.filter { $0.isOverdue }.count
        let overduePenalty = Double(overdueCount) * 0.05

        return max(0, min(1.0, completionRatio - overduePenalty))
    }

    // MARK: - Private Helpers

    private func assignPriorityScores(to tasks: [StudyTask]) -> [StudyTask] {
        tasks.map { task in
            var t = task
            let daysLeft = max(1, t.daysUntilDeadline)
            // Core formula: urgency + difficulty weight
            t.priorityScore = (1.0 / Double(daysLeft)) * 10.0 + t.difficulty.weight * 2.0
            return t
        }
    }

    /// Returns all valid study days (per studyDays set) from `start` up to and including `end`.
    private func availableStudyDays(from start: Date, upTo end: Date) -> [Date] {
        var days: [Date] = []
        let calendar = Calendar.current
        var current = calendar.startOfDay(for: start)
        let endDay = calendar.startOfDay(for: end)

        // Walk day by day
        while current <= endDay {
            let weekday = calendar.component(.weekday, from: current)
            if studyDays.contains(weekday) {
                days.append(current)
            }
            current = calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        return days
    }
}

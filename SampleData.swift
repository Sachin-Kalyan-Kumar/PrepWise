// Utils/SampleData.swift
// Pre-loaded demo data so the app looks complete from first launch.

import Foundation

enum SampleData {
    static var tasks: [StudyTask] {
        let cal = Calendar.current
        let today = Date()

        func daysAhead(_ n: Int) -> Date {
            cal.date(byAdding: .day, value: n, to: today)!
        }

        func daysPast(_ n: Int) -> Date {
            cal.date(byAdding: .day, value: -n, to: today)!
        }

        return [
            // Overdue — should trigger adaptive rescheduling
            StudyTask(
                subject: "Mathematics",
                topic: "Differential Equations",
                difficulty: .hard,
                deadline: daysAhead(2),
                estimatedHours: 2.0,
                status: .overdue,
                scheduledDate: daysPast(1),
                priorityScore: 9.5
            ),

            // High priority — due soon
            StudyTask(
                subject: "Data Structures",
                topic: "Graphs — BFS & DFS",
                difficulty: .medium,
                deadline: daysAhead(5),
                estimatedHours: 1.5,
                status: .pending,
                scheduledDate: today,
                priorityScore: 7.0
            ),

            // Completed task
            StudyTask(
                subject: "Mathematics",
                topic: "Integration Techniques",
                difficulty: .hard,
                deadline: daysAhead(2),
                estimatedHours: 2.5,
                status: .completed,
                completedAt: daysPast(1),
                scheduledDate: daysPast(1),
                priorityScore: 8.8
            ),

            // Normal pace
            StudyTask(
                subject: "Physics",
                topic: "Electrostatics — Gauss Law",
                difficulty: .medium,
                deadline: daysAhead(12),
                estimatedHours: 1.0,
                status: .pending,
                scheduledDate: today,
                priorityScore: 4.5
            ),

            StudyTask(
                subject: "Physics",
                topic: "Magnetism — Biot-Savart Law",
                difficulty: .medium,
                deadline: daysAhead(12),
                estimatedHours: 1.5,
                status: .completed,
                completedAt: daysPast(2),
                scheduledDate: daysPast(2),
                priorityScore: 4.0
            ),

            StudyTask(
                subject: "English",
                topic: "Essay Writing — Argumentative",
                difficulty: .easy,
                deadline: daysAhead(18),
                estimatedHours: 0.75,
                status: .pending,
                scheduledDate: today,
                priorityScore: 2.5
            ),

            StudyTask(
                subject: "English",
                topic: "Reading Comprehension",
                difficulty: .easy,
                deadline: daysAhead(18),
                estimatedHours: 0.5,
                status: .completed,
                completedAt: daysPast(3),
                scheduledDate: daysPast(3),
                priorityScore: 2.0
            ),

            StudyTask(
                subject: "Data Structures",
                topic: "Trees — AVL & Red-Black",
                difficulty: .hard,
                deadline: daysAhead(5),
                estimatedHours: 2.0,
                status: .pending,
                scheduledDate: daysAhead(2),
                priorityScore: 6.5
            ),

            StudyTask(
                subject: "Data Structures",
                topic: "Dynamic Programming Basics",
                difficulty: .hard,
                deadline: daysAhead(5),
                estimatedHours: 2.5,
                status: .inProgress,
                scheduledDate: daysAhead(3),
                priorityScore: 6.0
            ),

            StudyTask(
                subject: "Mathematics",
                topic: "Probability & Statistics",
                difficulty: .medium,
                deadline: daysAhead(2),
                estimatedHours: 1.5,
                status: .pending,
                scheduledDate: daysAhead(1),
                priorityScore: 8.0
            )
        ]
    }
}

// Components/TaskRowView.swift
// Reusable task row with animated checkbox, subject, topic, and duration.

import SwiftUI

struct TaskRowView: View {
    let task: StudyTask
    let onToggle: () -> Void

    @State private var checkScale: CGFloat = 1.0

    private var isDone: Bool { task.status == .completed }

    var body: some View {
        HStack(spacing: 12) {

            // MARK: Animated Checkbox
            Button(action: animatedToggle) {
                ZStack {
                    Circle()
                        .strokeBorder(isDone ? Color.prepGreen : Color.prepBorder, lineWidth: 2)
                        .background(
                            Circle().fill(isDone ? Color.prepGreen : Color.clear)
                        )
                        .frame(width: 24, height: 24)

                    if isDone {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .scaleEffect(checkScale)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isDone)
            }
            .buttonStyle(.plain)

            // MARK: Task Info
            VStack(alignment: .leading, spacing: 2) {
                Text(task.subject)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isDone ? .prepSubtext : .primary)
                    .strikethrough(isDone, color: .prepSubtext)
                    .animation(.easeInOut(duration: 0.2), value: isDone)

                Text("\(task.topic)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.prepSubtext)
                    .opacity(isDone ? 0.6 : 1.0)
            }

            Spacer()

            // MARK: Difficulty dot
            Circle()
                .fill(task.difficulty.color)
                .frame(width: 7, height: 7)

            // MARK: Duration chip
            Text(formattedDuration(task.estimatedHours))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.prepSubtext)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.prepBackground)
                .clipShape(RoundedRectangle(cornerRadius: 7))
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .opacity(isDone ? 0.65 : 1.0)
        .animation(.easeInOut(duration: 0.25), value: isDone)
    }

    private func animatedToggle() {
        // Spring bounce on the checkbox
        withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
            checkScale = 0.85
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                checkScale = 1.0
            }
        }
        onToggle()
    }

    private func formattedDuration(_ hours: Double) -> String {
        if hours < 1 {
            return "\(Int(hours * 60))m"
        }
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        return m > 0 ? "\(h)h \(m)m" : "\(h)h"
    }
}

#Preview {
    VStack {
        TaskRowView(
            task: StudyTask(
                subject: "Mathematics",
                topic: "Integration Techniques",
                difficulty: .hard,
                deadline: Date().addingTimeInterval(86400 * 3),
                estimatedHours: 2.5,
                status: .pending
            ),
            onToggle: {}
        )
        TaskRowView(
            task: StudyTask(
                subject: "Physics",
                topic: "Electrostatics",
                difficulty: .medium,
                deadline: Date().addingTimeInterval(86400 * 7),
                estimatedHours: 1.0,
                status: .completed
            ),
            onToggle: {}
        )
    }
    .padding()
}

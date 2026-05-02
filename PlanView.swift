// Views/PlanView.swift
// Smart Study Plan grouped by day with priority tags and adaptive rescheduling.

import SwiftUI

struct PlanView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @State private var showAddTask = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.prepBackground.ignoresSafeArea()

                if taskVM.schedule.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0, pinnedViews: .sectionHeaders) {
                            ForEach(taskVM.schedule) { day in
                                Section {
                                    VStack(spacing: 8) {
                                        ForEach(day.tasks) { task in
                                            PlanTaskCard(task: task) {
                                                taskVM.toggleCompletion(taskID: task.id)
                                            } onReschedule: {
                                                taskVM.rescheduleTask(id: task.id)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, Spacing.lg)
                                    .padding(.bottom, 8)
                                } header: {
                                    DayHeader(scheduledDay: day)
                                }
                            }
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Study Plan")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddTask = true }) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.prepIndigo)
                    }
                }
            }
            .sheet(isPresented: $showAddTask) {
                AddTaskView().environmentObject(taskVM)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 52))
                .foregroundColor(.prepIndigo.opacity(0.4))
            Text("No study plan yet")
                .font(.system(size: 20, weight: .bold))
            Text("Add your first task and the\nscheduling engine will plan it for you.")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.prepSubtext)
                .multilineTextAlignment(.center)
            Button("Add a Task") { showAddTask = true }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 60)
                .padding(.top, 8)
        }
        .padding(32)
    }
}

// MARK: - Day Section Header
struct DayHeader: View {
    let scheduledDay: ScheduledDay

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(scheduledDay.formattedDate)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(scheduledDay.isToday ? .prepIndigo : .primary)
                    if scheduledDay.isToday {
                        Text("TODAY")
                            .font(.system(size: 9, weight: .black))
                            .tracking(0.8)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.prepIndigo)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }
                Text(String(format: "%.1fh total", scheduledDay.totalHours))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.prepSubtext)
            }
            Spacer()
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, 10)
        .background(Color.prepBackground)
    }
}

// MARK: - Plan Task Card
struct PlanTaskCard: View {
    let task: StudyTask
    let onToggle: () -> Void
    let onReschedule: () -> Void

    private var priorityLabel: (text: String, color: Color, bg: Color) {
        if task.isOverdue       { return ("Overdue",       .prepRed,    .prepRedLight) }
        if task.daysUntilDeadline <= 3 { return ("High Priority", .prepOrange, .prepOrangeLight) }
        if task.status == .completed   { return ("Completed",     .prepGreen,  .prepGreenLight) }
        return ("On Track", .prepIndigo, .prepIndigoLight)
    }

    private var borderColor: Color {
        if task.isOverdue            { return .prepRed }
        if task.daysUntilDeadline <= 3 { return .prepOrange }
        if task.status == .completed { return .prepGreen }
        return .prepIndigo
    }

    var body: some View {
        HStack(spacing: 0) {
            // Left border accent
            RoundedRectangle(cornerRadius: 2)
                .fill(borderColor)
                .frame(width: 4)
                .padding(.vertical, 14)

            VStack(alignment: .leading, spacing: 8) {
                // Top row: subject + tag
                HStack(alignment: .top) {
                    Text(task.subject)
                        .font(.system(size: 15, weight: .bold))
                    Spacer()
                    TagView(
                        text: priorityLabel.text,
                        background: priorityLabel.bg,
                        foreground: priorityLabel.color
                    )
                }

                // Topic
                Text(task.topic)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.prepSubtext)

                // Bottom chips
                HStack(spacing: 6) {
                    chip(icon: "clock", text: String(format: "%.1fh", task.estimatedHours))
                    chip(icon: task.difficulty.icon, text: task.difficulty.rawValue)

                    if task.isOverdue {
                        chip(icon: "arrow.up.circle.fill", text: "Rescheduled", color: .prepRed)
                    }

                    Spacer()

                    // Quick-complete toggle
                    Button(action: onToggle) {
                        Image(systemName: task.status == .completed ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundColor(task.status == .completed ? .prepGreen : .prepBorder)
                    }
                    .buttonStyle(.plain)

                    if task.status != .completed && task.isOverdue {
                        Button(action: onReschedule) {
                            Image(systemName: "arrow.clockwise.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.prepOrange)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(14)
        }
        .background(Color.prepCard)
        .clipShape(RoundedRectangle(cornerRadius: Radius.md))
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        .opacity(task.status == .completed ? 0.65 : 1.0)
        .animation(.easeInOut(duration: 0.25), value: task.status)
    }

    private func chip(icon: String, text: String, color: Color = .prepSubtext) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
            Text(text)
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.prepBackground)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }
}

#Preview {
    PlanView().environmentObject(TaskViewModel())
}

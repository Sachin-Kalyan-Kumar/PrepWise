// Views/DashboardView.swift
// Main home screen: greeting, today's tasks, progress, stats, deadlines.

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @State private var showAddTask = false
    @State private var headerVisible = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Good night"
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                Color.prepBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // MARK: Header
                        headerSection
                            .background(Color.prepCard)

                        VStack(spacing: 14) {
                            readinessBanner
                            todayPlanCard
                            statsRow
                            deadlinesSection
                        }
                        .padding(.top, 14)
                        .padding(.bottom, 100)
                    }
                }

                // MARK: FAB
                Button(action: { showAddTask = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.prepIndigo)
                        .clipShape(RoundedRectangle(cornerRadius: 17))
                        .shadow(color: .prepIndigo.opacity(0.45), radius: 14, x: 0, y: 6)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 24)
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showAddTask) {
            AddTaskView()
                .environmentObject(taskVM)
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(greeting), Sachin 👋")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.prepSubtext)
                Text("Let's hit your goals")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.primary)
            }
            Spacer()
            NavigationLink {
                SettingsView()
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.prepSubtext)
                    .padding(10)
                    .background(Color.prepBackground)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.xl)
    }

    // MARK: - Readiness Banner
    private var readinessBanner: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 11)
                    .fill(Color.prepIndigo)
                    .frame(width: 40, height: 40)
                Image(systemName: "star.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("EXAM READINESS")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.8)
                    .foregroundColor(.prepIndigo.opacity(0.7))
                HStack(spacing: 10) {
                    Text("\(Int(taskVM.readinessScore * 100))%")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.prepIndigoDark)
                    AnimatedProgressBar(
                        value: taskVM.readinessScore,
                        color: .prepIndigo,
                        height: 7
                    )
                }
            }

            Spacer()

            Text("+4% ↑")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.prepGreen)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.prepGreenLight)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(14)
        .background(Color.prepIndigoLight)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, Spacing.lg)
    }

    // MARK: - Today's Plan Card
    private var todayPlanCard: some View {
        VStack(spacing: 0) {
            // Header row
            HStack {
                Text("Today's Plan")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                NavigationLink("See all") {
                    PlanView()
                        .environmentObject(taskVM)
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.prepIndigo)
            }
            .padding(.bottom, 12)

            if taskVM.todayTasks.isEmpty {
                emptyTodayView
            } else {
                ForEach(taskVM.todayTasks) { task in
                    TaskRowView(task: task) {
                        taskVM.toggleCompletion(taskID: task.id)
                    }
                    if task.id != taskVM.todayTasks.last?.id {
                        Divider().padding(.vertical, 2)
                    }
                }

                // Progress bar
                VStack(spacing: 6) {
                    HStack {
                        Text("Today's Progress: \(Int(taskVM.todayProgressPercentage * 100))%")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.prepSubtext)
                        Spacer()
                        Text("\(taskVM.completedToday)/\(taskVM.todayTasks.count) tasks")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.prepSubtext)
                    }
                    AnimatedProgressBar(value: taskVM.todayProgressPercentage, height: 10)
                }
                .padding(.top, 14)
            }
        }
        .cardStyle()
        .padding(.horizontal, Spacing.lg)
    }

    private var emptyTodayView: some View {
        VStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 36))
                .foregroundColor(.prepGreen)
            Text("All done for today! 🎉")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.prepSubtext)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(
                icon: "checkmark.circle.fill",
                iconBg: Color.prepGreenLight,
                iconColor: Color.prepGreen,
                value: "\(taskVM.completedToday)",
                label: "Tasks Completed"
            )
            StatCard(
                icon: "clock.fill",
                iconBg: Color.prepIndigoLight,
                iconColor: Color.prepIndigo,
                value: String(format: "%.1gh", taskVM.studyTimeToday),
                label: "Study Time"
            )
        }
        .padding(.horizontal, Spacing.lg)
    }

    // MARK: - Deadlines Section
    private var deadlinesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Upcoming Deadlines")
                .font(.system(size: 15, weight: .bold))
                .padding(.horizontal, Spacing.lg)

            if taskVM.upcomingDeadlines.isEmpty {
                Text("No upcoming deadlines 🎯")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.prepSubtext)
                    .padding(.horizontal, Spacing.lg)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(taskVM.upcomingDeadlines) { task in
                            DeadlineCard(task: task)
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

// MARK: - Supporting Components

struct StatCard: View {
    let icon: String
    let iconBg: Color
    let iconColor: Color
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(iconBg)
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(iconColor)
            }
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.prepSubtext)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

struct DeadlineCard: View {
    let task: StudyTask

    private var daysLabel: String {
        let d = task.daysUntilDeadline
        if d < 0  { return "Overdue" }
        if d == 0 { return "Today!" }
        if d == 1 { return "1 day left" }
        return "\(d) days left"
    }

    private var urgencyColor: Color {
        let d = task.daysUntilDeadline
        if d <= 2  { return .prepRed }
        if d <= 7  { return .prepOrange }
        return .prepGreen
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(task.subject)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(urgencyColor)

            Text(daysLabel)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(urgencyColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(urgencyColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 6))

            Text(task.deadline, style: .date)
                .font(.system(size: 11))
                .foregroundColor(.prepSubtext)

            // Mini progress bar (based on task's subject completion %)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.prepBackground).frame(height: 4)
                    Capsule().fill(urgencyColor)
                        .frame(width: geo.size.width * 0.45, height: 4)
                }
            }
            .frame(height: 4)
            .padding(.top, 4)
        }
        .frame(width: 140)
        .cardStyle(padding: 14)
    }
}

#Preview {
    DashboardView().environmentObject(TaskViewModel())
}

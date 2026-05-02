// Views/AnalyticsView.swift
// Performance analytics: overall completion ring, subject bars, weekly trend, insights.

import SwiftUI
import Charts   // iOS 16+

struct AnalyticsView: View {
    @EnvironmentObject var taskVM: TaskViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color.prepBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        overallCard
                        subjectProgressCard
                        weeklyTrendCard
                        insightsSection
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Performance")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Overall Completion Card
    private var overallCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Overall Completion")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                Text(String(format: "+4%% ↑"))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.prepGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.prepGreenLight)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            CircularProgressRing(
                progress: taskVM.overallCompletion,
                size: 150,
                lineWidth: 15,
                color: .prepIndigo,
                label: "of tasks done"
            )

            HStack(spacing: 0) {
                summaryChip(
                    value: "\(taskVM.tasks.filter { $0.status == .completed }.count)",
                    label: "Completed",
                    color: .prepGreen
                )
                Divider().frame(height: 32)
                summaryChip(
                    value: "\(taskVM.tasks.filter { $0.status == .inProgress }.count)",
                    label: "In Progress",
                    color: .prepOrange
                )
                Divider().frame(height: 32)
                summaryChip(
                    value: "\(taskVM.tasks.filter { $0.isOverdue }.count)",
                    label: "Overdue",
                    color: .prepRed
                )
            }
        }
        .cardStyle()
        .padding(.horizontal, Spacing.lg)
    }

    private func summaryChip(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.prepSubtext)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Subject Progress
    private var subjectProgressCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Subject Progress")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
            }
            ForEach(taskVM.subjectAnalytics) { analytics in
                SubjectProgressRow(analytics: analytics)
            }
        }
        .cardStyle()
        .padding(.horizontal, Spacing.lg)
    }

    // MARK: - Weekly Trend
    private var weeklyTrendCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Weekly Study Hours")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                let total = taskVM.weeklyHours.reduce(0.0) { $0 + $1.hours }
                Text(String(format: "%.1fh total", total))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.prepSubtext)
            }

            WeeklyBarChart(data: taskVM.weeklyHours)
                .frame(height: 100)
        }
        .cardStyle()
        .padding(.horizontal, Spacing.lg)
    }

    // MARK: - Insights
    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Smart Insights")
                .font(.system(size: 15, weight: .bold))
                .padding(.horizontal, Spacing.lg)

            // Weak areas
            ForEach(taskVM.weakAreas, id: \.self) { subject in
                InsightCard(
                    icon: "exclamationmark.triangle.fill",
                    iconColor: .prepOrange,
                    background: Color(hex: "#FFF7ED"),
                    borderColor: .prepOrange.opacity(0.2),
                    text: "You are falling behind in \(subject). Consider adding 2 extra sessions this week."
                )
            }

            // Strong subjects
            let strong = taskVM.subjectAnalytics.filter { $0.completionPercentage >= 0.75 }
            ForEach(strong) { s in
                InsightCard(
                    icon: "trophy.fill",
                    iconColor: .prepGreen,
                    background: Color.prepGreenLight,
                    borderColor: .prepGreen.opacity(0.2),
                    text: "\(s.subject) is your strongest subject this week — keep the momentum!"
                )
            }

            if taskVM.weakAreas.isEmpty && strong.isEmpty {
                InsightCard(
                    icon: "lightbulb.fill",
                    iconColor: .prepIndigo,
                    background: Color.prepIndigoLight,
                    borderColor: .prepIndigo.opacity(0.15),
                    text: "Complete more tasks to unlock personalized performance insights."
                )
            }
        }
    }
}

// MARK: - Subject Progress Row
struct SubjectProgressRow: View {
    let analytics: SubjectAnalytics
    @State private var animatedProgress: Double = 0

    private var barColor: Color {
        switch analytics.completionPercentage {
        case 0..<0.4:  return .prepRed
        case 0.4..<0.7: return .prepOrange
        default:        return .prepGreen
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Text(analytics.subject)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 70, alignment: .leading)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.prepBackground)
                        .frame(height: 9)
                    Capsule()
                        .fill(barColor)
                        .frame(width: geo.size.width * animatedProgress, height: 9)
                }
            }
            .frame(height: 9)

            Text("\(Int(analytics.completionPercentage * 100))%")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(barColor)
                .frame(width: 36, alignment: .trailing)
        }
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.1)) {
                animatedProgress = analytics.completionPercentage
            }
        }
    }
}

// MARK: - Weekly Bar Chart (manual, no Charts framework dependency)
struct WeeklyBarChart: View {
    let data: [(day: String, hours: Double)]
    @State private var appeared = false

    private var maxHours: Double {
        max(data.map(\.hours).max() ?? 1, 1)
    }

    private let today = Calendar.current.component(.weekday, from: Date())

    var body: some View {
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(data.indices, id: \.self) { i in
                let item = data[i]
                let isToday = item.day == todayShortName
                let heightFraction = appeared ? item.hours / maxHours : 0.0

                VStack(spacing: 5) {
                    if item.hours > 0 {
                        Text(String(format: "%.1f", item.hours))
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(isToday ? .prepIndigo : .prepSubtext)
                            .opacity(appeared ? 1 : 0)
                    } else {
                        Text("").font(.system(size: 8))
                    }

                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(isToday ? Color.prepIndigo : Color.prepIndigoLight)
                        .frame(maxWidth: .infinity)
                        .frame(height: max(4, heightFraction * 75))
                        .animation(
                            .spring(response: 0.7, dampingFraction: 0.7)
                                .delay(Double(i) * 0.05),
                            value: appeared
                        )

                    Text(item.day)
                        .font(.system(size: 10, weight: isToday ? .bold : .semibold))
                        .foregroundColor(isToday ? .prepIndigo : .prepSubtext)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .bottom)
        .onAppear { appeared = true }
    }

    private var todayShortName: String {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f.string(from: Date())
    }
}

// MARK: - Insight Card
struct InsightCard: View {
    let icon: String
    let iconColor: Color
    let background: Color
    let borderColor: Color
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(iconColor)
                .padding(.top, 1)
            Text(text)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(borderColor, lineWidth: 1)
        )
        .padding(.horizontal, Spacing.lg)
    }
}

#Preview {
    AnalyticsView().environmentObject(TaskViewModel())
}

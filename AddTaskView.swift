// Views/AddTaskView.swift
// Form to create a new StudyTask and trigger the scheduling engine.

import SwiftUI

struct AddTaskView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @Environment(\.dismiss) private var dismiss

    // Form fields
    @State private var subject: String = ""
    @State private var topic: String = ""
    @State private var difficulty: Difficulty = .medium
    @State private var deadline: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var estimatedHours: Double = 2.0
    @State private var dailyLimit: Double = 4.0

    // UI State
    @State private var showValidationAlert = false
    @State private var showPreview = false
    @State private var generatingSuccess = false

    private var priorityPreview: (score: Double, perDay: Double, daysLeft: Int) {
        let days = max(1, Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 1)
        let diffWeight = difficulty.weight
        let score = (1.0 / Double(days)) * 10.0 + diffWeight * 2.0
        let perDay = estimatedHours / Double(min(days, 7))
        return (score, perDay, days)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.prepBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // MARK: Task Details Section
                        formSection(title: "Task Details") {
                            FormRow(label: "Subject") {
                                TextField("e.g. Mathematics", text: $subject)
                                    .textFieldStyle(.plain)
                                    .font(.system(size: 14))
                                    .foregroundColor(.prepSubtext)
                                    .multilineTextAlignment(.trailing)
                            }
                            Divider().padding(.leading, 16)

                            FormRow(label: "Topic") {
                                TextField("e.g. Integration", text: $topic)
                                    .textFieldStyle(.plain)
                                    .font(.system(size: 14))
                                    .foregroundColor(.prepSubtext)
                                    .multilineTextAlignment(.trailing)
                            }
                            Divider().padding(.leading, 16)

                            FormRow(label: "Difficulty") {
                                DifficultyPicker(selected: $difficulty)
                            }
                            Divider().padding(.leading, 16)

                            FormRow(label: "Deadline") {
                                DatePicker("", selection: $deadline, displayedComponents: .date)
                                    .labelsHidden()
                                    .tint(.prepIndigo)
                            }
                            Divider().padding(.leading, 16)

                            FormRow(label: "Est. Hours") {
                                HStack(spacing: 8) {
                                    Slider(value: $estimatedHours, in: 0.5...20, step: 0.5)
                                        .tint(.prepIndigo)
                                        .frame(width: 120)
                                    Text(String(format: "%.1fh", estimatedHours))
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.prepIndigo)
                                        .frame(width: 40)
                                }
                            }
                        }

                        // MARK: Schedule Preferences
                        formSection(title: "Schedule Preferences") {
                            FormRow(label: "Daily Limit") {
                                HStack(spacing: 8) {
                                    Slider(value: $dailyLimit, in: 1...10, step: 0.5)
                                        .tint(.prepIndigo)
                                        .frame(width: 110)
                                    Text(String(format: "%.1fh", dailyLimit))
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.prepIndigo)
                                        .frame(width: 40)
                                }
                            }
                        }

                        // MARK: Algorithm Preview
                        if subject.count > 1 && topic.count > 1 {
                            algorithmPreview
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }

                        // MARK: CTA Button
                        VStack(spacing: 12) {
                            if taskVM.isGeneratingPlan {
                                HStack(spacing: 12) {
                                    ProgressView()
                                        .tint(.white)
                                    Text("Building your smart plan...")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(Color.prepIndigo.opacity(0.7))
                                .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                            } else {
                                Button("Generate Smart Plan ✨") {
                                    submitTask()
                                }
                                .buttonStyle(PrimaryButtonStyle())
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, 24)
                        .padding(.bottom, 40)
                        .animation(.easeInOut(duration: 0.2), value: taskVM.isGeneratingPlan)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.prepSubtext)
                }
            }
            .alert("Missing Information", isPresented: $showValidationAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please fill in both Subject and Topic to generate a smart plan.")
            }
        }
    }

    // MARK: - Algorithm Preview Card
    private var algorithmPreview: some View {
        let p = priorityPreview
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "wand.and.stars")
                    .foregroundColor(.prepIndigo)
                Text("Smart Plan Preview")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(.prepIndigo.opacity(0.8))
                Spacer()
            }

            HStack(spacing: 0) {
                previewStat(value: "\(p.daysLeft)d", label: "Remaining")
                Divider().frame(height: 30)
                previewStat(value: String(format: "%.1f", p.score), label: "Priority")
                Divider().frame(height: 30)
                previewStat(value: String(format: "%.1fh", p.perDay), label: "Per Day")
            }
            .frame(maxWidth: .infinity)

            HStack(spacing: 6) {
                Image(systemName: difficulty.icon)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(difficulty.color)
                Text("Difficulty weight \(String(format: "%.1f", difficulty.weight))x applied to priority score")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.prepIndigoDark.opacity(0.75))
            }
        }
        .padding(16)
        .background(Color.prepIndigoLight)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.prepIndigo.opacity(0.15), lineWidth: 1)
        )
        .padding(.horizontal, Spacing.lg)
        .padding(.top, 14)
    }

    private func previewStat(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.prepIndigoDark)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.prepSubtext)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Form Section Builder
    @ViewBuilder
    private func formSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold))
                .tracking(0.8)
                .foregroundColor(.prepSubtext)
                .padding(.horizontal, Spacing.lg)
                .padding(.top, 20)
                .padding(.bottom, 8)

            VStack(spacing: 0) {
                content()
            }
            .background(Color.prepCard)
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
            .padding(.horizontal, Spacing.lg)
        }
    }

    // MARK: - Submit
    private func submitTask() {
        guard !subject.trimmingCharacters(in: .whitespaces).isEmpty,
              !topic.trimmingCharacters(in: .whitespaces).isEmpty else {
            showValidationAlert = true
            return
        }

        let newTask = StudyTask(
            subject: subject.trimmingCharacters(in: .whitespaces),
            topic: topic.trimmingCharacters(in: .whitespaces),
            difficulty: difficulty,
            deadline: deadline,
            estimatedHours: estimatedHours
        )

        Task {
            await taskVM.generatePlan(for: newTask)
            dismiss()
        }
    }
}

// MARK: - Form Row
struct FormRow<Content: View>: View {
    let label: String
    let content: () -> Content

    init(label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content
    }

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.primary)
            Spacer()
            content()
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, 14)
    }
}

// MARK: - Difficulty Picker
struct DifficultyPicker: View {
    @Binding var selected: Difficulty

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Difficulty.allCases, id: \.self) { diff in
                Button(diff.rawValue) {
                    withAnimation(.spring(response: 0.3)) {
                        selected = diff
                    }
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(selected == diff ? diff.color : .prepSubtext)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(selected == diff ? diff.color.opacity(0.12) : Color.prepBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .animation(.easeInOut(duration: 0.2), value: selected)
            }
        }
    }
}

#Preview {
    AddTaskView().environmentObject(TaskViewModel())
}

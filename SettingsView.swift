// Views/SettingsView.swift
// User preferences: daily hour limit, study days, notifications, and data reset.

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @State private var dailyLimit: Double = 6.0
    @State private var notificationsEnabled: Bool = true
    @State private var showResetAlert = false
    @State private var studyDays: Set<String> = ["Mon", "Tue", "Wed", "Thu", "Fri"]

    private let allDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        ZStack {
            Color.prepBackground.ignoresSafeArea()
            List {
                // MARK: Schedule Preferences
                Section {
                    HStack {
                        Label("Daily Study Limit", systemImage: "clock.fill")
                            .foregroundColor(.primary)
                        Spacer()
                        Stepper("\(Int(dailyLimit))h", value: $dailyLimit, in: 1...12, step: 0.5)
                            .fixedSize()
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.prepIndigo)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Label("Study Days", systemImage: "calendar")
                        HStack(spacing: 6) {
                            ForEach(allDays, id: \.self) { day in
                                let active = studyDays.contains(day)
                                Button(day) {
                                    withAnimation(.spring(response: 0.3)) {
                                        if active { studyDays.remove(day) }
                                        else      { studyDays.insert(day) }
                                    }
                                }
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(active ? .white : .prepSubtext)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(active ? Color.prepIndigo : Color.prepBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 7))
                            }
                        }
                    }
                } header: {
                    Text("Schedule")
                }

                // MARK: Notifications
                Section {
                    Toggle(isOn: $notificationsEnabled) {
                        Label("Study Reminders", systemImage: "bell.fill")
                    }
                    .tint(.prepIndigo)

                    if notificationsEnabled {
                        HStack {
                            Label("Reminder Time", systemImage: "clock")
                            Spacer()
                            Text("8:00 AM")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.prepSubtext)
                        }
                    }
                } header: {
                    Text("Notifications")
                }

                // MARK: App Info
                Section {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.prepSubtext)
                    }
                    HStack {
                        Label("Tasks", systemImage: "list.bullet")
                        Spacer()
                        Text("\(taskVM.tasks.count)")
                            .foregroundColor(.prepSubtext)
                    }
                } header: {
                    Text("About")
                }

                // MARK: Danger Zone
                Section {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Label("Reset to Sample Data", systemImage: "arrow.counterclockwise")
                    }
                } header: {
                    Text("Data")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset Data", isPresented: $showResetAlert) {
            Button("Reset", role: .destructive) {
                taskVM.resetToSampleData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will restore the sample data and clear your current progress.")
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView().environmentObject(TaskViewModel())
    }
}

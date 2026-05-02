// Views/FocusView.swift
// Dark-mode Pomodoro focus screen with ring timer, session dots, and subject picker.

import SwiftUI

struct FocusView: View {
    @EnvironmentObject var taskVM: TaskViewModel
    @EnvironmentObject var focusVM: FocusViewModel

    var body: some View {
        ZStack {
            // Dark gradient background
            LinearGradient(
                colors: [Color(hex: "#0F1117"), Color(hex: "#1A1F2E")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // MARK: Title Bar
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Focus Mode")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                            Text(focusVM.phase.label)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(focusVM.phase.color)
                        }
                        Spacer()
                        Text("Session \(min(focusVM.sessionsCompleted + 1, 4))/4")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.horizontal, Spacing.xl)
                    .padding(.top, Spacing.xl)
                    .padding(.bottom, Spacing.lg)

                    // MARK: Current Subject
                    currentSubjectCard

                    // MARK: Timer Ring
                    timerRing
                        .padding(.top, 20)

                    // MARK: Time Display
                    Text(focusVM.formattedTime)
                        .font(.system(size: 58, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.top, 12)

                    Text(focusVM.stateLabel)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.45))
                        .padding(.top, 6)

                    // MARK: Controls
                    controlButtons
                        .padding(.top, 32)

                    // MARK: Session Progress Dots
                    sessionDots
                        .padding(.top, 28)

                    Text("4 sessions × 25min = 2h focused")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.3))
                        .padding(.top, 8)

                    // MARK: Phase Switcher
                    phasePicker
                        .padding(.top, 28)

                    // MARK: Subject Picker
                    subjectPicker
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                }
            }
        }
    }

    // MARK: - Current Subject Card
    private var currentSubjectCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("NOW STUDYING")
                .font(.system(size: 10, weight: .bold))
                .tracking(0.8)
                .foregroundColor(.white.opacity(0.35))
            Text(focusVM.currentSubject)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, Spacing.xl)
    }

    // MARK: - Timer Ring (SVG-style using SwiftUI shapes)
    private var timerRing: some View {
        ZStack {
            // Track
            Circle()
                .stroke(.white.opacity(0.06), lineWidth: 15)
                .frame(width: 210, height: 210)

            // Progress arc
            Circle()
                .trim(from: 0, to: focusVM.progress)
                .stroke(
                    focusVM.phase.color,
                    style: StrokeStyle(lineWidth: 15, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 210, height: 210)
                .animation(.linear(duration: 1), value: focusVM.progress)

            // Glow effect
            Circle()
                .trim(from: max(0, focusVM.progress - 0.01), to: focusVM.progress)
                .stroke(focusVM.phase.color, lineWidth: 15)
                .blur(radius: 8)
                .opacity(focusVM.isRunning ? 0.6 : 0)
                .rotationEffect(.degrees(-90))
                .frame(width: 210, height: 210)
                .animation(.linear(duration: 1), value: focusVM.progress)
        }
    }

    // MARK: - Control Buttons
    private var controlButtons: some View {
        HStack(spacing: 12) {
            Button(action: focusVM.reset) {
                Text("Reset")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: Radius.md))
            }

            Button(action: focusVM.toggleTimer) {
                Text(focusVM.isRunning ? "Pause" : "Start")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(focusVM.phase.color)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.md))
            }
        }
        .padding(.horizontal, Spacing.xl)
    }

    // MARK: - Session Dots
    private var sessionDots: some View {
        HStack(spacing: 10) {
            ForEach(0..<4, id: \.self) { i in
                Circle()
                    .fill(dotColor(for: i))
                    .frame(width: 11, height: 11)
                    .scaleEffect(i == focusVM.sessionsCompleted % 4 && !isAllDone ? 1.2 : 1.0)
                    .animation(.spring(response: 0.4), value: focusVM.sessionsCompleted)
            }
        }
    }

    private var isAllDone: Bool { focusVM.sessionsCompleted >= 4 }

    private func dotColor(for index: Int) -> Color {
        if index < focusVM.sessionsCompleted { return .prepGreen }
        if index == focusVM.sessionsCompleted % 4 { return focusVM.phase.color }
        return .white.opacity(0.15)
    }

    // MARK: - Phase Picker
    private var phasePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TIMER MODE")
                .font(.system(size: 10, weight: .bold))
                .tracking(0.8)
                .foregroundColor(.white.opacity(0.3))
                .padding(.horizontal, Spacing.xl)

            HStack(spacing: 8) {
                ForEach([FocusViewModel.TimerPhase.focus, .shortBreak, .longBreak], id: \.label) { phase in
                    Button(phase.label) {
                        withAnimation {
                            focusVM.phase = phase
                            focusVM.reset()
                        }
                    }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(focusVM.phase == phase ? phase.color : .white.opacity(0.4))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(focusVM.phase == phase ? phase.color.opacity(0.15) : .white.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .animation(.easeInOut(duration: 0.2), value: focusVM.phase)
                }
                Spacer()
            }
            .padding(.horizontal, Spacing.xl)
        }
    }

    // MARK: - Subject Picker
    private var subjectPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("SWITCH SUBJECT")
                .font(.system(size: 10, weight: .bold))
                .tracking(0.8)
                .foregroundColor(.white.opacity(0.3))
                .padding(.horizontal, Spacing.xl)

            let subjects = Array(Set(taskVM.tasks.map(\.subject))).sorted()

            if subjects.isEmpty {
                Text("Add tasks to switch subjects")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.3))
                    .padding(.horizontal, Spacing.xl)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(subjects, id: \.self) { subject in
                            let isActive = focusVM.currentSubject.hasPrefix(subject)
                            Button(subject) {
                                // Find the pending task for this subject as topic context
                                let topic = taskVM.tasks
                                    .first { $0.subject == subject && $0.status == .pending }?
                                    .topic ?? subject
                                focusVM.selectSubject("\(subject) — \(topic)")
                            }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(isActive ? .white : .white.opacity(0.55))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(isActive ? Color.prepIndigo.opacity(0.35) : .white.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(isActive ? Color.prepIndigo.opacity(0.6) : .clear, lineWidth: 1)
                            )
                            .animation(.easeInOut(duration: 0.2), value: focusVM.currentSubject)
                        }
                    }
                    .padding(.horizontal, Spacing.xl)
                }
            }
        }
    }
}

#Preview {
    FocusView()
        .environmentObject(TaskViewModel())
        .environmentObject(FocusViewModel())
}

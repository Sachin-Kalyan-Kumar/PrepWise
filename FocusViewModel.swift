// ViewModels/FocusViewModel.swift
// Manages the Pomodoro timer state and session tracking.

import Foundation
import Combine
import SwiftUI

@MainActor
final class FocusViewModel: ObservableObject {

    // MARK: - Published State
    @Published var timeRemaining: Int = 25 * 60   // seconds
    @Published var isRunning: Bool = false
    @Published var sessionsCompleted: Int = 0
    @Published var currentSubject: String = "Select a subject"
    @Published var phase: TimerPhase = .focus

    enum TimerPhase {
        case focus, shortBreak, longBreak

        var durationSeconds: Int {
            switch self {
            case .focus:      return 25 * 60
            case .shortBreak: return 5 * 60
            case .longBreak:  return 15 * 60
            }
        }

        var label: String {
            switch self {
            case .focus:      return "Focus"
            case .shortBreak: return "Short Break"
            case .longBreak:  return "Long Break"
            }
        }

        var color: Color {
            switch self {
            case .focus:      return .prepIndigo
            case .shortBreak: return .prepGreen
            case .longBreak:  return Color(hex: "#8B5CF6")
            }
        }
    }

    // MARK: - Private
    private var timer: AnyCancellable?
    private let totalSessions = 4

    // MARK: - Computed
    var progress: Double {
        1.0 - Double(timeRemaining) / Double(phase.durationSeconds)
    }

    var formattedTime: String {
        let m = timeRemaining / 60
        let s = timeRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    var stateLabel: String {
        if !isRunning && timeRemaining == phase.durationSeconds {
            return "Ready to focus?"
        }
        if !isRunning { return "Paused — stay focused!" }
        return phase == .focus ? "Stay locked in..." : "Rest up..."
    }

    // MARK: - Controls

    func toggleTimer() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func start() {
        isRunning = true
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    func pause() {
        isRunning = false
        timer?.cancel()
    }

    func reset() {
        pause()
        timeRemaining = phase.durationSeconds
    }

    func selectSubject(_ subject: String) {
        currentSubject = subject
        reset()
    }

    // MARK: - Private

    private func tick() {
        guard timeRemaining > 0 else {
            sessionComplete()
            return
        }
        timeRemaining -= 1
    }

    private func sessionComplete() {
        pause()
        if phase == .focus {
            sessionsCompleted += 1
            // After 4 sessions: long break; otherwise short break
            phase = sessionsCompleted % totalSessions == 0 ? .longBreak : .shortBreak
        } else {
            phase = .focus
        }
        timeRemaining = phase.durationSeconds
    }
}

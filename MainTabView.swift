// Views/MainTabView.swift
// Root tab bar container. Injects shared ViewModels into the environment.

import SwiftUI

struct MainTabView: View {
    @StateObject private var taskVM  = TaskViewModel()
    @StateObject private var focusVM = FocusViewModel()

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "square.grid.2x2.fill")
                }
                .tag(0)

            PlanView()
                .tabItem {
                    Label("Plan", systemImage: "calendar")
                }
                .tag(1)

            AnalyticsView()
                .tabItem {
                    Label("Analytics", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)

            FocusView()
                .tabItem {
                    Label("Focus", systemImage: "timer")
                }
                .tag(3)
        }
        .tint(.prepIndigo)
        .environmentObject(taskVM)
        .environmentObject(focusVM)
    }
}

#Preview {
    MainTabView()
}

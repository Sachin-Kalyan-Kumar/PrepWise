// Views/OnboardingView.swift
// Full-screen onboarding with animated entrance and feature highlights.

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30
    @State private var titleOpacity: Double = 0
    @State private var featuresOpacity: Double = 0
    @State private var buttonOpacity: Double = 0

    private let features: [(icon: String, color: Color, text: String)] = [
        ("sparkles",          .yellow,       "AI-powered personalized study plans"),
        ("timer",             .prepIndigo,   "Smart Pomodoro focus sessions"),
        ("chart.bar.fill",    .prepGreen,    "Track performance & exam readiness"),
        ("bell.badge.fill",   .prepOrange,   "Deadline reminders & smart alerts")
    ]

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "#3250D4"), Color.prepIndigo, Color(hex: "#7C96FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer(minLength: 60)

                    // MARK: Logo
                    logoView
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)

                    Spacer(minLength: 28)

                    // MARK: Title
                    VStack(spacing: 10) {
                        Text("PrepWise")
                            .font(.system(size: 44, weight: .bold, design: .serif))
                            .foregroundColor(.white)

                        Text("Study smarter.\nPerform better.")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(.white.opacity(0.75))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .offset(y: titleOffset)
                    .opacity(titleOpacity)

                    Spacer(minLength: 44)

                    // MARK: Feature List
                    VStack(spacing: 12) {
                        ForEach(features.indices, id: \.self) { i in
                            FeatureRow(
                                icon: features[i].icon,
                                iconColor: features[i].color,
                                text: features[i].text
                            )
                        }
                    }
                    .padding(.horizontal, 32)
                    .opacity(featuresOpacity)

                    Spacer(minLength: 48)

                    // MARK: CTA Button
                    VStack(spacing: 14) {
                        Button(action: completeOnboarding) {
                            Text("Get Started →")
                        }
                        .buttonStyle(PrimaryButtonStyle(
                            background: .white,
                            foreground: .prepIndigo
                        ))
                        .padding(.horizontal, 32)

                        Text("No account needed · 100% offline")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .opacity(buttonOpacity)

                    Spacer(minLength: 48)
                }
            }
        }
        .onAppear(perform: runEntrance)
    }

    // MARK: - Logo
    private var logoView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22)
                .fill(.white.opacity(0.15))
                .frame(width: 88, height: 88)
                .background(.ultraThinMaterial.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 22))

            Image(systemName: "books.vertical.fill")
                .font(.system(size: 40))
                .foregroundStyle(.white)
        }
    }

    // MARK: - Entrance Animation
    private func runEntrance() {
        withAnimation(.spring(response: 0.65, dampingFraction: 0.7)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.55).delay(0.25)) {
            titleOffset = 0
            titleOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.45)) {
            featuresOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.65)) {
            buttonOpacity = 1.0
        }
    }

    private func completeOnboarding() {
        NotificationService.shared.requestPermission()
        withAnimation {
            appState.hasCompletedOnboarding = true
        }
    }
}

// MARK: - Feature Row Component
private struct FeatureRow: View {
    let icon: String
    let iconColor: Color
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 11)
                    .fill(.white.opacity(0.18))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
            }
            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))
            Spacer()
        }
        .padding(14)
        .background(.white.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    OnboardingView().environmentObject(AppState())
}

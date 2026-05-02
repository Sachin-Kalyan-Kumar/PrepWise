// Utils/DesignSystem.swift
// Central design tokens — colors, typography, spacing, and view modifiers.

import SwiftUI

// MARK: - Color Palette
extension Color {
    static let prepIndigo    = Color(hex: "#4F6EF7")
    static let prepIndigoLight = Color(hex: "#EEF1FF")
    static let prepIndigoDark  = Color(hex: "#3250D4")
    static let prepGreen     = Color(hex: "#22C55E")
    static let prepGreenLight = Color(hex: "#DCFCE7")
    static let prepRed       = Color(hex: "#EF4444")
    static let prepRedLight  = Color(hex: "#FEE2E2")
    static let prepOrange    = Color(hex: "#F97316")
    static let prepOrangeLight = Color(hex: "#FFF0E6")
    static let prepBackground = Color(hex: "#F2F3F8")
    static let prepCard      = Color.white
    static let prepSubtext   = Color(hex: "#6B7280")
    static let prepBorder    = Color(hex: "#E5E7EB")

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double(int & 0xFF)         / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Spacing
enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 28
}

// MARK: - Corner Radii
enum Radius {
    static let sm: CGFloat  = 10
    static let md: CGFloat  = 14
    static let lg: CGFloat  = 18
    static let xl: CGFloat  = 22
    static let card: CGFloat = 20
}

// MARK: - Card Modifier
struct CardModifier: ViewModifier {
    var padding: CGFloat = Spacing.lg

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.prepCard)
            .clipShape(RoundedRectangle(cornerRadius: Radius.card))
            .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 3)
    }
}

extension View {
    func cardStyle(padding: CGFloat = Spacing.lg) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

// MARK: - Primary Button Style
struct PrimaryButtonStyle: ButtonStyle {
    var background: Color = .prepIndigo
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundColor(foreground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: Radius.md))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.25), value: configuration.isPressed)
    }
}

// MARK: - Tag / Pill style
struct TagView: View {
    let text: String
    let background: Color
    let foreground: Color

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .bold))
            .tracking(1.0)
            .foregroundColor(.prepSubtext)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Animated Progress Bar
struct AnimatedProgressBar: View {
    var value: Double   // 0.0 to 1.0
    var color: Color = .prepIndigo
    var height: CGFloat = 10

    @State private var animatedValue: Double = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.prepBackground)
                    .frame(height: height)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * animatedValue, height: height)
            }
        }
        .frame(height: height)
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.8).delay(0.2)) {
                animatedValue = value
            }
        }
        .onChange(of: value) { newValue in
            withAnimation(.spring(response: 0.7)) {
                animatedValue = newValue
            }
        }
    }
}

// MARK: - Circular Progress Ring
struct CircularProgressRing: View {
    var progress: Double     // 0.0 to 1.0
    var size: CGFloat = 140
    var lineWidth: CGFloat = 14
    var color: Color = .prepIndigo
    var label: String = ""

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.prepIndigoLight, lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 1.0, dampingFraction: 0.75).delay(0.2), value: animatedProgress)

            VStack(spacing: 2) {
                Text("\(Int(animatedProgress * 100))%")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                if !label.isEmpty {
                    Text(label)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.prepSubtext)
                }
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { newValue in
            withAnimation(.spring(response: 0.7)) {
                animatedProgress = newValue
            }
        }
    }
}

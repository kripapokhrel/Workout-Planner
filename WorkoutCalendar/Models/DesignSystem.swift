// DesignSystem.swift
// WorkoutCalendar

import SwiftUI

// MARK: - Color Palette

extension Color {
    static let appBackground  = Color(red: 0.906, green: 0.929, blue: 0.953)
    static let cardBackground = Color.white
    static let brandBlue      = Color(red: 0.231, green: 0.490, blue: 0.847)
    static let brandGreen     = Color(red: 0.298, green: 0.686, blue: 0.490)
    static let brandOrange    = Color(red: 0.949, green: 0.600, blue: 0.247)
    static let brandPurple    = Color(red: 0.573, green: 0.490, blue: 0.827)
    static let brandTeal      = Color(red: 0.290, green: 0.698, blue: 0.671)
    static let primaryText    = Color(red: 0.133, green: 0.173, blue: 0.231)
    static let secondaryText  = Color(red: 0.467, green: 0.533, blue: 0.616)
    static let tertiaryText   = Color(red: 0.671, green: 0.718, blue: 0.773)
}

// MARK: - Card Style

struct CardStyle: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

extension View {
    func cardStyle(padding: CGFloat = 16) -> some View {
        modifier(CardStyle(padding: padding))
    }
}

// MARK: - Icon Badge

struct IconBadge: View {
    let systemName: String
    let color: Color
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.15))
                .frame(width: size, height: size)
            Image(systemName: systemName)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundColor(color)
        }
    }
}

// MARK: - Macro Pill

struct MacroPill: View {
    let icon:  String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(color)
            Text(value)
                .font(.caption)
                .foregroundColor(Color.primaryText)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.1))
        .clipShape(Capsule())
    }
}

// MARK: - Progress Bar

struct AppProgressBar: View {
    let value:  Double
    var color:  Color = Color.brandGreen
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(Color(UIColor.systemGray5))
                    .frame(height: height)
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(color)
                    .frame(width: geo.size.width * min(max(value, 0), 1), height: height)
                    .animation(.easeInOut(duration: 0.4), value: value)
            }
        }
        .frame(height: height)
    }
}

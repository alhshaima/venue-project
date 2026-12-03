//
//  AppTheme.swift
//  VenueProject
//  Detroit Haus Design System

import SwiftUI

struct AppTheme {

    // Brand Colors

    static let terracotta = Color(hex: 0xB9684E)
    static let sage = Color(hex: 0x8B9A7B)
    static let sand = Color(hex: 0xD8BFA5)
    static let amber = Color(hex: 0xD9A36F)
    static let espresso = Color(hex: 0x493B32)
    static let ivory = Color(hex: 0xF5EFE6)

    // Background Colors

    static let background = ivory

    static let cardBackground = Color.white.opacity(0.40)

    static let inputBackground = sand.opacity(0.30)

    static let placeholderBackground = sand.opacity(0.45)

    // Text Colors

    static let primaryText = espresso

    static let secondaryText = espresso.opacity(0.80)

    // Accent Colors

    static let primaryAccent = terracotta

    static let secondaryAccent = sage

    static let favoriteColor = terracotta

    static let selectedFilter = sage

    // Borders and Shadows

    static let border = sand.opacity(0.85)

    static let divider = sand.opacity(0.65)

    static let shadow = espresso.opacity(0.12)

    // Corner Radius

    static let cardRadius: CGFloat = 16

    static let imageRadius: CGFloat = 12

    static let buttonRadius: CGFloat = 14
}

// Hex Color Extension

extension Color {

    init(hex: UInt32) {

        self.init(
            red: Double((hex >> 16) & 255) / 255,
            green: Double((hex >> 8) & 255) / 255,
            blue: Double(hex & 255) / 255
        )
    }
}

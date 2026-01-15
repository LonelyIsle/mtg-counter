//
//  Models.swift
//  MTG Counter
//
//  Created by William Stewart on 1/4/26.
//

import Foundation
import SwiftUI

enum PlayerColorChoice: String, CaseIterable, Codable, Identifiable {
    case white, blue, black, red, green, colorless, purple, orange, pink, gray

    var id: String { rawValue }

    var label: String {
        switch self {
        case .white: return "White"
        case .blue: return "Blue"
        case .black: return "Black"
        case .red: return "Red"
        case .green: return "Green"
        case .colorless: return "Colorless"
        case .purple: return "Purple"
        case .orange: return "Orange"
        case .pink: return "Pink"
        case .gray: return "Gray"
        }
    }

    // UI color (not Codable, computed)
    var uiColor: Color {
        switch self {
        case .white: return .white
        case .blue: return .blue
        case .black: return .black
        case .red: return .red
        case .green: return .green
        case .colorless: return Color(.sRGB, white: 0.75, opacity: 1)
        case .purple: return .purple
        case .orange: return .orange
        case .pink: return .pink
        case .gray: return .gray
        }
    }
}

struct Player: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var color: PlayerColorChoice   // ✅ add this

    init(id: UUID = UUID(), name: String, color: PlayerColorChoice = .gray) {
        self.id = id
        self.name = name
        self.color = color
    }
}

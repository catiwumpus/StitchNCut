//
//  DMCFloss.swift
//  StitchNCut
//

import SwiftUI

enum FlossType: String, Codable, CaseIterable, Identifiable {
    case standard = "Standard"
    case satin = "Satin"
    case metallic = "Metallic"
    case etoile = "Étoile"
    case variegated = "Variegated"
    case variations = "Variations"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .standard:   return "circle.fill"
        case .satin:      return "sparkles"
        case .metallic:   return "star.fill"
        case .etoile:     return "sparkle"
        case .variegated: return "paintpalette.fill"
        case .variations: return "wand.and.stars"
        }
    }
}

struct DMCFloss: Identifiable, Codable, Hashable {
    let id: String
    let code: String
    let name: String
    let hex: String
    let type: FlossType

    var color: Color {
        Color(hex: hex) ?? .gray
    }
}

extension Color {
    init?(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
                         .replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6,
              let value = UInt64(cleaned, radix: 16) else { return nil }
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

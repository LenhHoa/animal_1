import Foundation
import SwiftUI

struct WordCategory: Identifiable, Codable, Hashable {
    let id: String
    let label: String
    let emoji: String
}

struct WordItem: Identifiable, Codable, Hashable {
    let id: String
    let group: String       // "animal" | "object"
    let category: String
    let emoji: String
    let bg: String
    let vi: String
    let ja: String
    let jaKana: String
    let jaRomaji: String
    let en: String
    let sound: String
    let hint: String

    var backgroundColor: Color {
        Color(hex: bg)
    }

    var jaDisplay: String {
        ja == jaKana ? ja : "\(ja) (\(jaKana))"
    }

    func text(for lang: SpokenLanguage) -> String {
        switch lang {
        case .vi: return vi
        case .ja: return ja.isEmpty ? jaKana : ja
        case .en: return en
        }
    }
}

struct WordCatalog: Codable {
    let animalCategories: [WordCategory]
    let objectCategories: [WordCategory]
    let items: [WordItem]
}

enum SpokenLanguage: String, CaseIterable, Identifiable {
    case vi
    case ja
    case en

    var id: String { rawValue }

    var bcp47: String {
        switch self {
        case .vi: return "vi-VN"
        case .ja: return "ja-JP"
        case .en: return "en-US"
        }
    }

    var prefix: String {
        rawValue
    }

    var flag: String {
        switch self {
        case .vi: return "🇻🇳"
        case .ja: return "🇯🇵"
        case .en: return "🇬🇧"
        }
    }

    var shortName: String {
        switch self {
        case .vi: return "Việt"
        case .ja: return "日本語"
        case .en: return "English"
        }
    }

    var fullName: String {
        switch self {
        case .vi: return "Tiếng Việt"
        case .ja: return "日本語 (Tiếng Nhật)"
        case .en: return "English (Tiếng Anh)"
        }
    }

    var accentColor: Color {
        switch self {
        case .vi: return AppTheme.coral
        case .ja: return AppTheme.pink
        case .en: return AppTheme.blue
        }
    }

    var softColor: Color {
        switch self {
        case .vi: return AppTheme.coralSoft
        case .ja: return AppTheme.pinkSoft
        case .en: return AppTheme.blueSoft
        }
    }

    var preferredVoiceNames: [String] {
        switch self {
        case .vi: return ["Linh", "An"]
        case .ja: return ["Kyoko", "O-Ren", "Otoya", "Hattori"]
        case .en: return ["Samantha", "Aaron", "Karen", "Ava", "Nicky"]
        }
    }
}

enum AppTheme {
    static let background = Color(hex: "#FFF9F0")
    static let surface = Color.white
    static let surfaceMuted = Color(hex: "#F6F2EC")
    static let ink = Color(hex: "#232030")
    static let inkSoft = Color(hex: "#645F75")
    static let inkMuted = Color(hex: "#938DA3")

    static let coral = Color(hex: "#FF6B4A")
    static let coralDark = Color(hex: "#E04B2C")
    static let coralSoft = Color(hex: "#FFF0EC")

    static let blue = Color(hex: "#2F8CFF")
    static let blueDark = Color(hex: "#1A6BD6")
    static let blueSoft = Color(hex: "#EDF5FF")

    static let pink = Color(hex: "#EC4899")
    static let pinkDark = Color(hex: "#C82B78")
    static let pinkSoft = Color(hex: "#FDF2F8")

    static let mint = Color(hex: "#22C55E")
    static let mintDark = Color(hex: "#169C47")
    static let mintSoft = Color(hex: "#ECFDF3")

    static let amber = Color(hex: "#F59E0B")
    static let amberSoft = Color(hex: "#FEF7E6")
    static let danger = Color(hex: "#EF4444")
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 255, 249, 240)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

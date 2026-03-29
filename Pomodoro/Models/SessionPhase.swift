import SwiftUI

// MARK: - Session Phase

enum SessionPhase: String, Codable, CaseIterable, Equatable {
    case idle       = "idle"
    case focusing   = "Focus"
    case shortBreak = "Short Break"
    case longBreak  = "Long Break"
    case paused     = "Paused"
    case completed  = "Completed"

    var displayName: String {
        switch self {
        case .idle:       return "Ready"
        case .focusing:   return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak:  return "Long Break"
        case .paused:     return "Paused"
        case .completed:  return "Done"
        }
    }

    var isActive: Bool {
        switch self {
        case .focusing, .shortBreak, .longBreak: return true
        default: return false
        }
    }

    var isBreak: Bool {
        self == .shortBreak || self == .longBreak
    }

    // MARK: Colors

    var accentColor: Color {
        switch self {
        case .idle:       return Color(hex: "6C63FF")
        case .focusing:   return Color(hex: "7B6FFF")
        case .shortBreak: return Color(hex: "2DD4BF")
        case .longBreak:  return Color(hex: "FB923C")
        case .paused:     return Color(hex: "94A3B8")
        case .completed:  return Color(hex: "4ADE80")
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .idle:
            return [Color(hex: "1A1040"), Color(hex: "0A0A1E")]
        case .focusing:
            return [Color(hex: "1E0F4D"), Color(hex: "0D0828")]
        case .shortBreak:
            return [Color(hex: "0D3D3A"), Color(hex: "061E1D")]
        case .longBreak:
            return [Color(hex: "3D1F00"), Color(hex: "1E0E00")]
        case .paused:
            return [Color(hex: "151525"), Color(hex: "0A0A18")]
        case .completed:
            return [Color(hex: "0D3D20"), Color(hex: "061E10")]
        }
    }

    var meshColors: [[Color]] {
        switch self {
        case .focusing:
            return [
                [Color(hex: "1E0F4D"), Color(hex: "2D1575"), Color(hex: "1A0D3D")],
                [Color(hex: "130A38"), Color(hex: "3D2085"), Color(hex: "0F0A2D")],
                [Color(hex: "0A0A1E"), Color(hex: "1A0F4D"), Color(hex: "080818")]
            ]
        case .shortBreak:
            return [
                [Color(hex: "063D3A"), Color(hex: "0D6B65"), Color(hex: "043D3A")],
                [Color(hex: "042D2A"), Color(hex: "0D8080"), Color(hex: "042D2A")],
                [Color(hex: "021E1D"), Color(hex: "053D3A"), Color(hex: "021515")]
            ]
        case .longBreak:
            return [
                [Color(hex: "3D1F00"), Color(hex: "6B3800"), Color(hex: "3D1F00")],
                [Color(hex: "2D1500"), Color(hex: "804000"), Color(hex: "2D1500")],
                [Color(hex: "1E0E00"), Color(hex: "3D1F00"), Color(hex: "150A00")]
            ]
        default:
            return [
                [Color(hex: "151530"), Color(hex: "1A1A40"), Color(hex: "101030")],
                [Color(hex: "0F0F28"), Color(hex: "1A1A38"), Color(hex: "0F0F28")],
                [Color(hex: "0A0A1E"), Color(hex: "121228"), Color(hex: "080815")]
            ]
        }
    }

    // MARK: Session Type mapping
    var sessionType: SessionType {
        switch self {
        case .shortBreak: return .shortBreak
        case .longBreak:  return .longBreak
        default:          return .focus
        }
    }
}

// MARK: - Session Type (for SwiftData storage)

enum SessionType: String, Codable, CaseIterable {
    case focus      = "focus"
    case shortBreak = "shortBreak"
    case longBreak  = "longBreak"

    var displayName: String {
        switch self {
        case .focus:      return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak:  return "Long Break"
        }
    }
}

// MARK: - Color hex init

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(
            red:   Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255
        )
    }
}

import SwiftUI

extension Color {
    static let meatRoadBackground = Color(hex: "#121212")
    static let meatRoadCardBackground = Color(hex: "#1a1a1a")
    static let meatRoadCardBackgroundSecondary = Color(hex: "#252525")
    static let meatRoadCardInner = Color(hex: "#191919")
    static let meatRoadAvatarPlaceholder = Color(hex: "#6a9ba6")
    
    static let meatRoadGold = Color(hex: "#ffd700")
    static let meatRoadYellow = Color(hex: "#ffeb3b")
    static let meatRoadCrimson = Color(hex: "#dc143c")
    
    static let meatRoadTextSecondary = Color(hex: "#757575")
    static let meatRoadTextPlaceholder = Color(hex: "#717182")
    static let meatRoadChartAxis = Color(hex: "#999999")
    static let meatRoadBorder = Color(hex: "#333333")
    
    static let meatRoadInputBackground = Color(hex: "#2a2a2a")
    
    static let meatRoadButtonGradientStart = Color(hex: "#ffd700")
    static let meatRoadButtonGradientEnd = Color(hex: "#ffa500")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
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

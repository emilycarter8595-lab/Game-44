import Foundation

enum MeatType: String, CaseIterable, Identifiable {
    case chicken = "Курица"
    case beef = "Говядина"
    case pork = "Свинина"
    case turkey = "Индейка"
    case lamb = "Баранина"
    case duck = "Утка"
    case veal = "Телятина"
    case minced = "Фарш"
    
    var id: String { rawValue }
    
    var englishName: String {
        switch self {
        case .chicken: return "Chicken"
        case .beef: return "Beef"
        case .pork: return "Pork"
        case .turkey: return "Turkey"
        case .lamb: return "Lamb"
        case .duck: return "Duck"
        case .veal: return "Veal"
        case .minced: return "Minced"
        }
    }
    
    var nutritionalValues: NutritionalValues {
        switch self {
        case .chicken:
            return NutritionalValues(protein: 23.6, fats: 4.9, calories: 110, b12: 0.3, iron: 0.7, zinc: 1.0)
        case .beef:
            return NutritionalValues(protein: 26.0, fats: 10.0, calories: 180, b12: 2.5, iron: 2.6, zinc: 6.3)
        case .pork:
            return NutritionalValues(protein: 20.0, fats: 15.0, calories: 220, b12: 0.8, iron: 1.0, zinc: 2.5)
        case .turkey:
            return NutritionalValues(protein: 22.0, fats: 2.5, calories: 120, b12: 0.7, iron: 1.2, zinc: 2.0)
        case .lamb:
            return NutritionalValues(protein: 25.0, fats: 17.0, calories: 250, b12: 2.0, iron: 2.0, zinc: 5.0)
        case .duck:
            return NutritionalValues(protein: 19.0, fats: 12.0, calories: 190, b12: 0.5, iron: 2.7, zinc: 2.2)
        case .veal:
            return NutritionalValues(protein: 24.0, fats: 6.0, calories: 160, b12: 2.2, iron: 1.8, zinc: 4.5)
        case .minced:
            return NutritionalValues(protein: 17.0, fats: 20.0, calories: 250, b12: 1.8, iron: 2.0, zinc: 4.0)
        }
    }
}

struct NutritionalValues {
    let protein: Double
    let fats: Double
    let calories: Double
    let b12: Double
    let iron: Double
    let zinc: Double
    
    func calculateForWeight(_ weight: Double) -> NutritionalValues {
        let multiplier = weight / 100.0
        return NutritionalValues(
            protein: protein * multiplier,
            fats: fats * multiplier,
            calories: calories * multiplier,
            b12: b12 * multiplier,
            iron: iron * multiplier,
            zinc: zinc * multiplier
        )
    }
}

struct DailyNorms {
    static let b12: Double = 2.4
    static let iron: Double = 14.0
    static let zinc: Double = 10.0
}

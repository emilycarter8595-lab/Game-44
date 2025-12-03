import Foundation
import Observation

@Observable
class MeatDataManager {
    var entries: [MeatEntry] = [] {
        didSet { save() }
    }
    
    static let shared = MeatDataManager()
    private let storageKey = "meat_road_entries"
    
    private init() {
        load()
    }
    
    func addEntry(_ entry: MeatEntry) {
        entries.insert(entry, at: 0)
    }
    
    func deleteEntry(id: UUID) {
        entries.removeAll { $0.id == id }
    }
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([MeatEntry].self, from: data) else {
            return
        }
        entries = decoded
    }
    
    func entries(for period: StatisticsPeriod) -> [MeatEntry] {
        let calendar = Calendar.current
        let now = Date()
        
        return entries.filter { entry in
            switch period {
            case .day:
                return calendar.isDateInToday(entry.date)
            case .week:
                guard let weekStart = calendar.date(byAdding: .day, value: -7, to: now) else { return false }
                return entry.date >= weekStart && entry.date <= now
            case .month:
                guard let monthStart = calendar.date(byAdding: .month, value: -1, to: now) else { return false }
                return entry.date >= monthStart && entry.date <= now
            }
        }
    }
    
    func calculateStats(for entries: [MeatEntry]) -> NutritionalValues {
        var totalProtein: Double = 0
        var totalFats: Double = 0
        var totalCalories: Double = 0
        var totalB12: Double = 0
        var totalIron: Double = 0
        var totalZinc: Double = 0
        
        for entry in entries {
            let values = entry.nutritionalValues
            totalProtein += values.protein
            totalFats += values.fats
            totalCalories += values.calories
            totalB12 += values.b12
            totalIron += values.iron
            totalZinc += values.zinc
        }
        
        return NutritionalValues(
            protein: totalProtein,
            fats: totalFats,
            calories: totalCalories,
            b12: totalB12,
            iron: totalIron,
            zinc: totalZinc
        )
    }
    
    func calculateWeeklyData() -> [DailyStat] {
        let calendar = Calendar.current
        var result: [DailyStat] = []
        
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let dayEntries = entries.filter { calendar.isDate($0.date, inSameDayAs: date) }
                let dayStats = calculateStats(for: dayEntries)
                result.append(DailyStat(date: date, values: dayStats))
            }
        }
        return result.reversed()
    }
}

enum StatisticsPeriod: String, CaseIterable {
    case day = "Day"
    case week = "Week"
    case month = "Month"
}

struct DailyStat: Identifiable {
    let id = UUID()
    let date: Date
    let values: NutritionalValues
}

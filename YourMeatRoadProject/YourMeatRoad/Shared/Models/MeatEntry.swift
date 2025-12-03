import Foundation

struct MeatEntry: Identifiable, Codable {
    let id: UUID
    let meatType: MeatType
    let weight: Double
    let date: Date
    let time: Date
    
    var nutritionalValues: NutritionalValues {
        meatType.nutritionalValues.calculateForWeight(weight)
    }
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: time)
    }
    
    init(id: UUID = UUID(), meatType: MeatType, weight: Double, date: Date = Date(), time: Date = Date()) {
        self.id = id
        self.meatType = meatType
        self.weight = weight
        self.date = date
        self.time = time
    }
}

extension MeatType: Codable {}

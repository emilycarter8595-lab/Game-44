import SwiftUI

struct MeatEntryRow: View {
    let entry: MeatEntry
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(entry.meatType.englishName) — \(Int(entry.weight)) g")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                
                Spacer()
                
                HStack(spacing: 16) {
                    Text(entry.formattedTime)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(4)
                    
                    Button(action: onDelete) {
                        Image.iconDelete
                            .resizable()
                            .renderingMode(.template)
                            .foregroundColor(.meatRoadCrimson)
                            .frame(width: 16, height: 16)
                    }
                }
            }
            
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    statRow(color: .meatRoadGold, label: "Protein:", value: String(format: "%.1f g", entry.nutritionalValues.protein))
                    statRow(color: .white.opacity(0.5), label: "Calories:", value: String(format: "%.0f kcal", entry.nutritionalValues.calories))
                    statRow(color: .meatRoadCrimson, label: "Iron:", value: String(format: "%.1f mg", entry.nutritionalValues.iron))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 8) {
                    statRow(color: .meatRoadCrimson, label: "Fats:", value: String(format: "%.0f g", entry.nutritionalValues.fats))
                    statRow(color: .meatRoadYellow, label: "B12:", value: String(format: "%.0f mcg", entry.nutritionalValues.b12))
                    statRow(color: .meatRoadGold, label: "Zinc:", value: String(format: "%.1f mg", entry.nutritionalValues.zinc))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .background(Color.meatRoadCardInner)
            .cornerRadius(10)
        }
        .padding(12)
        .background(
            LinearGradient(
                colors: [Color.meatRoadCardBackground, Color.meatRoadCardBackgroundSecondary],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
    }
    
    private func statRow(color: Color, label: String, value: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.meatRoadTextSecondary)
            
            Text(value)
                .font(.system(size: 14))
                .foregroundColor(.white)
        }
    }
}

#Preview {
    ZStack {
        Color.meatRoadBackground.ignoresSafeArea()
        MeatEntryRow(
            entry: MeatEntry(meatType: .beef, weight: 160),
            onDelete: {}
        )
        .padding()
    }
}

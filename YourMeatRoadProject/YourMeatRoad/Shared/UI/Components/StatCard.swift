import SwiftUI

enum StatCardType {
    case icon(Image)
    case progress(Double, Color)
}

struct StatCard: View {
    let title: String
    let value: String
    let type: StatCardType
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 12))
                        .foregroundColor(.meatRoadTextSecondary)
                    
                    Text(value)
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white) +
                    Text(" " + unit)
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                switch type {
                case .icon(let image):
                    image
                        .resizable()
                        .renderingMode(.original)
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                case .progress(let percentage, let color):
                    ZStack {
                        Circle()
                            .stroke(color.opacity(0.2), lineWidth: 3)
                        Circle()
                            .trim(from: 0, to: CGFloat(min(percentage, 1.0)))
                            .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        
                        Text("\(Int(percentage * 100))%")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(color)
                    }
                    .frame(width: 48, height: 48)
                }
            }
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
}

#Preview {
    ZStack {
        Color.meatRoadBackground.ignoresSafeArea()
        HStack {
            StatCard(title: "Protein", value: "41.6", type: .icon(.iconProtein), unit: "g")
            StatCard(title: "Vitamin B12", value: "4.0", type: .progress(1.67, .meatRoadYellow), unit: "µg")
        }
        .padding()
    }
}

import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image.iconMeat
                .resizable()
                .renderingMode(.template)
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 64, height: 64)
            
            VStack(spacing: 4) {
                Text("No entries for today")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                
                Text("Start tracking meat consumption")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.4))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 33)
        .background(
            LinearGradient(
                colors: [Color.meatRoadCardBackground, Color.meatRoadCardBackgroundSecondary],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 8)
        .shadow(color: .black.opacity(0.1), radius: 12.5, x: 0, y: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .inset(by: 0.5)
                .stroke(Color.meatRoadBorder, lineWidth: 1)
        )
    }
}

#Preview {
    ZStack {
        Color.black
        EmptyStateView()
            .padding()
    }
}



import SwiftUI

struct InfoView: View {
    private let meats = MeatType.allCases
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<22: return "Good Evening"
        default: return "Hello"
        }
    }
    
    var body: some View {
        ZStack {
            Color.meatRoadBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack(spacing: 12) {
                    ZStack {
                        Color.meatRoadAvatarPlaceholder
                            .frame(width: 40, height: 40)
                            .cornerRadius(14)
                        
                        Image.avatarUser
                            .resizable()
                            .scaledToFill()
                            .frame(width: 40, height: 40)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    }
                    
                    Text(greeting)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                
                ScrollView {
                    VStack(spacing: 24) {
                        HStack {
                            Text("Meat Guide")
                                .font(.system(size: 16))
                                .foregroundColor(.meatRoadGold)
                            Spacer()
                        }
                        
                        VStack(spacing: 0) {
                            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 12) {
                                GridRow {
                                    Text("Meat")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.meatRoadGold)
                                        .frame(width: 80, alignment: .leading)
                                    
                                    Text("Protein")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.meatRoadGold)
                                        .frame(maxWidth: .infinity)
                                    
                                    Text("Fats")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.meatRoadCrimson)
                                        .frame(maxWidth: .infinity)
                                    
                                    Text("Calorie")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white.opacity(0.7))
                                        .frame(maxWidth: .infinity)
                                    
                                    Text("B12")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.meatRoadYellow)
                                        .frame(maxWidth: .infinity)
                                    
                                    Text("Fe")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.meatRoadCrimson)
                                        .frame(maxWidth: .infinity)
                                    
                                    Text("Zn")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.meatRoadGold)
                                        .frame(maxWidth: .infinity)
                                }
                                .padding(.bottom, 8)
                                
                                Divider().background(Color.white.opacity(0.1))
                                
                                ForEach(meats) { meat in
                                    let values = meat.nutritionalValues
                                    GridRow {
                                        Text(meat.englishName)
                                            .font(.system(size: 12))
                                            .foregroundColor(.white)
                                            .frame(width: 80, alignment: .leading)
                                        
                                        Text(String(format: "%.1f", values.protein))
                                            .font(.system(size: 12))
                                            .foregroundColor(.meatRoadGold)
                                            .frame(maxWidth: .infinity)
                                        
                                        Text(String(format: "%.1f", values.fats))
                                            .font(.system(size: 12))
                                            .foregroundColor(.meatRoadCrimson)
                                            .frame(maxWidth: .infinity)
                                        
                                        Text(String(format: "%.0f", values.calories))
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.7))
                                            .frame(maxWidth: .infinity)
                                        
                                        Text(String(format: "%.1f", values.b12))
                                            .font(.system(size: 12))
                                            .foregroundColor(.meatRoadYellow)
                                            .frame(maxWidth: .infinity)
                                        
                                        Text(String(format: "%.1f", values.iron))
                                            .font(.system(size: 12))
                                            .foregroundColor(.meatRoadCrimson)
                                            .frame(maxWidth: .infinity)
                                        
                                        Text(String(format: "%.1f", values.zinc))
                                            .font(.system(size: 12))
                                            .foregroundColor(.meatRoadGold)
                                            .frame(maxWidth: .infinity)
                                    }
                                    
                                    if meat != meats.last {
                                        Divider().background(Color.white.opacity(0.05))
                                    }
                                }
                            }
                            .padding(16)
                            
                            Divider().background(Color.white.opacity(0.1))
                            
                            Text("Per 100g of product")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                                .padding(12)
                                .frame(maxWidth: .infinity)
                                .background(Color.black.opacity(0.2))
                        }
                        .background(
                            LinearGradient(
                                colors: [Color.meatRoadCardBackground, Color.meatRoadCardBackgroundSecondary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(14)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Rectangle()
                                    .fill(Color.meatRoadGold)
                                    .frame(width: 24, height: 2)
                                Text("Daily Norms (EFSA/WHO)")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                normRow(label: "Vitamin B12:", value: "\(DailyNorms.b12) mcg", color: .meatRoadYellow, bg: .meatRoadYellow.opacity(0.1))
                                normRow(label: "Iron:", value: "\(DailyNorms.iron) mg", color: .meatRoadCrimson, bg: .meatRoadCrimson.opacity(0.1))
                                normRow(label: "Zinc:", value: "\(DailyNorms.zinc) mg", color: .meatRoadGold, bg: .meatRoadGold.opacity(0.1))
                            }
                        }
                        .padding(16)
                        .background(Color.meatRoadCardBackground)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.meatRoadGold.opacity(0.2), lineWidth: 1)
                        )
                        
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.meatRoadGold)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Please note:")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.meatRoadGold)
                                
                                Text("All nutritional information provided is approximate, based on average data for raw, unseasoned meat. Actual values can vary due to factors like specific cut, preparation, cooking method, and origin. This content is for general reference only and should not be taken as dietary, medical, or health advice. For personalized recommendations, please consult a qualified nutritionist or healthcare professional.")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.8))
                                    .lineSpacing(4)
                            }
                        }
                        .padding(16)
                        .background(Color.meatRoadCardBackground)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.meatRoadGold.opacity(0.2), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 80)
                }
            }
        }
    }
    
    private func normRow(label: String, value: String, color: Color, bg: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
            Text(value)
                .font(.system(size: 12))
                .foregroundColor(color)
            Spacer()
        }
        .padding(8)
        .background(bg)
        .cornerRadius(10)
    }
}

#Preview {
    InfoView()
}

import SwiftUI

struct TodayView: View {
    @Environment(MeatDataManager.self) var dataManager
    @State private var isShowingAddModal = false
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<22: return "Good Evening"
        default: return "Hello"
        }
    }
    
    private var todaysEntries: [MeatEntry] {
        dataManager.entries(for: .day)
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
                
                Button(action: {
                    isShowingAddModal = true
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(
                                LinearGradient(
                                    colors: [Color.meatRoadButtonGradientStart, Color.meatRoadButtonGradientEnd],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("Add")
                                .font(.system(size: 18, weight: .medium))
                        }
                        .foregroundColor(.black)
                    }
                    .frame(height: 48)
                }
                .padding(.horizontal, 16)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Entries for Today")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                    
                    if todaysEntries.isEmpty {
                        EmptyStateView()
                            .padding(.horizontal, 16)
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(todaysEntries) { entry in
                                    MeatEntryRow(entry: entry) {
                                        dataManager.deleteEntry(id: entry.id)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 80)
                        }
                    }
                    
                    Spacer()
                }
            }
            
            if isShowingAddModal {
                AddEntryView(onAdd: { entry in
                    dataManager.addEntry(entry)
                }, isPresented: $isShowingAddModal)
            }
        }
    }
}

#Preview {
    TodayView()
        .environment(MeatDataManager.shared)
}

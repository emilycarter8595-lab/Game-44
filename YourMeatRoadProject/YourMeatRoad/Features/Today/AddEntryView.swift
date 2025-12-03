import SwiftUI

struct AddEntryView: View {
    let onAdd: (MeatEntry) -> Void
    @Binding var isPresented: Bool
    
    @State private var selectedMeatType: MeatType = .beef
    @State private var weightText: String = ""
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    hideKeyboard()
                    isPresented = false
                }
            
            VStack(spacing: 24) {
                ZStack {
                    Text("Add entry")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    HStack {
                        Spacer()
                        Button(action: {
                            hideKeyboard()
                            isPresented = false
                        }) {
                            Image.iconClose
                                .resizable()
                                .renderingMode(.template)
                                .foregroundColor(.white)
                                .frame(width: 16, height: 16)
                                .padding(8)
                        }
                    }
                }
                
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Select meat")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                        
                        Menu {
                            ForEach(MeatType.allCases) { type in
                                Button(type.englishName) {
                                    selectedMeatType = type
                                }
                            }
                        } label: {
                            HStack {
                                Text(selectedMeatType.englishName)
                                    .font(.system(size: 14))
                                    .foregroundColor(.meatRoadTextSecondary)
                                
                                Spacer()
                                
                                Image.iconErrow
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 16, height: 16)
                                    .foregroundColor(.meatRoadTextSecondary)
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 40)
                            .background(Color.meatRoadInputBackground)
                            .cornerRadius(8)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Weight (grams)")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                        
                        ZStack(alignment: .leading) {
                            if weightText.isEmpty {
                                Text("150")
                                    .font(.system(size: 14))
                                    .foregroundColor(.meatRoadTextPlaceholder)
                                    .padding(.horizontal, 12)
                            }
                            
                            TextField("", text: $weightText)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .frame(height: 40)
                                .background(Color.meatRoadInputBackground)
                                .cornerRadius(8)
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        Spacer()
                                        Button("Done") {
                                            hideKeyboard()
                                        }
                                    }
                                }
                        }
                    }
                }
                
                Button(action: {
                    guard let weight = Double(weightText), weight > 0 else { return }
                    
                    let entry = MeatEntry(
                        meatType: selectedMeatType,
                        weight: weight,
                        date: Date(),
                        time: Date()
                    )
                    
                    hideKeyboard()
                    onAdd(entry)
                    isPresented = false
                }) {
                    Text("Add")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            LinearGradient(
                                colors: [.meatRoadButtonGradientStart, .meatRoadButtonGradientEnd],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(8)
                        .opacity(weightText.isEmpty ? 0.5 : 1.0)
                }
                .disabled(weightText.isEmpty)
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [.meatRoadCardBackground, .meatRoadCardBackgroundSecondary],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(10)
            .shadow(color: Color.black.opacity(0.5), radius: 20, x: 0, y: 10)
            .padding(16)
            .onTapGesture {
                // Dismiss keyboard when tapping on the card itself
                hideKeyboard()
            }
        }
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
        .zIndex(100)
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

#Preview {
    ZStack {
        Color.gray
        AddEntryView(onAdd: { _ in }, isPresented: .constant(true))
    }
}

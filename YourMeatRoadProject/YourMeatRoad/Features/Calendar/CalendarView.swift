import SwiftUI

struct CalendarView: View {
    @Environment(MeatDataManager.self) var dataManager
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<22: return "Good Evening"
        default: return "Hello"
        }
    }
    
    private var entriesForSelectedDate: [MeatEntry] {
        dataManager.entries.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
    
    private var dailyStats: NutritionalValues? {
        if entriesForSelectedDate.isEmpty { return nil }
        return dataManager.calculateStats(for: entriesForSelectedDate)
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
                        VStack(spacing: 20) {
                            HStack(spacing: 6) {
                                Image.iconCalendar
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                Text("Select a date")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            
                            CalendarGrid(
                                selectedDate: $selectedDate,
                                currentMonth: $currentMonth,
                                onNextMonth: nextMonth,
                                onPrevMonth: previousMonth
                            )
                        }
                        .padding(16)
                        .background(
                            LinearGradient(
                                colors: [Color.meatRoadCardBackground, Color.meatRoadCardBackgroundSecondary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(14)
                        
                        if let stats = dailyStats {
                            VStack(spacing: 12) {
                                HStack {
                                    Text(isToday(selectedDate) ? "Today" : formatDate(selectedDate))
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("\(entriesForSelectedDate.count) entry")
                                        .font(.system(size: 14))
                                        .foregroundColor(.meatRoadTextSecondary)
                                }
                                
                                VStack(spacing: 8) {
                                    statSummaryRow(label: "Protein:", value: String(format: "%.1f g", stats.protein), color: .meatRoadGold)
                                    statSummaryRow(label: "Calories:", value: String(format: "%.0f kcal", stats.calories), color: .white.opacity(0.5))
                                    statSummaryRow(label: "Iron:", value: String(format: "%.1f mg (%.0f%%)", stats.iron, (stats.iron / DailyNorms.iron) * 100), color: .meatRoadCrimson)
                                    statSummaryRow(label: "Fats:", value: String(format: "%.1f g", stats.fats), color: .meatRoadCrimson)
                                    statSummaryRow(label: "B12:", value: String(format: "%.1f µg (%.0f%%)", stats.b12, (stats.b12 / DailyNorms.b12) * 100), color: .meatRoadYellow)
                                    statSummaryRow(label: "Zinc:", value: String(format: "%.1f mg (%.0f%%)", stats.zinc, (stats.zinc / DailyNorms.zinc) * 100), color: .meatRoadGold)
                                }
                                .padding(16)
                                .background(Color.meatRoadCardInner)
                                .cornerRadius(10)
                                
                                ForEach(entriesForSelectedDate) { entry in
                                    MeatEntryRow(entry: entry) {
                                        dataManager.deleteEntry(id: entry.id)
                                    }
                                }
                            }
                            .padding(16)
                            .background(Color.meatRoadCardBackground)
                            .cornerRadius(14)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 80)
                }
            }
        }
    }
    
    private func nextMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }
    
    private func previousMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }
    
    private func statSummaryRow(label: String, value: String, color: Color) -> some View {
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
            Spacer()
        }
    }
    
    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

struct CalendarGrid: View {
    @Binding var selectedDate: Date
    @Binding var currentMonth: Date
    let onNextMonth: () -> Void
    let onPrevMonth: () -> Void
    
    private let calendar = Calendar.current
    private let daysOfWeek = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: onPrevMonth) {
                    Image(systemName: "chevron.left")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.2)))
                }
                
                Spacer()
                
                Text(monthYearString(currentMonth))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: onNextMonth) {
                    Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.2)))
                }
            }
            
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Исправлено: Используем явный UUID для каждого элемента Grid, чтобы избежать дубликатов ID
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                ForEach(Array(days().enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        Button(action: {
                            selectedDate = date
                        }) {
                            Text("\(calendar.component(.day, from: date))")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(isSelected(date) ? .black : .white.opacity(0.9))
                                .frame(width: 36, height: 36)
                                .background(isSelected(date) ? AnyView(Color.white) : AnyView(Color.clear))
                                .cornerRadius(8)
                                .overlay(
                                    isToday(date) && !isSelected(date) ?
                                    RoundedRectangle(cornerRadius: 8).stroke(Color.meatRoadGold, lineWidth: 1) : nil
                                )
                        }
                    } else {
                        Text("")
                            .frame(width: 36, height: 36)
                    }
                }
            }
        }
    }
    
    private func monthYearString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    
    private func isSelected(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }
    
    private func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }
    
    private func days() -> [Date?] {
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let startOfMonth = calendar.date(from: components) else { return [] }
        
        var days: [Date?] = []
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        
        for _ in 1..<firstWeekday {
            days.append(nil)
        }
        
        if let range = calendar.range(of: .day, in: .month, for: startOfMonth) {
            for day in range {
                if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                    days.append(date)
                }
            }
        }
        
        return days
    }
}

#Preview {
    CalendarView()
        .environment(MeatDataManager.shared)
}

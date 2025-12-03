import SwiftUI
import Charts

struct StatisticsView: View {
    @Environment(MeatDataManager.self) var dataManager
    @State private var selectedPeriod: StatisticsPeriod = .day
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
    
    private var stats: NutritionalValues {
        let filtered = dataManager.entries(for: selectedPeriod)
        if filtered.isEmpty {
            return NutritionalValues(protein: 0, fats: 0, calories: 0, b12: 0, iron: 0, zinc: 0)
        }
        return dataManager.calculateStats(for: filtered)
    }
    
    private var isEmpty: Bool {
        dataManager.entries(for: selectedPeriod).isEmpty
    }
    
    private var weeklyData: [DailyStat] {
        dataManager.calculateWeeklyData()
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
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Consumption Statistics")
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                            
                            HStack(alignment: .center, spacing: 0) {
                                ForEach(StatisticsPeriod.allCases, id: \.self) { period in
                                    Button(action: {
                                        selectedPeriod = period
                                    }) {
                                        Text(period.rawValue)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(selectedPeriod == period ? .black : Color.meatRoadTextSecondary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                            .background(
                                                selectedPeriod == period ?
                                                AnyView(LinearGradient(colors: [.meatRoadButtonGradientStart, .meatRoadButtonGradientEnd], startPoint: .top, endPoint: .bottom).cornerRadius(12)) :
                                                    AnyView(Color.clear)
                                            )
                                    }
                                }
                            }
                            .padding(4)
                            .frame(height: 38)
                            .background(
                                LinearGradient(
                                    stops: [
                                        Gradient.Stop(color: .meatRoadCardBackground, location: 0.00),
                                        Gradient.Stop(color: .meatRoadCardBackgroundSecondary, location: 1.00),
                                    ],
                                    startPoint: UnitPoint(x: 0.5, y: 0),
                                    endPoint: UnitPoint(x: 0.5, y: 1)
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
                        
                        if selectedPeriod == .day {
                            if isEmpty {
                                EmptyStateView()
                            } else {
                                DayStatsView(stats: stats)
                            }
                        } else if selectedPeriod == .week {
                            WeekChartsView(data: weeklyData)
                        } else {
                            MonthChartsView(data: weeklyData)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 80)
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

struct DayStatsView: View {
    let stats: NutritionalValues
    
    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(title: "Protein", value: String(format: "%.1f", stats.protein), type: .icon(.iconProtein), unit: "g")
                StatCard(title: "Fats", value: String(format: "%.1f", stats.fats), type: .icon(.iconFats), unit: "g")
                StatCard(title: "Calories", value: String(format: "%.0f", stats.calories), type: .icon(.iconCalories), unit: "kcal")
                StatCard(title: "Vitamin B12", value: String(format: "%.1f", stats.b12), type: .progress(stats.b12 / DailyNorms.b12, .meatRoadYellow), unit: "µg")
                StatCard(title: "Iron", value: String(format: "%.1f", stats.iron), type: .progress(stats.iron / DailyNorms.iron, .meatRoadCrimson), unit: "mg")
                StatCard(title: "Zinc", value: String(format: "%.1f", stats.zinc), type: .progress(stats.zinc / DailyNorms.zinc, .meatRoadGold), unit: "mg")
            }
            
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Rectangle()
                        .fill(Color.meatRoadGold)
                        .frame(width: 24, height: 2)
                    Text("Daily values (EFSA/WHO)")
                        .font(.system(size: 12))
                        .foregroundColor(.meatRoadGold)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    legendItem(color: .meatRoadYellow, text: "B12: \(DailyNorms.b12) µg")
                    legendItem(color: .meatRoadCrimson, text: "Iron: \(DailyNorms.iron) mg")
                    legendItem(color: .meatRoadGold, text: "Zinc: \(DailyNorms.zinc) mg")
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(cardGradient)
            .cornerRadius(14)
        }
    }
    
    private func legendItem(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

struct WeekChartsView: View {
    let data: [DailyStat]
    
    var body: some View {
        VStack(spacing: 16) {
            ChartCard(title: "Proteins, Fats and Calories") {
                VStack(spacing: 12) {
                    Chart(data) { item in
                        BarMark(
                            x: .value("Date", item.date, unit: .day),
                            y: .value("Protein", item.values.protein)
                        )
                        .foregroundStyle(Color.meatRoadGold)
                        .position(by: .value("Type", "Protein"))
                        
                        BarMark(
                            x: .value("Date", item.date, unit: .day),
                            y: .value("Fats", item.values.fats)
                        )
                        .foregroundStyle(Color.meatRoadCrimson)
                        .position(by: .value("Type", "Fats"))
                        
                        BarMark(
                            x: .value("Date", item.date, unit: .day),
                            y: .value("Calories", item.values.calories / 10)
                        )
                        .foregroundStyle(Color.gray)
                        .position(by: .value("Type", "Calories"))
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day)) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel(format: .dateTime.day().month(.abbreviated).locale(Locale(identifier: "en_US")))
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel()
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .frame(height: 180)
                    
                    HStack(spacing: 16) {
                        chartLegendItem(color: .meatRoadGold, text: "Protein")
                        chartLegendItem(color: .meatRoadCrimson, text: "Fats")
                        chartLegendItem(color: .gray, text: "Calories")
                    }
                }
            }
            
            ChartCard(title: "Vitamin B12") {
                VStack(spacing: 12) {
                    let maxB12 = max(data.map { $0.values.b12 }.max() ?? 0, DailyNorms.b12 * 1.2)
                    
                    Chart {
                        ForEach(data) { item in
                            LineMark(
                                x: .value("Date", item.date, unit: .day),
                                y: .value("B12", item.values.b12)
                            )
                            .foregroundStyle(Color.meatRoadYellow)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Date", item.date, unit: .day),
                                y: .value("B12", item.values.b12)
                            )
                            .foregroundStyle(Color.meatRoadYellow)
                            .symbolSize(30)
                        }
                        
                        RuleMark(y: .value("Norm", DailyNorms.b12))
                            .foregroundStyle(Color.meatRoadYellow)
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [5]))
                    }
                    .chartYScale(domain: 0...maxB12)
                    .chartOverlay { proxy in
                        GeometryReader { geo in
                            let normY = proxy.position(forY: DailyNorms.b12) ?? 0
                            Text("norm")
                                .font(.system(size: 10))
                                .foregroundColor(.meatRoadYellow)
                                .padding(.horizontal, 4)
                                .background(Color.meatRoadCardBackground)
                                .position(x: geo.size.width / 2, y: normY)
                        }
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day)) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel(format: .dateTime.day().month(.abbreviated).locale(Locale(identifier: "en_US")))
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel()
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .frame(height: 180)
                    
                    HStack(spacing: 16) {
                        chartLegendItem(color: .meatRoadYellow, text: "B12")
                    }
                }
            }
            
            ChartCard(title: "Iron and Zinc") {
                VStack(spacing: 12) {
                    let maxIron = max(data.map { $0.values.iron }.max() ?? 0, DailyNorms.iron * 1.2)
                    let maxZinc = max(data.map { $0.values.zinc }.max() ?? 0, DailyNorms.zinc * 1.2)
                    let maxValue = max(maxIron, maxZinc)
                    
                    Chart {
                        ForEach(data) { item in
                            LineMark(
                                x: .value("Date", item.date, unit: .day),
                                y: .value("Iron", item.values.iron),
                                series: .value("Type", "Iron")
                            )
                            .foregroundStyle(Color.meatRoadCrimson)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Date", item.date, unit: .day),
                                y: .value("Iron", item.values.iron)
                            )
                            .foregroundStyle(Color.meatRoadCrimson)
                            .symbolSize(30)
                        }
                        
                        ForEach(data) { item in
                            LineMark(
                                x: .value("Date", item.date, unit: .day),
                                y: .value("Zinc", item.values.zinc),
                                series: .value("Type", "Zinc")
                            )
                            .foregroundStyle(Color.meatRoadGold)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Date", item.date, unit: .day),
                                y: .value("Zinc", item.values.zinc)
                            )
                            .foregroundStyle(Color.meatRoadGold)
                            .symbolSize(30)
                        }
                        
                        RuleMark(y: .value("Iron Norm", DailyNorms.iron))
                            .foregroundStyle(Color.meatRoadYellow)
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [5]))
                    }
                    .chartYScale(domain: 0...maxValue)
                    .chartOverlay { proxy in
                        GeometryReader { geo in
                            let normY = proxy.position(forY: DailyNorms.iron) ?? 0
                            Text("norm")
                                .font(.system(size: 10))
                                .foregroundColor(.meatRoadYellow)
                                .padding(.horizontal, 4)
                                .background(Color.meatRoadCardBackground)
                                .position(x: geo.size.width / 2, y: normY)
                        }
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day)) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel(format: .dateTime.day().month(.abbreviated).locale(Locale(identifier: "en_US")))
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel()
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .frame(height: 180)
                    
                    HStack(spacing: 16) {
                        chartLegendItem(color: .meatRoadCrimson, text: "Iron")
                        chartLegendItem(color: .meatRoadGold, text: "Zinc")
                    }
                }
            }
        }
    }
    
    private func chartLegendItem(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(text)
                .font(.system(size: 10))
                .foregroundColor(color)
        }
    }
}

struct MonthChartsView: View {
    let data: [DailyStat]
    
    private var weeklyAverages: [WeeklyAverage] {
        let calendar = Calendar.current
        var weekData: [Int: [NutritionalValues]] = [:]
        
        for stat in data {
            let weekOfMonth = calendar.component(.weekOfMonth, from: stat.date)
            if weekData[weekOfMonth] == nil {
                weekData[weekOfMonth] = []
            }
            weekData[weekOfMonth]?.append(stat.values)
        }
        
        return (1...4).map { week in
            let values = weekData[week] ?? []
            let count = Double(max(values.count, 1))
            return WeeklyAverage(
                week: week,
                protein: values.reduce(0) { $0 + $1.protein } / count,
                fats: values.reduce(0) { $0 + $1.fats } / count,
                calories: values.reduce(0) { $0 + $1.calories } / count,
                b12: values.reduce(0) { $0 + $1.b12 } / count,
                iron: values.reduce(0) { $0 + $1.iron } / count,
                zinc: values.reduce(0) { $0 + $1.zinc } / count
            )
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                InfoCard(title: "Protein", trendUp: true)
                InfoCard(title: "B12", trendUp: true)
                InfoCard(title: "Iron", trendUp: false)
            }
            
            ChartCard(title: "Average Values per Week") {
                VStack(spacing: 12) {
                    Chart {
                        ForEach(weeklyAverages) { item in
                            LineMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Protein", item.protein),
                                series: .value("Type", "Protein")
                            )
                            .foregroundStyle(Color.meatRoadGold)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Protein", item.protein)
                            )
                            .foregroundStyle(Color.meatRoadGold)
                            .symbolSize(30)
                        }
                        
                        ForEach(weeklyAverages) { item in
                            LineMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Fats", item.fats),
                                series: .value("Type", "Fats")
                            )
                            .foregroundStyle(Color.meatRoadCrimson)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Fats", item.fats)
                            )
                            .foregroundStyle(Color.meatRoadCrimson)
                            .symbolSize(30)
                        }
                        
                        ForEach(weeklyAverages) { item in
                            LineMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Calories", item.calories / 10),
                                series: .value("Type", "Calories")
                            )
                            .foregroundStyle(Color.gray)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Calories", item.calories / 10)
                            )
                            .foregroundStyle(Color.gray)
                            .symbolSize(30)
                        }
                    }
                    .chartXAxis {
                        AxisMarks { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel()
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel()
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .frame(height: 180)
                    
                    HStack(spacing: 16) {
                        chartLegendItem(color: .meatRoadGold, text: "Protein")
                        chartLegendItem(color: .meatRoadCrimson, text: "Fats")
                        chartLegendItem(color: .gray, text: "Calories")
                    }
                }
            }
            
            ChartCard(title: "Micronutrients (average per day)") {
                VStack(spacing: 12) {
                    Chart {
                        ForEach(weeklyAverages) { item in
                            LineMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("B12", item.b12),
                                series: .value("Type", "B12")
                            )
                            .foregroundStyle(Color.meatRoadYellow)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("B12", item.b12)
                            )
                            .foregroundStyle(Color.meatRoadYellow)
                            .symbolSize(30)
                        }
                        
                        ForEach(weeklyAverages) { item in
                            LineMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Iron", item.iron),
                                series: .value("Type", "Iron")
                            )
                            .foregroundStyle(Color.meatRoadCrimson)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Iron", item.iron)
                            )
                            .foregroundStyle(Color.meatRoadCrimson)
                            .symbolSize(30)
                        }
                        
                        ForEach(weeklyAverages) { item in
                            LineMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Zinc", item.zinc),
                                series: .value("Type", "Zinc")
                            )
                            .foregroundStyle(Color.meatRoadGold)
                            .interpolationMethod(.linear)
                            
                            PointMark(
                                x: .value("Week", "Week \(item.week)"),
                                y: .value("Zinc", item.zinc)
                            )
                            .foregroundStyle(Color.meatRoadGold)
                            .symbolSize(30)
                        }
                    }
                    .chartXAxis {
                        AxisMarks { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel()
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(Color.gray.opacity(0.3))
                            AxisValueLabel()
                                .foregroundStyle(Color.meatRoadChartAxis)
                        }
                    }
                    .frame(height: 180)
                    
                    HStack(spacing: 16) {
                        chartLegendItem(color: .meatRoadYellow, text: "B12")
                        chartLegendItem(color: .meatRoadCrimson, text: "Iron")
                        chartLegendItem(color: .meatRoadGold, text: "Zinc")
                    }
                }
            }
        }
    }
    
    private func chartLegendItem(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(text)
                .font(.system(size: 10))
                .foregroundColor(color)
        }
    }
}

struct WeeklyAverage: Identifiable {
    let id = UUID()
    let week: Int
    let protein: Double
    let fats: Double
    let calories: Double
    let b12: Double
    let iron: Double
    let zinc: Double
}

struct InfoCard: View {
    let title: String
    let trendUp: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            Image(systemName: trendUp ? "chart.line.uptrend.xyaxis" : "chart.line.downtrend.xyaxis")
                .font(.system(size: 12))
                .foregroundColor(trendUp ? .meatRoadCrimson : .meatRoadYellow)
        }
        .padding(13)
        .background(cardGradient)
        .cornerRadius(14)
        .cardShadowAndBorder()
    }
}

struct ChartCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Rectangle()
                    .fill(Color.meatRoadGold)
                    .frame(width: 16, height: 2)
                
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(.white)
            }
            
            content()
        }
        .padding(16)
        .background(cardGradient)
        .cornerRadius(14)
        .cardShadowAndBorder()
    }
}

private var cardGradient: LinearGradient {
    LinearGradient(
        stops: [
            Gradient.Stop(color: .meatRoadCardBackground, location: 0.00),
            Gradient.Stop(color: .meatRoadCardBackgroundSecondary, location: 1.00),
        ],
        startPoint: UnitPoint(x: 0.5, y: 0),
        endPoint: UnitPoint(x: 0.5, y: 1)
    )
}

extension View {
    func cardShadowAndBorder() -> some View {
        self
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
    StatisticsView()
        .environment(MeatDataManager.shared)
}

import SwiftUI

struct TabBarView: View {
    @State private var selectedTab: TabItem = .today
    
    init() {
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                StatisticsView()
                    .tag(TabItem.statistics)
                
                TodayView()
                    .tag(TabItem.today)
                
                CalendarView()
                    .tag(TabItem.calendar)
                
                InfoView()
                    .tag(TabItem.info)
            }
            
            VStack(spacing: 0) {
                Divider()
                    .background(Color.meatRoadCardBackgroundSecondary)
                
                HStack {
                    ForEach(TabItem.allCases, id: \.self) { tab in
                        Button(action: {
                            selectedTab = tab
                        }) {
                            VStack(spacing: 4) {
                                (selectedTab == tab ? tab.iconSelected : tab.icon)
                                    .resizable()
                                    .renderingMode(.template)
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                
                                Text(tab.rawValue)
                                    .font(.system(size: 10, weight: .medium))
                            }
                            .foregroundColor(selectedTab == tab ? .meatRoadGold : .meatRoadTextSecondary)
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 2)
            }
            .background(Color.meatRoadBackground.opacity(0.95))
            .background(.ultraThinMaterial)
        }
        .ignoresSafeArea(.keyboard)
    }
}

enum TabItem: String, CaseIterable {
    case statistics = "Statistics"
    case today = "Today"
    case calendar = "Calendar"
    case info = "Info"
    
    var icon: Image {
        switch self {
        case .statistics: return .iconStatisticOff
        case .today: return .iconTodayOff
        case .calendar: return .iconCalendarOff
        case .info: return .iconInfoOff
        }
    }
    
    var iconSelected: Image {
        switch self {
        case .statistics: return .iconStatisticOn
        case .today: return .iconTodayOn
        case .calendar: return .iconCalendarOn
        case .info: return .iconInfoOn
        }
    }
}

#Preview {
    TabBarView()
        .environment(MeatDataManager.shared)
}

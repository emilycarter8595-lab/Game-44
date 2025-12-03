import SwiftUI

@main
struct YourMeatRoadApp: App {
    @State private var dataManager = MeatDataManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(dataManager)
        }
    }
}

import SwiftUI

@main
struct NotepinApp: App {
    let persistenceController = PersistenceController.shared

    // App settings for demo; user can change via SettingsView
    @AppStorage("pinByDefault") var pinByDefault: Bool = false
    @AppStorage("columns") var columns: Int = 1
    @AppStorage("sortOption") var sortOption: Int = 0 // 0=Priority,1=RecentFirst,2=RecentLast

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

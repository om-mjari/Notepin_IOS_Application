import SwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @State private var selectedTab = 0
    @State private var showAddSheet = false

    var body: some View {
        TabView(selection: $selectedTab) {

            // HOME TAB
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label("Home", systemImage: "list.bullet") }
                .tag(0)

            // STARRED TAB
            StarredView(selectedTab: $selectedTab)
                .tabItem { Label("Starred", systemImage: "pin.fill") }
                .tag(1)

            // COMPLETED TAB
            CompletedView(selectedTab: $selectedTab)
                .tabItem { Label("Completed", systemImage: "checkmark.circle") }
                .tag(2)

            // ADD BUTTON TAB
            Text("") // Empty view – only used to trigger Add form
                .tabItem { Label("Add", systemImage: "plus.circle.fill") }
                .tag(3)
                .onAppear {
                    DispatchQueue.main.async {
                        showAddSheet = true
                    }
                }

            // SETTINGS / MORE TAB
            SettingsView()
                .tabItem { Label("More", systemImage: "ellipsis.circle") }
                .tag(4)
        }
        .sheet(isPresented: $showAddSheet) {
            AddEditNoteView(selectedTab: $selectedTab)
                .environment(\.managedObjectContext, viewContext)
        }
    }
}

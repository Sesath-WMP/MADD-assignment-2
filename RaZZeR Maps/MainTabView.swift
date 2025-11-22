import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showSettings = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                MapHomeView()
                    .navigationTitle("Local Events")
            }
            .tabItem {
                Label("Map", systemImage: "map")
            }
            .tag(0)
            
            NavigationStack {
                EventListView()
                    .navigationTitle("Events")
            }
            .tabItem {
                Label("Events", systemImage: "list.bullet")
            }
            .tag(1)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .tint(AppTheme.primary)
    }
}

#Preview {
    MainTabView()
        .environment(\.managedObjectContext, EventStore().container.viewContext)
        .environmentObject(EventViewModel())
}
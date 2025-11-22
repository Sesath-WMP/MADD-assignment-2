import SwiftUI
import CoreData

@main
struct LocalEventFinderApp: App {
    @StateObject private var eventStore = EventStore()
    @StateObject private var viewModel = EventViewModel()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.managedObjectContext, eventStore.container.viewContext)
                .environmentObject(viewModel)
                .onAppear {
                    Task {
                        await viewModel.loadEvents()
                    }
                }
        }
    }
}
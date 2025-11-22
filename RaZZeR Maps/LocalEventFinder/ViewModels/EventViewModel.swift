import Foundation
import CoreLocation
import CoreData

@MainActor
class EventViewModel: ObservableObject {
    @Published var events: [Event] = []
    @Published var savedEventIds: Set<String> = []
    @Published var isLoading = false
    @Published var error: Error?
    
    private let eventService = EventService()
    private let eventStore: EventStore
    
    init(eventStore: EventStore = EventStore()) {
        self.eventStore = eventStore
    }
    
    // MARK: - Public Methods
    
    func loadEvents() async {
        isLoading = true
        error = nil
        
        do {
            // Try to load from network first, fall back to local JSON
            events = try await eventService.fetchEvents()
            // If network fails, it will throw and we'll catch it below
        } catch {
            // If we have no events and no saved events, try loading from local JSON
            if events.isEmpty {
                do {
                    events = try await eventService.loadLocalEvents()
                } catch {
                    self.error = error
                }
            } else {
                self.error = error
            }
        }
        
        // Load saved events from Core Data
        loadSavedEventIds()
        isLoading = false
    }
    
    func toggleSaveEvent(_ event: Event) {
        if isEventSaved(event) {
            eventStore.deleteEvent(withId: event.id)
            savedEventIds.remove(event.id)
        } else {
            eventStore.saveEvent(event)
            savedEventIds.insert(event.id)
        }
    }
    
    func isEventSaved(_ event: Event) -> Bool {
        savedEventIds.contains(event.id)
    }
    
    // MARK: - Private Methods
    
    private func loadSavedEventIds() {
        let context = eventStore.container.viewContext
        let fetchRequest: NSFetchRequest<EventEntity> = EventEntity.fetchRequest()
        
        do {
            let savedEvents = try context.fetch(fetchRequest)
            savedEventIds = Set(savedEvents.compactMap { $0.id })
        } catch {
            print("Failed to fetch saved events: \(error)")
        }
    }
    
    // MARK: - Filtering
    
    func events(in category: String?) -> [Event] {
        guard let category = category, !category.isEmpty else {
            return events
        }
        return events.filter { $0.category == category }
    }
    
    func uniqueCategories() -> [String] {
        let categories = Set(events.map { $0.category })
        return Array(categories).sorted()
    }
}

// MARK: - Preview Support
#if DEBUG
extension EventViewModel {
    static var preview: EventViewModel {
        let viewModel = EventViewModel()
        viewModel.events = Event.sampleEvents
        viewModel.savedEventIds = ["1"]
        return viewModel
    }
}
#endif

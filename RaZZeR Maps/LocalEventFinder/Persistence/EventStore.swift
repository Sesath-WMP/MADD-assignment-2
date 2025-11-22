import CoreData

class EventStore: ObservableObject {
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "EventData")
        
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error as NSError? {
                fatalError("Failed to load Core Data stack: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    // MARK: - CRUD Operations
    
    func saveEvent(_ event: Event) {
        let context = container.viewContext
        let eventEntity = EventEntity(context: context)
        
        eventEntity.id = event.id
        eventEntity.title = event.title
        eventEntity.eventDescription = event.description
        eventEntity.date = event.date
        eventEntity.category = event.category
        eventEntity.imageName = event.imageName
        eventEntity.locationName = event.location.name
        eventEntity.latitude = event.location.latitude
        eventEntity.longitude = event.location.longitude
        
        saveContext()
    }
    
    func deleteEvent(withId id: String) {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<EventEntity> = EventEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", id)
        
        do {
            let events = try context.fetch(fetchRequest)
            for event in events {
                context.delete(event)
            }
            saveContext()
        } catch {
            print("Failed to delete event: \(error)")
        }
    }
    
    func isEventSaved(_ event: Event) -> Bool {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<EventEntity> = EventEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", event.id)
        fetchRequest.fetchLimit = 1
        
        do {
            let count = try context.count(for: fetchRequest)
            return count > 0
        } catch {
            print("Error checking if event is saved: \(error)")
            return false
        }
    }
    
    private func saveContext() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

// MARK: - Preview Support
#if DEBUG
extension EventStore {
    static var preview: EventStore = {
        let result = EventStore(inMemory: true)
        let viewContext = result.container.viewContext
        
        for event in Event.sampleEvents {
            let newEvent = EventEntity(context: viewContext)
            newEvent.id = event.id
            newEvent.title = event.title
            newEvent.eventDescription = event.description
            newEvent.date = event.date
            newEvent.category = event.category
            newEvent.imageName = event.imageName
            newEvent.locationName = event.location.name
            newEvent.latitude = event.location.latitude
            newEvent.longitude = event.location.longitude
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        
        return result
    }()
}
#endif

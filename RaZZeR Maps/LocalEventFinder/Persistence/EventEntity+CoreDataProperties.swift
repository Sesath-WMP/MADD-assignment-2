import Foundation
import CoreData

extension EventEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<EventEntity> {
        return NSFetchRequest<EventEntity>(entityName: "EventEntity")
    }

    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var eventDescription: String?
    @NSManaged public var date: Date?
    @NSManaged public var category: String?
    @NSManaged public var imageName: String?
    @NSManaged public var locationName: String?
    @NSManaged public var latitude: Double
    @NSManaged public var longitude: Double
    
    // Helper computed property to convert to Event model
    var toEvent: Event? {
        guard let id = id,
              let title = title,
              let description = eventDescription,
              let date = date,
              let category = category,
              let imageName = imageName,
              let locationName = locationName else {
            return nil
        }
        
        return Event(
            id: id,
            title: title,
            description: description,
            date: date,
            category: category,
            imageName: imageName,
            location: Event.Location(
                name: locationName,
                latitude: latitude,
                longitude: longitude
            )
        )
    }
}

extension EventEntity : Identifiable {}

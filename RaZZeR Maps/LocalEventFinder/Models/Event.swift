import Foundation
import CoreLocation

struct Event: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let date: Date
    let category: String
    let imageName: String
    let location: Location
    
    struct Location: Codable, Identifiable {
        // Synthetic identity for SwiftUI Map annotationItems; not encoded/decoded from JSON
        let id = UUID()
        let name: String
        let latitude: Double
        let longitude: Double
        
        var coordinate: CLLocationCoordinate2D {
            CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
        
        private enum CodingKeys: String, CodingKey { case name, latitude, longitude }
    }
}

// MARK: - Sample Data
#if DEBUG
extension Event {
    static let sampleEvents: [Event] = [
        Event(
            id: "1",
            title: "Tech Conference 2023",
            description: "Annual technology conference featuring the latest in software development and AI.",
            date: Date().addingTimeInterval(86400 * 7), // 7 days from now
            category: "Technology",
            imageName: "event-tech",
            location: Event.Location(name: "Convention Center", latitude: 37.33182, longitude: -122.03118)
        ),
        Event(
            id: "2",
            title: "Jazz Night",
            description: "An evening of smooth jazz with local artists and special guests.",
            date: Date().addingTimeInterval(86400 * 2), // 2 days from now
            category: "Music",
            imageName: "event-jazz",
            location: Event.Location(name: "Downtown Jazz Club", latitude: 37.33472, longitude: -122.00893)
        )
    ]
}
#endif

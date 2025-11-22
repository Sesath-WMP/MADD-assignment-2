import Foundation

class EventService {
    private let networkClient: NetworkClient
    
    init(networkClient: NetworkClient = HTTPNetworkClient()) {
        self.networkClient = networkClient
    }
    
    // MARK: - Public Methods
    
    func fetchEvents() async throws -> [Event] {
        // In a real app, this would be a network call
        // For now, we'll use the local JSON as a fallback
        return try await loadLocalEvents()
    }
    
    func loadLocalEvents() async throws -> [Event] {
        guard let url = Bundle.main.url(forResource: "events", withExtension: "json") else {
            throw NSError(domain: "com.localEventFinder", code: 404, userInfo: [NSLocalizedDescriptionKey: "events.json not found"])
        }
        
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try decoder.decode([Event].self, from: data)
    }
}

// MARK: - Network Client Protocol
protocol NetworkClient {
    func request<T: Decodable>(_ endpoint: URL) async throws -> T
}

// MARK: - Default Network Client Implementation
class HTTPNetworkClient: NetworkClient {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func request<T: Decodable>(_ endpoint: URL) async throws -> T {
        let (data, response) = try await session.data(from: endpoint)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(domain: "NetworkError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NSError(domain: "NetworkError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode)"])
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try decoder.decode(T.self, from: data)
    }
}

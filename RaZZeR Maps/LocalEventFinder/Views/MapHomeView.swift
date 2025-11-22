import SwiftUI
import MapKit

struct MapHomeView: View {
    @EnvironmentObject private var viewModel: EventViewModel
    @StateObject private var locationManager = LocationManager()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.3346, longitude: -122.0090),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    @State private var selectedEvent: Event?
    @State private var showEventList = false
    @State private var searchText = ""
    @State private var showFilters = false
    @State private var selectedCategory: String?
    
    var filteredEvents: [Event] {
        viewModel.events.filter { event in
            (searchText.isEmpty || event.title.localizedCaseInsensitiveContains(searchText)) &&
            (selectedCategory == nil || event.category == selectedCategory)
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Map View
            Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: filteredEvents) { event in
                MapAnnotation(coordinate: event.location.coordinate) {
                    MapPinView(event: event) {
                        selectedEvent = event
                    }
                }
            }
            .edgesIgnoringSafeArea(.top)
            .onAppear {
                // Request location permission and begin updates
                locationManager.requestWhenInUse()
            }
            
            // Search Bar
            VStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search events...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button(action: { showFilters.toggle() }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .imageScale(.large)
                            .foregroundColor(selectedCategory != nil ? AppTheme.primary : .gray)
                    }
                }
                .padding()
                .background(Color(UIColor.systemBackground))
                .cornerRadius(10)
                .shadow(radius: 5)
                .padding()
                
                Spacer()
            }
            
            // Floating action buttons
            VStack(spacing: 16) {
                // Toggle list view button
                Button(action: { showEventList.toggle() }) {
                    Image(systemName: "list.bullet")
                        .font(.title2)
                        .frame(width: 50, height: 50)
                        .background(AppTheme.gradient)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                        .shadow(radius: 5)
                }
                
                // Center on user location button
                Button(action: centerOnUserLocation) {
                    Image(systemName: "location.fill")
                        .font(.title2)
                        .frame(width: 50, height: 50)
                        .background(AppTheme.gradient)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                        .shadow(radius: 5)
                }
            }
            .padding()
        }
        .sheet(isPresented: $showEventList) {
            EventListSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .interactiveDismissDisabled(false)
        }
        .sheet(item: $selectedEvent) { event in
            EventDetailView(event: event)
        }
        .sheet(isPresented: $showFilters) {
            CategoryFilterView(selectedCategory: $selectedCategory, categories: viewModel.uniqueCategories())
        }
    }
    
    private func centerOnUserLocation() {
        if let loc = locationManager.currentLocation {
            withAnimation {
                region.center = loc.coordinate
                region.span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            }
        } else if let firstEvent = viewModel.events.first {
            withAnimation {
                region.center = firstEvent.location.coordinate
                region.span = MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            }
        }
    }
}

// MARK: - Subviews

private struct MapPinView: View {
    let event: Event
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: "mappin.circle.fill")
                    .font(.title)
                    .foregroundColor(AppTheme.primary)
                Text(event.title)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(5)
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(5)
            }
        }
    }
}

// A wrapper to present the list with navigation and a close button
private struct EventListSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            EventListView()
                .navigationTitle("Events")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}

// MARK: - Preview

#Preview {
    MapHomeView()
        .environmentObject(EventViewModel.preview)
}

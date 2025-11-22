import SwiftUI
import MapKit

struct EventDetailView: View {
    let event: Event
    @EnvironmentObject private var viewModel: EventViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var isSaved: Bool = false
    @State private var showShareSheet = false
    @State private var showMap = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Event Image
                ZStack(alignment: .topTrailing) {
                    // In a real app, this would load from a URL
                    // For now, we'll use a placeholder
                    Image(systemName: "photo")
                        .resizable()
                        .aspectRatio(16/9, contentMode: .fill)
                        .frame(height: 200)
                        .clipped()
                        .overlay(
                            LinearGradient(
                                gradient: Gradient(colors: [.clear, .black.opacity(0.5)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    
                    // Category badge
                    Text(event.category.uppercased())
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.primary.opacity(0.95))
                        .foregroundColor(.white)
                        .cornerRadius(4)
                        .padding(8)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 16) {
                    // Title and Save button
                    HStack(alignment: .top) {
                        Text(event.title)
                            .font(.title)
                            .fontWeight(.bold)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Spacer()
                        
                        Button(action: toggleSave) {
                            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                                .font(.title2)
                                .foregroundColor(isSaved ? AppTheme.primary : .primary)
                                .padding(8)
                                .background(Color(.systemBackground).opacity(0.8))
                                .clipShape(Circle())
                                .shadow(radius: 2)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                    }
                    
                    // Date and Time
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.secondary)
                        Text(event.date.formatted(date: .complete, time: .shortened))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Location
                    HStack(alignment: .top) {
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundColor(.secondary)
                            .padding(.top, 2)
                        
                        VStack(alignment: .leading) {
                            Text("Location")
                                .font(.headline)
                            Text(event.location.name)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Button(action: { showMap = true }) {
                                Text("Open in Maps")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.primary)
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 8)
                    
                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About")
                            .font(.headline)
                        
                        Text(event.description)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 8)
                }
                .padding()
                
                // Map Preview
                Map(coordinateRegion: .constant(MKCoordinateRegion(
                    center: event.location.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )), interactionModes: [])
                .frame(height: 200)
                .cornerRadius(12)
                .padding()
                .onTapGesture {
                    showMap = true
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showShareSheet = true }) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(activityItems: [event.title, event.description])
        }
        .sheet(isPresented: $showMap) {
            MapView(location: event.location)
                .edgesIgnoringSafeArea(.all)
        }
        .onAppear {
            isSaved = viewModel.isEventSaved(event)
        }
        .tint(AppTheme.primary)
    }
    
    private func toggleSave() {
        withAnimation {
            viewModel.toggleSaveEvent(event)
            isSaved = viewModel.isEventSaved(event)
        }
    }
}

// MARK: - Subviews

private struct MapView: View {
    let location: Event.Location
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Map(coordinateRegion: .constant(MKCoordinateRegion(
                center: location.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )), annotationItems: [location]) { location in
                MapMarker(coordinate: location.coordinate, tint: AppTheme.primary)
            }
            .edgesIgnoringSafeArea(.all)
            .navigationTitle(location.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .bottomBar) {
                    Button(action: openInMaps) {
                        Label("Open in Maps", systemImage: "arrow.turn.up.right")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                }
            }
        }
    }
    
    private func openInMaps() {
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: location.coordinate))
        mapItem.name = location.name
        mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault])
    }
}

// Helper view for sharing
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    NavigationView {
        EventDetailView(event: Event.sampleEvents[0])
            .environmentObject(EventViewModel.preview)
    }
}

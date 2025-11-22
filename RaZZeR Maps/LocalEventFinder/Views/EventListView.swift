import SwiftUI

struct EventListView: View {
    @EnvironmentObject private var viewModel: EventViewModel
    @State private var searchText = ""
    @State private var selectedCategory: String?
    @State private var showFilters = false
    @State private var isRefreshing = false
    
    var filteredEvents: [Event] {
        viewModel.events.filter { event in
            (searchText.isEmpty || 
             event.title.localizedCaseInsensitiveContains(searchText) || 
             event.description.localizedCaseInsensitiveContains(searchText)) &&
            (selectedCategory == nil || event.category == selectedCategory)
        }
        .sorted { $0.date < $1.date } // Sort by date
    }
    
    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.events.isEmpty {
                ProgressView("Loading events...")
            } else if filteredEvents.isEmpty {
                ContentUnavailableView(
                    "No Events",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("No events found. Try adjusting your filters.")
                )
            } else {
                List {
                    ForEach(filteredEvents) { event in
                        HStack(alignment: .center, spacing: 12) {
                            // Tappable area navigates to details
                            NavigationLink(destination: EventDetailView(event: event)) {
                                EventCard(event: event)
                            }
                            
                            // Separate save button stays fully tappable inside List row
                            SaveToggleButton(event: event)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.plain)
                .refreshable {
                    await refresh()
                }
            }
        }
        .navigationTitle("Events")
        .searchable(text: $searchText, prompt: "Search events...")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showFilters = true }) {
                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                        .symbolVariant(selectedCategory == nil ? .none : .fill)
                }
            }
        }
        .sheet(isPresented: $showFilters) {
            CategoryFilterView(selectedCategory: $selectedCategory, 
                             categories: viewModel.uniqueCategories())
        }
        .task {
            if viewModel.events.isEmpty {
                await viewModel.loadEvents()
            }
        }
        .tint(AppTheme.primary)
    }
    
    private func refresh() async {
        isRefreshing = true
        await viewModel.loadEvents()
        isRefreshing = false
    }
}

// MARK: - Event Card View

struct EventCard: View {
    let event: Event
    @EnvironmentObject private var viewModel: EventViewModel
    @State private var isSaved: Bool = false
    
    // For matched geometry effect
    @Namespace private var animation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header with category and date
            HStack {
                Text(event.category.uppercased())
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.primary.opacity(0.15))
                    .foregroundColor(AppTheme.primary)
                    .cornerRadius(4)
                
                Spacer()
                
                Text(event.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Event title
            Text(event.title)
                .font(.headline)
                .lineLimit(2)
            
            // Location
            HStack {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(.secondary)
                Text(event.location.name)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.primary.opacity(0.15), lineWidth: 1)
        )
    }
}

// Dedicated Save button to avoid NavigationLink gesture conflicts
private struct SaveToggleButton: View {
    let event: Event
    @EnvironmentObject private var viewModel: EventViewModel
    @State private var isSaved = false
    
    var body: some View {
        Button(action: toggle) {
            Label(isSaved ? "Saved" : "Save", systemImage: isSaved ? "bookmark.fill" : "bookmark")
                .font(.subheadline)
                .foregroundColor(isSaved ? .white : AppTheme.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSaved ? AppTheme.primary : AppTheme.primary.opacity(0.12))
                .cornerRadius(16)
        }
        .buttonStyle(.plain)
        .onAppear { isSaved = viewModel.isEventSaved(event) }
        .accessibilityLabel(isSaved ? "Unsave event" : "Save event")
    }
    
    private func toggle() {
        withAnimation(.easeInOut) {
            viewModel.toggleSaveEvent(event)
            isSaved.toggle()
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        EventListView()
            .environmentObject(EventViewModel.preview)
    }
}

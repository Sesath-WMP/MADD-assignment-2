# LocalEventFinder (SwiftUI • iOS 17)

Minimal, ready-to-open SwiftUI app scaffold demonstrating MVVM, Core Data (NSPersistentContainer), MapKit clustering, search/filtering, and basic navigation.

- Platform: iPhone-only, iOS 17+
- Language: Swift 5
- Architecture: MVVM + Services + Persistence
- Persistence: Core Data (lightweight migration enabled)
- Maps: MKMapView via UIViewRepresentable for pin clustering
- UI: Dark Mode, Dynamic Type, VoiceOver labels, matchedGeometryEffect
- Tests: Unit (ViewModel + Core Data CRUD) and UI test skeleton

## Open & Run
1. Open `LocalEventFinder/LocalEventFinder.xcodeproj` in Xcode 15/16.
2. Select a Simulator (iPhone 15, iOS 17+).
3. Build & Run.

If signing errors appear (usually for device builds):
- Select the `LocalEventFinder` target → Signing & Capabilities → Team: your Apple ID team.
- Bundle ID default: `com.example.LocalEventFinder` (you may change).
- For Simulator, signing is typically not required.

## Manual steps / TODOs
- TODO: Replace placeholder posters/trailers with real assets.
- TODO: Update `Info.plist` location usage string if desired.
- TODO: Set a real Development Team for device deployment.
- TODO: Configure App Icons before distribution (not required for Simulator).

## Features in this scaffold
- Map with clustering and tap-to-detail navigation
- Event list with filters, search, pull-to-refresh (networking stub)
- Event details with Save/Unsave (Core Data), Share, and Open in Maps
- About/Settings sheet from home

## Data
- Bundled sample JSON at `LocalEventFinder/Resources/events.json` (6+ events across 3 categories).
- Placeholder image names in `Resources/Assets/` and in comments. Code falls back to system images if not present.

## Networking
- `NetworkClient` protocol and default `HTTPNetworkClient` (async/await)
- `EventService` fetches remote JSON (if provided) and falls back to bundled `events.json`

## CI (GitHub Actions)
This repo includes `.github/workflows/ios.yml` that:
- Uses macOS runner
- Selects Xcode 15.x
- Builds the app
- Runs unit tests
- Archives an IPA (unsigned)

You may need to adjust the `scheme` and path if you rename the project.

## Assignment Notes
- This scaffold implements the requested MVVM, Core Data, map clustering, search/filter, matchedGeometryEffect, accessibility, and tests.
- Minimal external dependencies (none). All Apple frameworks only.

## Run on a physical device
- Plug in your iPhone and trust the Mac.
- In Xcode, select your device.
- Set your Team under Signing, ensure Bundle ID is unique to your team.
- Build & run. Location permissions prompt will appear when centering on current location.

## Folder Structure
- Models
- ViewModels
- Views
- Services
- Persistence
- Resources
- Supporting (Info.plist)
- Tests (Unit, UI)

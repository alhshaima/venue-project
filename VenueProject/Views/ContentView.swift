//
//  ContentView.swift
//  VenueProject
//
//  Detroit Haus
//

import SwiftUI
import Combine
import MapKit

// The three tabs in the bottom bar
enum AppTab {
    case search
    case map
    case saved
}

// Remembers which venues are saved
class FavoritesStore: ObservableObject {

    // Every time the list changes, it is saved to the phone
    @Published var savedIds: [UUID] = [] {
        didSet {
            saveToPhone()
        }
    }

    // The name we save the list under
    private let key = "savedVenueIds"

    // Load the saved list when the app opens
    init() {
        loadFromPhone()
    }

    // Read the saved ids back from the phone
    private func loadFromPhone() {

        let texts = UserDefaults.standard.stringArray(forKey: key) ?? []

        var ids: [UUID] = []

        for text in texts {

            if let id = UUID(uuidString: text) {
                ids.append(id)
            }
        }

        savedIds = ids
    }

    // Write the ids to the phone as text
    private func saveToPhone() {

        var texts: [String] = []

        for id in savedIds {
            texts.append(id.uuidString)
        }

        UserDefaults.standard.set(texts, forKey: key)
    }

    // Is this venue saved?
    func isSaved(_ venue: Venue) -> Bool {
        return savedIds.contains(venue.id)
    }

    // Save it if it is not saved, remove it if it is
    func toggle(_ venue: Venue) {

        if let index = savedIds.firstIndex(of: venue.id) {
            savedIds.remove(at: index)
        } else {
            savedIds.append(venue.id)
        }
    }
}

// MARK: - Content View

struct ContentView: View {

    // Which tab is open right now
    @State private var selectedTab: AppTab = .search

    // One shared list of saved venues
    @StateObject private var favorites = FavoritesStore()

    // One shared set of filters (used by the list and the map)
    @StateObject private var filters = FilterStore()

    var body: some View {

        VStack(spacing: 0) {

            // Show the screen for the selected tab
            switch selectedTab {

            case .search:

                VenueView()

            case .map:

                VenueMapView()

            case .saved:

                FavoritesView()
            }

            BottomTabBar(selectedTab: $selectedTab)
        }
        .background(AppTheme.background)
        .foregroundStyle(AppTheme.primaryText)
        .preferredColorScheme(.light)
        .environmentObject(favorites)
        .environmentObject(filters)
    }
}

// MARK: - Map View

struct VenueMapView: View {

    // The shared list of saved venues
    @EnvironmentObject var favorites: FavoritesStore

    // The filters picked on the filter screen
    @EnvironmentObject var filters: FilterStore

    private let venues = VenueData.venues

    // Only the venues that pass the filters
    private var visibleVenues: [Venue] {

        var list: [Venue] = []

        for venue in venues {

            if filters.matches(venue) {
                list.append(venue)
            }
        }

        return list
    }

    // Where each venue is on the map
    @State private var coordinates: [UUID: CLLocationCoordinate2D] = [:]

    // The venue whose card is showing
    @State private var selectedVenue: Venue?

    // Which part of the map is showing (starts on Detroit)
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: 42.35,
                longitude: -83.07
            ),
            span: MKCoordinateSpan(
                latitudeDelta: 0.08,
                longitudeDelta: 0.08
            )
        )
    )

    // MARK: Main View

    var body: some View {

        NavigationStack {

            VStack(spacing: 0) {

                header

                ZStack(alignment: .bottom) {

                    map

                    // Shown when the filters remove every venue
                    if visibleVenues.isEmpty {

                        Text("No venues match your filters")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(AppTheme.espresso)
                            .padding(12)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: .infinity,
                                alignment: .top
                            )
                            .padding(.top, 20)
                    }

                    // Card for the tapped pin
                    if let venue = selectedVenue {

                        venueCard(venue: venue)
                            .overlay(alignment: .topLeading) {
                                closeButton
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 12)
                            .transition(
                                .move(edge: .bottom)
                                .combined(with: .opacity)
                            )
                    }
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .background(AppTheme.background)
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await loadCoordinates()
            }
            .onAppear {

                // The open card may belong to a venue that is now filtered out
                if let venue = selectedVenue {

                    if filters.matches(venue) == false {
                        selectedVenue = nil
                    }
                }

                showAllPins()
            }
        }
    }

    // MARK: Header

    private var header: some View {

        ZStack {

            // Centered screen title
            Text("Map")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(AppTheme.espresso)

            HStack {

                // Detroit Haus logo
                Image("detroit_haus_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .accessibilityHidden(true)

                Spacer()

                // Opens the filter screen
                NavigationLink {

                    FilterView(filters: filters)

                } label: {

                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 22))
                        .foregroundStyle(AppTheme.espresso)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 15)
    }

    // MARK: Map

    private var map: some View {

        Map(position: $position) {

            ForEach(visibleVenues) { venue in

                // Only show venues we found a location for
                if let coordinate = coordinates[venue.id] {

                    Annotation(
                        "",
                        coordinate: coordinate,
                        anchor: .center
                    ) {
                        pin(venue: venue)
                    }
                }
            }
        }
        .mapStyle(
            .standard(
                elevation: .flat,
                pointsOfInterest: .excludingAll
            )
        )
    }

    // MARK: Pin

    private func pin(venue: Venue) -> some View {

        let isSelected = selectedVenue?.id == venue.id

        return Button {

            withAnimation {

                // Tapping the same pin again closes the card
                if isSelected {
                    selectedVenue = nil
                } else {
                    selectedVenue = venue
                }
            }

        } label: {

            ZStack {

                Circle()
                    .fill(
                        isSelected
                        ? AppTheme.terracotta
                        : AppTheme.espresso
                    )
                    .frame(width: 38, height: 38)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .shadow(
                        color: AppTheme.shadow,
                        radius: 3,
                        x: 0,
                        y: 2
                    )

                Image(systemName: "building.2.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.white)
            }
            .scaleEffect(isSelected ? 1.2 : 1.0)
            .overlay(alignment: .top) {

                // Venue name under the pin
                Text(venue.name)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppTheme.espresso)
                    .fixedSize()
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.85))
                    .clipShape(Capsule())
                    .offset(y: 32)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Close Button

    // Hides the card so you can see more of the map
    private var closeButton: some View {

        Button {

            withAnimation {
                selectedVenue = nil
            }

        } label: {

            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(AppTheme.espresso)
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(Color.white)
                )
                .overlay(
                    Circle()
                        .stroke(AppTheme.border, lineWidth: 0.8)
                )
                .shadow(
                    color: AppTheme.shadow,
                    radius: 3,
                    x: 0,
                    y: 1
                )
        }
        .buttonStyle(.plain)
        .offset(x: -8, y: -8)
    }

    // MARK: Venue Card

    private func venueCard(venue: Venue) -> some View {

        // Tapping the card opens the detail screen
        NavigationLink {

            VenueDetailView(venue: venue)

        } label: {

            HStack(alignment: .top, spacing: 12) {

                venueImage(venue: venue)

                VStack(alignment: .leading, spacing: 6) {

                    Text(venue.name)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.espresso)

                    Text(venue.location)
                        .font(.system(size: 13))
                        .foregroundStyle(AppTheme.secondaryText)

                    HStack(spacing: 5) {

                        Image(systemName: "person.3")
                            .font(.system(size: 12))

                        Text("Up to \(venue.capacity) guests")
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(AppTheme.espresso)

                    Text(venue.priceTier.displayName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(AppTheme.espresso)
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

                // Save or remove the venue from Favorites
                Button {

                    favorites.toggle(venue)

                } label: {

                    Image(
                        systemName: favorites.isSaved(venue)
                            ? "heart.fill"
                            : "heart"
                    )
                    .font(.system(size: 21))
                    .foregroundStyle(AppTheme.terracotta)
                }
                .buttonStyle(.plain)
            }
            .padding(10)
            .background(
                RoundedRectangle(
                    cornerRadius: AppTheme.cardRadius
                )
                .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(
                    cornerRadius: AppTheme.cardRadius
                )
                .stroke(
                    AppTheme.border,
                    lineWidth: 0.8
                )
            )
            .shadow(
                color: AppTheme.shadow,
                radius: 6,
                x: 0,
                y: 3
            )
        }
        .buttonStyle(.plain)
    }

    // The venue photo, or a placeholder if it has none
    private func venueImage(venue: Venue) -> some View {

        Group {

            if let imageName = venue.mainImageName {

                Image(imageName)
                    .resizable()
                    .scaledToFill()

            } else {

                ZStack {

                    AppTheme.placeholderBackground

                    Image(systemName: "building.2")
                        .font(.system(size: 28))
                        .foregroundStyle(AppTheme.espresso)
                }
            }
        }
        .frame(width: 94, height: 94)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.imageRadius
            )
        )
    }

    // MARK: Find Venue Locations

    // Turn each venue address into a map location
    private func loadCoordinates() async {

        // Already loaded, nothing to do
        if coordinates.isEmpty == false {
            return
        }

        for venue in venues {

            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = venue.address

            // Search near Detroit
            request.region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(
                    latitude: 42.35,
                    longitude: -83.07
                ),
                span: MKCoordinateSpan(
                    latitudeDelta: 0.3,
                    longitudeDelta: 0.3
                )
            )

            let search = MKLocalSearch(request: request)

            do {

                let response = try await search.start()

                if let item = response.mapItems.first {
                    coordinates[venue.id] = item.location.coordinate
                }

            } catch {
                // Address not found, skip this venue
            }
        }

        showAllPins()
    }

    // Zoom the map so every pin fits on screen
    private func showAllPins() {

        // The locations of the venues that are showing
        var shown: [CLLocationCoordinate2D] = []

        for venue in visibleVenues {

            if let coordinate = coordinates[venue.id] {
                shown.append(coordinate)
            }
        }

        if shown.isEmpty {
            return
        }

        var minLat = 90.0
        var maxLat = -90.0
        var minLon = 180.0
        var maxLon = -180.0

        for coordinate in shown {

            if coordinate.latitude < minLat {
                minLat = coordinate.latitude
            }

            if coordinate.latitude > maxLat {
                maxLat = coordinate.latitude
            }

            if coordinate.longitude < minLon {
                minLon = coordinate.longitude
            }

            if coordinate.longitude > maxLon {
                maxLon = coordinate.longitude
            }
        }

        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )

        // A little extra room around the pins
        let span = MKCoordinateSpan(
            latitudeDelta: (maxLat - minLat) * 1.6 + 0.01,
            longitudeDelta: (maxLon - minLon) * 1.6 + 0.01
        )

        position = .region(
            MKCoordinateRegion(center: center, span: span)
        )
    }
}

// MARK: - Shared Bottom Navigation Bar

struct BottomTabBar: View {

    @Binding var selectedTab: AppTab

    var body: some View {

        HStack(spacing: 0) {

            tabItem(
                title: "Search",
                icon: "magnifyingglass",
                tab: .search
            )

            tabItem(
                title: "Map",
                icon: "map",
                tab: .map
            )

            tabItem(
                title: "Saved",
                icon: "heart",
                tab: .saved
            )
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(
            Capsule()
                .fill(AppTheme.cardBackground)
                .shadow(
                    color: AppTheme.shadow,
                    radius: 6,
                    x: 0,
                    y: 3
                )
        )
        .overlay(
            Capsule()
                .stroke(
                    AppTheme.border,
                    lineWidth: 0.5
                )
        )
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    // MARK: - Tab Selection Color

    private func tabColor(for tab: AppTab) -> Color {

        switch tab {

        case .search:
            return AppTheme.terracotta

        case .map:
            return AppTheme.amber

        case .saved:
            return AppTheme.sage
        }
    }

    // One button in the bar
    private func tabItem(
        title: String,
        icon: String,
        tab: AppTab
    ) -> some View {

        Button {

            selectedTab = tab

        } label: {

            VStack(spacing: 4) {

                Image(systemName: icon)
                    .font(.system(size: 23))

                Text(title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(
                selectedTab == tab
                ? Color.white
                : AppTheme.espresso
            )
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(
                Capsule()
                    .fill(
                        selectedTab == tab
                        ? tabColor(for: tab)
                        : Color.clear
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Favorites View

struct FavoritesView: View {

    // The shared list of saved venues
    @EnvironmentObject var favorites: FavoritesStore

    private let allVenues = VenueData.venues

    // Only the venues that are saved
    private var savedVenues: [Venue] {

        var list: [Venue] = []

        for venue in allVenues {

            if favorites.isSaved(venue) {
                list.append(venue)
            }
        }

        return list
    }

    // MARK: - Main View

    var body: some View {

        NavigationStack {

            VStack(spacing: 0) {

                header

                if savedVenues.isEmpty {

                    emptyMessage

                } else {

                    venueList
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .background(AppTheme.background)
            .foregroundStyle(AppTheme.primaryText)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Header

    private var header: some View {

        ZStack {

            // Centered screen title
            Text("Favorites")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)

            HStack {

                // Detroit Haus logo
                Image("detroit_haus_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .accessibilityHidden(true)

                Spacer()

                Image(systemName: "heart.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(AppTheme.favoriteColor)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 15)
    }

    // MARK: - Empty Favorites Message

    private var emptyMessage: some View {

        VStack(spacing: 10) {

            Image(systemName: "heart")
                .font(.system(size: 40))
                .foregroundStyle(AppTheme.favoriteColor)

            Text("No saved venues yet")
                .font(.system(size: 16))
                .foregroundStyle(AppTheme.secondaryText)
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // MARK: - Saved Venue List

    private var venueList: some View {

        ScrollView {

            LazyVStack(spacing: 14) {

                ForEach(savedVenues) { venue in

                    NavigationLink {

                        VenueDetailView(venue: venue)

                    } label: {

                        venueCard(venue: venue)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 15)
        }
    }

    // MARK: - Saved Venue Card

    private func venueCard(venue: Venue) -> some View {

        HStack(alignment: .top, spacing: 12) {

            // Venue photograph
            Group {

                if let imageName = venue.mainImageName {

                    Image(imageName)
                        .resizable()
                        .scaledToFill()

                } else {

                    // Placeholder if no photograph is available
                    ZStack {

                        AppTheme.placeholderBackground

                        Image(systemName: "building.2")
                            .font(.system(size: 28))
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
            }
            .frame(width: 94, height: 94)
            .clipShape(
                RoundedRectangle(cornerRadius: 10)
            )

            VStack(alignment: .leading, spacing: 6) {

                Text(venue.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppTheme.primaryText)

                Text(venue.location)
                    .font(.system(size: 13))
                    .foregroundStyle(AppTheme.secondaryText)

                HStack(spacing: 5) {

                    Image(systemName: "person.3")
                        .font(.system(size: 12))

                    Text("Up to \(venue.capacity) guests")
                        .font(.system(size: 12))
                }
                .foregroundStyle(AppTheme.primaryText)

                Text(venue.priceTier.displayName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(AppTheme.primaryText)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )

            // Tapping the heart removes it from Favorites
            Button {

                favorites.toggle(venue)

            } label: {

                Image(systemName: "heart.fill")
                    .font(.system(size: 21))
                    .foregroundStyle(AppTheme.favoriteColor)
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .shadow(
            color: AppTheme.shadow,
            radius: 4,
            x: 0,
            y: 2
        )
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}

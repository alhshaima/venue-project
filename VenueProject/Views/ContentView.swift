import SwiftUI
import Combine

// The three tabs in the bottom bar
enum AppTab {
    case search
    case map
    case saved
}

// Remembers which venues are saved
class FavoritesStore: ObservableObject {

    @Published var savedIds: [UUID] = []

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

struct ContentView: View {

    // Which tab is open right now
    @State private var selectedTab: AppTab = .search

    // One shared list of saved venues
    @StateObject private var favorites = FavoritesStore()

    var body: some View {

        VStack(spacing: 0) {

            // Show the screen for the selected tab
            switch selectedTab {

            case .search:
                VenueView()

            case .map:
                Text("Map coming soon")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            case .saved:
                FavoritesView()
            }

            BottomTabBar(selectedTab: $selectedTab)
        }
        .background(Color.white)
        .foregroundStyle(Color.black)
        .preferredColorScheme(.light)
        .environmentObject(favorites)
    }
}

// The bottom bar shared by every screen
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
                .fill(Color.gray.opacity(0.07))
                .shadow(
                    color: Color.black.opacity(0.06),
                    radius: 6,
                    x: 0,
                    y: 3
                )
        )
        .overlay(
            Capsule()
                .stroke(
                    Color.gray.opacity(0.15),
                    lineWidth: 0.5
                )
        )
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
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
            .foregroundStyle(.black)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(
                Capsule()
                    .fill(
                        selectedTab == tab
                        ? Color.gray.opacity(0.35)
                        : Color.clear
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// The Saved tab screen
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
            .background(Color.white)
            .foregroundStyle(Color.black)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // Title and heart at the top
    private var header: some View {

        HStack {

            Text("Favorites")
                .font(.system(size: 30, weight: .bold))

            Spacer()

            Image(systemName: "heart.fill")
                .font(.system(size: 26))
        }
        .padding(.horizontal, 20)
        .padding(.top, 15)
        .padding(.bottom, 15)
    }

    // Shown when nothing is saved yet
    private var emptyMessage: some View {

        VStack(spacing: 10) {

            Image(systemName: "heart")
                .font(.system(size: 40))
                .foregroundStyle(.gray)

            Text("No saved venues yet")
                .font(.system(size: 16))
                .foregroundStyle(.gray)
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // The list of saved venue cards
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

    // One saved venue card
    private func venueCard(venue: Venue) -> some View {

        HStack(alignment: .top, spacing: 12) {

            // Photo placeholder
            ZStack {

                Color.gray.opacity(0.15)

                Image(systemName: "building.2")
                    .font(.system(size: 28))
                    .foregroundStyle(.gray)
            }
            .frame(width: 94, height: 94)
            .clipShape(
                RoundedRectangle(cornerRadius: 10)
            )

            VStack(alignment: .leading, spacing: 6) {

                Text(venue.name)
                    .font(.system(size: 18, weight: .semibold))

                Text(venue.location)
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)

                HStack(spacing: 5) {

                    Image(systemName: "person.3")
                        .font(.system(size: 12))

                    Text("Up to \(venue.capacity) guests")
                        .font(.system(size: 12))
                }

                Text(venue.priceTier.displayName)
                    .font(.system(size: 14, weight: .medium))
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
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.black, lineWidth: 1)
        )
    }
}

#Preview {
    ContentView()
}

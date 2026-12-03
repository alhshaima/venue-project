//
//  ContentView.swift
//  VenueProject
//
//  Detroit Haus
//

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

// MARK: - Content View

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

                MapPlaceholderView()

            case .saved:

                FavoritesView()
            }

            BottomTabBar(selectedTab: $selectedTab)
        }
        .background(AppTheme.background)
        .foregroundStyle(AppTheme.primaryText)
        .preferredColorScheme(.light)
        .environmentObject(favorites)
    }
}

// MARK: - Map Placeholder View

struct MapPlaceholderView: View {

    var body: some View {

        VStack(spacing: 0) {

            // Map header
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
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 15)

            // Temporary map placeholder
            Text("Map coming soon")
                .foregroundStyle(AppTheme.secondaryText)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(AppTheme.background)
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

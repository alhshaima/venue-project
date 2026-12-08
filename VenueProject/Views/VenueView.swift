//
//  VenueView.swift
//  VenueProject
//
//  Detroit Haus
//

import SwiftUI

struct VenueView: View {

    // MARK: - Properties

    @State private var searchText = ""

    // The filters picked on the filter screen
    @EnvironmentObject var filters: FilterStore

    // Is the filter screen open?
    @State private var showFilters = false

    private let venues = VenueData.venues

    // The shared list of saved venues
    @EnvironmentObject var favorites: FavoritesStore

    // Venues that match the search text and the filters
    private var filteredVenues: [Venue] {

        let text = searchText.lowercased()

        var list: [Venue] = []

        for venue in venues {

            let name = venue.name.lowercased()
            let city = venue.location.lowercased()

            var textMatches = true

            if !text.isEmpty {

                textMatches = name.contains(text)
                    || city.contains(text)
            }

            if textMatches && filters.matches(venue) {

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

                searchBar

                venueList
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .background(
                AppTheme.background
                    .ignoresSafeArea()
            )
            .foregroundStyle(AppTheme.primaryText)
            .preferredColorScheme(.light)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showFilters) {

                FilterView(filters: filters)
            }
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 14) {

            // Detroit Haus branding
            HStack(spacing: 8) {

                Image("detroit_haus_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 0) {

                    Text("Detroit")
                        .font(.system(size: 17, weight: .bold))

                    Text("Haus")
                        .font(.system(size: 17, weight: .bold))
                }
                .foregroundStyle(AppTheme.espresso)

                Spacer()
            }

            // Screen title
            Text("Venues")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(AppTheme.espresso)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }

    // MARK: - Search Bar

    private var searchBar: some View {

        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .font(.system(size: 18))
                .foregroundStyle(AppTheme.espresso)

            TextField(
                "Search venues",
                text: $searchText,
                prompt: Text("Search venues")
                    .foregroundStyle(AppTheme.secondaryText)
            )
            .textFieldStyle(.plain)
            .font(.system(size: 16))
            .foregroundStyle(AppTheme.espresso)
            .tint(AppTheme.terracotta)

            Button {

                showFilters = true

            } label: {

                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 20))
                    .foregroundStyle(AppTheme.espresso)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(
            Capsule()
                .fill(AppTheme.inputBackground)
        )
        .overlay(
            Capsule()
                .stroke(
                    AppTheme.border,
                    lineWidth: 0.8
                )
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 15)
    }

    // MARK: - Venue List

    private var venueList: some View {

        ScrollView(.vertical, showsIndicators: true) {

            LazyVStack(spacing: 14) {

                // Shown when search and filters match nothing
                if filteredVenues.isEmpty {

                    Text("No venues found")
                        .font(.system(size: 16))
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(.top, 60)
                }

                ForEach(filteredVenues) { venue in

                    // Tapping a card opens the detail screen
                    NavigationLink {

                        VenueDetailView(venue: venue)

                    } label: {

                        venueCard(venue: venue)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 15)
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .layoutPriority(1)
    }

    // MARK: - Venue Card

    private func venueCard(venue: Venue) -> some View {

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
            .fill(AppTheme.cardBackground)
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
            radius: 4,
            x: 0,
            y: 2
        )
    }

    // MARK: - Venue Image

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
}

// MARK: - Preview

#Preview {

    VenueView()
        .environmentObject(FavoritesStore())
        .environmentObject(FilterStore())
}

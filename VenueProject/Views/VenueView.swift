//
//  VenueView.swift
//  VenueProject


//
//  VenueView.swift
//  VenueFinder
//

import SwiftUI

struct VenueView: View {

    //Properties

    @State private var searchText = ""

    // The filters picked on the filter screen
    @StateObject private var filters = FilterStore()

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

            // Empty search text matches every venue
            var textMatches = true

            if !text.isEmpty {
                textMatches = name.contains(text) || city.contains(text)
            }

            if textMatches && filters.matches(venue) {
                list.append(venue)
            }
        }

        return list
    }

    //Main View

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
            .background(Color.white)
            .foregroundStyle(Color.black)
            .preferredColorScheme(.light)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showFilters) {
                FilterView(filters: filters)
            }
        }
    }

    //Header

    private var header: some View {
        HStack {
            Text("Venues")
                .font(.system(size: 30, weight: .bold))

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 15)
        .padding(.bottom, 15)
    }

    //Search Bar

    private var searchBar: some View {
        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .font(.system(size: 18))
                .foregroundStyle(.gray)

            TextField("Search venues", text: $searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 16))

            Button {
                showFilters = true
            } label: {
                Image(systemName: "line.3.horizontal.decrease")
                    .font(.system(size: 20))
                    .foregroundStyle(.black)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(
            Capsule()
                .fill(Color.gray.opacity(0.08))
        )
        .overlay(
            Capsule()
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 15)
    }

    //Venue List

    private var venueList: some View {
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 14) {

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
                .padding(.bottom, 15)
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .layoutPriority(1)
        }

    //Venue Card

    private func venueCard(venue: Venue) -> some View {
        HStack(alignment: .top, spacing: 12) {

            venueImage(venue: venue)

            VStack(alignment: .leading, spacing: 6) {

                Text(venue.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.black)

                Text(venue.location)
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)

                HStack(spacing: 5) {
                    Image(systemName: "person.3")
                        .font(.system(size: 12))

                    Text("Up to \(venue.capacity) guests")
                        .font(.system(size: 12))
                }
                .foregroundStyle(.black)

                Text(venue.priceTier.displayName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.black)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )

            Button {
                favorites.toggle(venue)
            } label: {
                Image(systemName: favorites.isSaved(venue) ? "heart.fill" : "heart")
                    .font(.system(size: 21))
                    .foregroundStyle(.black)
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

    //Venue Image

    private func venueImage(venue: Venue) -> some View {
        Group {

            if let imageName = venue.mainImageName {

                Image(imageName)
                    .resizable()
                    .scaledToFill()

            } else {

                ZStack {

                    Color.gray.opacity(0.15)

                    Image(systemName: "building.2")
                        .font(.system(size: 28))
                        .foregroundStyle(.gray)
                }
            }
        }
        .frame(width: 94, height: 94)
        .clipShape(
            RoundedRectangle(cornerRadius: 10)
        )
    }
}

//Preview

#Preview {
    VenueView()
        .environmentObject(FavoritesStore())
}

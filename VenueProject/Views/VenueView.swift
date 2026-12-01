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

    private let venues = VenueData.venues

    //Main View

    var body: some View {
        VStack(spacing: 0) {

            header

            searchBar

            venueList

            bottomTabBar
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(Color.white)
        .foregroundStyle(Color.black)
        .preferredColorScheme(.light)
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
                // Filter navigation will be implemented later.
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

                    ForEach(venues) { venue in
                        venueCard(venue: venue)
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
                // Favorites functionality will be implemented later.
            } label: {
                Image(systemName: "heart")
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
        .contentShape(Rectangle())
        .onTapGesture {
            // Venue detail navigation will be implemented later.
        }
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

    //Bottom Navigation

    private var bottomTabBar: some View {
        HStack(spacing: 0) {

            tabItem(
                title: "Home",
                icon: "house.fill"
            )

            tabItem(
                title: "Search",
                icon: "magnifyingglass"
            )

            tabItem(
                title: "Map",
                icon: "map"
            )

            tabItem(
                title: "Saved",
                icon: "heart"
            )
        }
        .padding(.vertical, 10)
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

    //Tab Item

    private func tabItem(
        title: String,
        icon: String
    ) -> some View {

        Button {
            // Tab navigation will be implemented later.
        } label: {
            VStack(spacing: 4) {

                Image(systemName: icon)
                    .font(.system(size: 23))

                Text(title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

//Preview

#Preview {
    VenueView()
}

//
//  VenueDetailView.swift
//  VenueProject

import SwiftUI

struct VenueDetailView: View {

    //Properties

    let venue: Venue

    @State private var currentImageIndex = 0

    //Main View

    var body: some View {
        VStack(spacing: 0) {

            header

            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 20) {

                    imageGallery

                    venueInformation

                    Divider()

                    venueHighlights

                    Divider()

                    aboutSection

                    Divider()

                    amenitiesSection

                    contactButton
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .layoutPriority(1)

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

            Button {
                // Back navigation will be implemented later.
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 23))
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                // Favorites functionality will be implemented later.
            } label: {
                Image(systemName: "heart")
                    .font(.system(size: 24))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
    }

    //Image Gallery

    private var imageGallery: some View {
        VStack(spacing: 10) {

            ZStack {

                GeometryReader { geometry in

                    if venue.imageNames.indices.contains(currentImageIndex) {

                        Image(venue.imageNames[currentImageIndex])
                            .resizable()
                            .scaledToFill()
                            .frame(
                                width: geometry.size.width,
                                height: geometry.size.height
                            )
                            .clipped()

                    } else {

                        ZStack {

                            Color.gray.opacity(0.15)

                            VStack(spacing: 10) {

                                Image(systemName: "building.2")
                                    .font(.system(size: 55))

                                Text("Venue photos coming soon")
                                    .font(.system(size: 13))
                            }
                            .foregroundStyle(.gray)
                        }
                    }
                }

                if venue.imageNames.count > 1 {

                    HStack {

                        Button {
                            // Previous image action.
                        } label: {
                            Image(systemName: "chevron.left.circle.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button {
                            // Next image action.
                        } label: {
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                }
            }
            .frame(height: 280)
            .clipShape(
                RoundedRectangle(cornerRadius: 14)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.black, lineWidth: 1.5)
            )

            if venue.imageNames.count > 1 {

                HStack(spacing: 7) {

                    ForEach(venue.imageNames.indices, id: \.self) { index in

                        Circle()
                            .fill(
                                index == currentImageIndex
                                ? Color.black
                                : Color.gray.opacity(0.3)
                            )
                            .frame(width: 7, height: 7)
                    }
                }
            }
        }
    }

    //Venue Information

    private var venueInformation: some View {
        VStack(alignment: .leading, spacing: 8) {

            HStack(alignment: .top) {

                Text(venue.name)
                    .font(.system(size: 28, weight: .bold))

                Spacer()

                Text(venue.priceTier.displayName)
                    .font(.system(size: 20, weight: .medium))
            }

            HStack(spacing: 5) {

                Image(systemName: "mappin.and.ellipse")

                Text(venue.location)
            }
            .font(.system(size: 15))
            .foregroundStyle(.gray)

            Text(venue.address)
                .font(.system(size: 13))
                .foregroundStyle(.gray)
        }
    }

    //Venue Highlights

    private var venueHighlights: some View {
        HStack(spacing: 0) {

            highlightItem(
                icon: "person.3.fill",
                title: "Up to\n\(venue.capacity)"
            )

            highlightDivider

            highlightItem(
                icon: "square.3.layers.3d",
                title: venue.squareFootage.map {
                    "\($0.formatted())\nsq ft"
                } ?? "Size\nNot listed"
            )

            highlightDivider

            highlightItem(
                icon: "car.fill",
                title: venue.hasParking
                    ? "Parking"
                    : "Parking\nNot listed"
            )

            highlightDivider

            highlightItem(
                icon: "wifi",
                title: venue.hasWiFi
                    ? "Wi-Fi"
                    : "Wi-Fi\nNot listed"
            )
        }
        .padding(.vertical, 5)
    }

    private func highlightItem(
        icon: String,
        title: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icon)
                .font(.system(size: 23))

            Text(title)
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var highlightDivider: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: 1, height: 45)
    }

    //About Section

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("About")
                .font(.system(size: 21, weight: .semibold))

            Text(venue.description)
                .font(.system(size: 15))
                .lineSpacing(5)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    //Amenities Section

    private var amenitiesSection: some View {
        VStack(alignment: .leading, spacing: 15) {

            Text("Amenities")
                .font(.system(size: 21, weight: .semibold))

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), alignment: .leading),
                    GridItem(.flexible(), alignment: .leading)
                ],
                alignment: .leading,
                spacing: 18
            ) {

                ForEach(venue.amenities, id: \.self) { amenity in

                    HStack(spacing: 10) {

                        Image(systemName: amenity.iconName)
                            .font(.system(size: 19))
                            .frame(width: 25)

                        Text(amenity.displayName)
                            .font(.system(size: 14))
                    }
                }
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    //Contact Button

    private var contactButton: some View {

        Button {
            // ContactView navigation will be implemented later.
        } label: {

            Text("Contact Venue")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color.black)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
        }
        .buttonStyle(.plain)
        .padding(.top, 5)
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
    VenueDetailView(venue: VenueData.sampleVenue)
}

//
//  VenueDetailView.swift
//  VenueProject
//

import SwiftUI

struct VenueDetailView: View {

    // MARK: - Properties

    let venue: Venue

    @State private var currentImageIndex = 0

    // Used to go back to the previous screen
    @Environment(\.dismiss) private var dismiss

    // The shared list of saved venues
    @EnvironmentObject var favorites: FavoritesStore

    // Used to open the Maps app
    @Environment(\.openURL) private var openURL

    // MARK: - Main View

    var body: some View {

        VStack(spacing: 0) {

            header

            ScrollView(.vertical, showsIndicators: true) {

                VStack(alignment: .leading, spacing: 20) {

                    imageGallery

                    venueInformation

                    Divider()
                        .overlay(AppTheme.border)

                    venueHighlights

                    Divider()
                        .overlay(AppTheme.border)

                    aboutSection

                    Divider()
                        .overlay(AppTheme.border)

                    amenitiesSection

                    directionsButton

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
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Header

    private var header: some View {

        HStack {

            Button {

                dismiss()

            } label: {

                Image(systemName: "chevron.left")
                    .font(.system(size: 23))
                    .foregroundStyle(AppTheme.espresso)
            }
            .buttonStyle(.plain)

            Spacer()

            Button {

                favorites.toggle(venue)

            } label: {

                Image(
                    systemName: favorites.isSaved(venue)
                        ? "heart.fill"
                        : "heart"
                )
                .font(.system(size: 24))
                .foregroundStyle(AppTheme.terracotta)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
    }

    // MARK: - Image Gallery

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

                            AppTheme.placeholderBackground

                            VStack(spacing: 10) {

                                Image(systemName: "building.2")
                                    .font(.system(size: 55))

                                Text("Venue photos coming soon")
                                    .font(.system(size: 13))
                            }
                            .foregroundStyle(AppTheme.espresso)
                        }
                    }
                }

                // Only show arrows when there are multiple photos

                if venue.imageNames.count > 1 {

                    HStack {

                        // Previous image

                        Button {

                            withAnimation(.easeInOut(duration: 0.25)) {

                                if currentImageIndex > 0 {

                                    currentImageIndex -= 1

                                } else {

                                    currentImageIndex = venue.imageNames.count - 1
                                }
                            }

                        } label: {

                            Image(systemName: "chevron.left.circle.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(AppTheme.ivory)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Previous photo")

                        Spacer()

                        // Next image

                        Button {

                            withAnimation(.easeInOut(duration: 0.25)) {

                                if currentImageIndex < venue.imageNames.count - 1 {

                                    currentImageIndex += 1

                                } else {

                                    currentImageIndex = 0
                                }
                            }

                        } label: {

                            Image(systemName: "chevron.right.circle.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(AppTheme.ivory)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Next photo")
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
                    .stroke(
                        AppTheme.border,
                        lineWidth: 0.8
                    )
            )

            // Image gallery indicators

            if venue.imageNames.count > 1 {

                HStack(spacing: 7) {

                    ForEach(venue.imageNames.indices, id: \.self) { index in

                        Circle()
                            .fill(
                                index == currentImageIndex
                                ? AppTheme.terracotta
                                : AppTheme.sand
                            )
                            .frame(width: 7, height: 7)
                    }
                }
            }
        }
    }

    // MARK: - Venue Information

    private var venueInformation: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack(alignment: .top) {

                Text(venue.name)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppTheme.espresso)

                Spacer()

                Text(venue.priceTier.displayName)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppTheme.espresso)
            }

            HStack(spacing: 5) {

                Image(systemName: "mappin.and.ellipse")

                Text(venue.location)
            }
            .font(.system(size: 15))
            .foregroundStyle(AppTheme.secondaryText)

            Text(venue.address)
                .font(.system(size: 13))
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    // MARK: - Venue Highlights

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

    // MARK: - Highlight Item

    private func highlightItem(
        icon: String,
        title: String
    ) -> some View {

        VStack(spacing: 8) {

            Image(systemName: icon)
                .font(.system(size: 23))
                .foregroundStyle(AppTheme.espresso)

            Text(title)
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
                .foregroundStyle(AppTheme.espresso)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Highlight Divider

    private var highlightDivider: some View {

        Rectangle()
            .fill(AppTheme.border)
            .frame(width: 1, height: 45)
    }

    // MARK: - About Section

    private var aboutSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("About")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(AppTheme.espresso)

            Text(venue.description)
                .font(.system(size: 15))
                .foregroundStyle(AppTheme.primaryText)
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

    // MARK: - Amenities Section

    private var amenitiesSection: some View {

        VStack(alignment: .leading, spacing: 15) {

            Text("Amenities")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(AppTheme.espresso)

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
                            .foregroundStyle(AppTheme.espresso)

                        Text(amenity.displayName)
                            .font(.system(size: 14))
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    // MARK: - Directions Button

    private var directionsButton: some View {

        Button {
            openDirections()
        } label: {

            HStack(spacing: 8) {

                Image(systemName: "arrow.triangle.turn.up.right.diamond")

                Text("Get Directions")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(AppTheme.espresso)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Color.white)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .padding(.top, 5)
    }

    // Open Apple Maps with directions to this venue
    private func openDirections() {

        let encoded = venue.address.addingPercentEncoding(
            withAllowedCharacters: .urlQueryAllowed
        ) ?? ""

        if let url = URL(string: "https://maps.apple.com/?daddr=\(encoded)") {
            openURL(url)
        }
    }

    // MARK: - Contact Button

    private var contactButton: some View {

        NavigationLink {

            ContactView(venue: venue)

        } label: {

            Text("Contact Venue")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppTheme.espresso)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(AppTheme.terracotta)
                .clipShape(

                    RoundedRectangle(cornerRadius: 12)
                )
                .shadow(
                    color: AppTheme.shadow,
                    radius: 4,
                    x: 0,
                    y: 2
                )
        }
        .buttonStyle(.plain)
        .padding(.top, 5)
    }
}

// MARK: - Preview

#Preview {

    VenueDetailView(venue: VenueData.sampleVenue)
        .environmentObject(FavoritesStore())
}

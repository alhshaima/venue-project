//
//  ContactView.swift
//  VenueProject
//

import SwiftUI
import MapKit
import UIKit

struct ContactView: View {

    // The venue we are contacting
    let venue: Venue

    // Used to close this screen
    @Environment(\.dismiss) private var dismiss

    // Used to open the phone, mail and web apps
    @Environment(\.openURL) private var openURL

    // Where the venue is on the map
    @State private var venueLocation: CLLocationCoordinate2D?

    // Which part of the map is showing
    @State private var position: MapCameraPosition = .automatic

    // Shows the "Copied" message
    @State private var showCopied = false

    // MARK: - Main View

    var body: some View {

        VStack(spacing: 0) {

            header

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 16) {

                    contactTitle

                    contactInformation

                    availabilityButton

                    venueMap
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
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
        .overlay(alignment: .bottom) {

            if showCopied {

                Text("Copied")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(AppTheme.espresso)
                    .clipShape(Capsule())
                    .padding(.bottom, 30)
                    .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Header

    private var header: some View {

        HStack {

            Button {

                dismiss()

            } label: {

                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(AppTheme.espresso)
                    .frame(width: 32, height: 32)
                    .background(AppTheme.sand.opacity(0.35))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close contact view")

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    // MARK: - Contact Title

    private var contactTitle: some View {

        Text("Contact \(venue.name)")
            .font(.system(size: 23, weight: .bold))
            .foregroundStyle(AppTheme.espresso)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Contact Information

    private var contactInformation: some View {

        VStack(spacing: 12) {

            // Phone (only if the venue has one)

            if let phone = venue.phoneNumber {

                contactRow(
                    icon: "phone",
                    title: "Call",
                    subtitle: phone
                ) {

                    callVenue(phone: phone)
                }
            }

            // Email (only if the venue has one)

            if let email = venue.email {

                contactRow(
                    icon: "envelope",
                    title: "Email",
                    subtitle: email
                ) {

                    openLink("mailto:\(email)")
                }
            }

            // Website (only if the venue has one)

            if let website = venue.website {

                contactRow(
                    icon: "globe",
                    title: "Website",
                    subtitle: website
                ) {

                    openLink(website)
                }
            }

            // Address (every venue has one)

            contactRow(
                icon: "mappin.and.ellipse",
                title: "Address",
                subtitle: venue.address
            ) {

                openAddress()
            }
        }
    }

    // MARK: - Open Links

    // Keep only the numbers, then start a call

    private func callVenue(phone: String) {

        var numbers = ""

        for character in phone {

            if character.isNumber {

                numbers.append(character)
            }
        }

        openLink("tel:\(numbers)")
    }

    // Show the address in the Maps app

    private func openAddress() {

        let encoded = venue.address.addingPercentEncoding(
            withAllowedCharacters: .urlQueryAllowed
        ) ?? ""

        openLink("https://maps.apple.com/?q=\(encoded)")
    }

    // Turn text into a link and open it

    private func openLink(_ text: String) {

        if let url = URL(string: text) {

            openURL(url)
        }
    }

    // MARK: - Reusable Contact Row

    private func contactRow(
        icon: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .font(.system(size: 26))
                    .foregroundStyle(AppTheme.espresso)
                    .frame(width: 34)

                VStack(alignment: .leading, spacing: 3) {

                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.espresso)

                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundStyle(AppTheme.secondaryText)
                        .lineLimit(2)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.espresso)
            }
            .foregroundStyle(AppTheme.primaryText)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(minHeight: 60)
            .frame(maxWidth: .infinity)
            .background(AppTheme.ivory)
            .clipShape(
                RoundedRectangle(cornerRadius: 10)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        AppTheme.border,
                        lineWidth: 0.8
                    )
            }
            .shadow(
                color: AppTheme.shadow,
                radius: 4,
                x: 0,
                y: 2
            )
        }
        .buttonStyle(.plain)
        .contextMenu {

            // Hold down on a row to see this
            Button {

                copyText(subtitle)

            } label: {

                Label("Copy", systemImage: "doc.on.doc")
            }
        }
    }

    // Put the text on the clipboard and show "Copied" for a moment
    private func copyText(_ text: String) {

        UIPasteboard.general.string = text

        withAnimation {
            showCopied = true
        }

        Task {

            try? await Task.sleep(nanoseconds: 1_500_000_000)

            withAnimation {
                showCopied = false
            }
        }
    }

    // Start an email to the venue asking about availability
    private func requestAvailability() {

        if let email = venue.email {

            let subject = "Availability request for \(venue.name)"

            let body = "Hi, I would like to check if \(venue.name) is available for my event.\n\nEvent type:\nDate:\nNumber of guests:\n\nThank you!"

            let subjectText = subject.addingPercentEncoding(
                withAllowedCharacters: .urlQueryAllowed
            ) ?? ""

            let bodyText = body.addingPercentEncoding(
                withAllowedCharacters: .urlQueryAllowed
            ) ?? ""

            openLink("mailto:\(email)?subject=\(subjectText)&body=\(bodyText)")

        } else if let phone = venue.phoneNumber {

            // No email, so call instead
            callVenue(phone: phone)

        } else if let website = venue.website {

            // No email or phone, so open the website
            openLink(website)
        }
    }

    // MARK: - Request Availability Button

    private var availabilityButton: some View {

        Button {

            requestAvailability()

        } label: {

            HStack(spacing: 8) {

                Image(systemName: "calendar")
                    .font(.system(size: 17))

                Text("Request Availability")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(AppTheme.espresso)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(AppTheme.terracotta)
            .clipShape(
                RoundedRectangle(cornerRadius: 10)
            )
            .shadow(
                color: AppTheme.shadow,
                radius: 4,
                x: 0,
                y: 2
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Venue Map

    private var venueMap: some View {

        Map(position: $position, interactionModes: []) {

            // Only show the pin once we found the location
            if let location = venueLocation {

                Annotation(
                    "",
                    coordinate: location,
                    anchor: .center
                ) {

                    ZStack {

                        Circle()
                            .fill(AppTheme.terracotta)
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
                }
            }
        }
        .mapStyle(
            .standard(
                elevation: .flat,
                pointsOfInterest: .excludingAll
            )
        )
        .frame(height: 180)
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(AppTheme.border, lineWidth: 0.8)
        )
        // Tapping the map opens the Maps app
        .onTapGesture {
            openAddress()
        }
        .task {
            await findLocation()
        }
        .accessibilityLabel("Map showing \(venue.name)")
    }

    // Turn the venue address into a map location
    private func findLocation() async {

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

                let coordinate = item.location.coordinate

                venueLocation = coordinate

                // Zoom in close on the venue
                position = .region(
                    MKCoordinateRegion(
                        center: coordinate,
                        span: MKCoordinateSpan(
                            latitudeDelta: 0.01,
                            longitudeDelta: 0.01
                        )
                    )
                )
            }

        } catch {
            // Address not found, the map stays without a pin
        }
    }
}

// MARK: - Preview

#Preview {

    ContactView(venue: VenueData.sampleVenue)
}

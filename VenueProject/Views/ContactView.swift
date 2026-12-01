//
//  ContactView.swift
//  VenueProject

import SwiftUI

struct ContactView: View {

    // The venue we are contacting
    let venue: Venue

    // Used to close this screen
    @Environment(\.dismiss) private var dismiss

    // Used to open the phone, mail and web apps
    @Environment(\.openURL) private var openURL

    // MARK: - Main View

    var body: some View {

        VStack(spacing: 0) {

            header

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 16) {

                    contactTitle

                    contactInformation

                    availabilityButton

                    mapPlaceholder
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .foregroundStyle(Color.black)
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

                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .medium))
                    .frame(width: 32, height: 32)
                    .background(Color.gray.opacity(0.10))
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
                    .frame(width: 34)

                VStack(alignment: .leading, spacing: 3) {

                    Text(title)
                        .font(.system(size: 16, weight: .medium))

                    Text(subtitle)
                        .font(.system(size: 14))
                        .lineLimit(2)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundStyle(Color.black)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(minHeight: 60)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(
                RoundedRectangle(cornerRadius: 10)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        Color.gray.opacity(0.75),
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Request Availability Button

    private var availabilityButton: some View {

        Button {
            // Availability request functionality later
        } label: {

            HStack(spacing: 8) {

                Image(systemName: "calendar")
                    .font(.system(size: 17))

                Text("Request Availability")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(Color.white)
            .clipShape(
                RoundedRectangle(cornerRadius: 10)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        Color.gray.opacity(0.75),
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Static Map Placeholder

    private var mapPlaceholder: some View {

        ZStack {

            RoundedRectangle(cornerRadius: 14)
                .fill(Color.gray.opacity(0.12))

            GeometryReader { geometry in

                let width = geometry.size.width
                let height = geometry.size.height

                Path { path in

                    // Horizontal streets

                    for index in 0..<7 {

                        let y = CGFloat(index) * height / 6

                        path.move(
                            to: CGPoint(x: 0, y: y)
                        )

                        path.addLine(
                            to: CGPoint(x: width, y: y)
                        )
                    }

                    // Vertical streets

                    for index in 0..<9 {

                        let x = CGFloat(index) * width / 8

                        path.move(
                            to: CGPoint(x: x, y: 0)
                        )

                        path.addLine(
                            to: CGPoint(x: x, y: height)
                        )
                    }
                }
                .stroke(
                    Color.white.opacity(0.95),
                    lineWidth: 5
                )
                .rotationEffect(.degrees(-25))
                .scaleEffect(1.5)

                // Main diagonal street

                Path { path in

                    path.move(
                        to: CGPoint(
                            x: 0,
                            y: height * 0.8
                        )
                    )

                    path.addLine(
                        to: CGPoint(
                            x: width,
                            y: height * 0.2
                        )
                    )
                }
                .stroke(Color.white, lineWidth: 10)
            }

            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 35))
                .foregroundStyle(Color.gray)
                .offset(x: 35, y: -15)
        }
        .frame(height: 180)
        .clipShape(
            RoundedRectangle(cornerRadius: 14)
        )
        .accessibilityLabel("Map placeholder")
    }
}

// MARK: - Preview

#Preview {
    ContactView(venue: VenueData.sampleVenue)
}

//
//  ContactView.swift
//  VenueProject

import SwiftUI

struct ContactView: View {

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

            bottomTabBar
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .foregroundStyle(Color.black)
        .preferredColorScheme(.light)
    }

    // MARK: - Header

    private var header: some View {

        HStack {

            Button {
                // Close functionality will be added later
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

        Text("Contact The Masonic Temple")
            .font(.system(size: 23, weight: .bold))
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Contact Information

    private var contactInformation: some View {

        VStack(spacing: 12) {

            contactRow(
                icon: "phone",
                title: "Call",
                subtitle: "(313) 832-7100"
            ) {
                // Phone call functionality later
            }

            contactRow(
                icon: "envelope",
                title: "Email",
                subtitle: "events@themasonic.com"
            ) {
                // Email functionality later
            }

            contactRow(
                icon: "globe",
                title: "Website",
                subtitle: "www.themasonic.com"
            ) {
                // Website functionality later
            }

            contactRow(
                icon: "mappin.and.ellipse",
                title: "Address",
                subtitle: "500 Temple St, Detroit"
            ) {
                // Address functionality later
            }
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

    // MARK: - Bottom Navigation Bar

    private var bottomTabBar: some View {

        HStack(spacing: 0) {

            tabItem(
                title: "Discover",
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
        .background {

            Capsule()
                .fill(Color.gray.opacity(0.07))
                .shadow(
                    color: Color.black.opacity(0.06),
                    radius: 6,
                    x: 0,
                    y: 3
                )
        }
        .overlay {

            Capsule()
                .stroke(
                    Color.gray.opacity(0.15),
                    lineWidth: 0.5
                )
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    // MARK: - Navigation Tab Item

    private func tabItem(
        title: String,
        icon: String
    ) -> some View {

        Button {
            // Navigation functionality later
        } label: {

            VStack(spacing: 4) {

                Image(systemName: icon)
                    .font(.system(size: 23))

                Text(title)
                    .font(.system(size: 10, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(Color.black)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ContactView()
}

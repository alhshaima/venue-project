//
//  FilterView.swift
//  VenueProject

import SwiftUI

struct FilterView: View {

    // MARK: - Temporary Data

    private let eventTypes = [
        "Party",
        "Wedding",
        "Corporate",
        "Meeting"
    ]

    private let priceTiers = [
        "$",
        "$$",
        "$$$",
        "$$$$"
    ]

    private let amenityColumns = [
        GridItem(.flexible(), alignment: .leading),
        GridItem(.flexible(), alignment: .leading)
    ]

    // MARK: - Main View

    var body: some View {

        VStack(spacing: 0) {

            header

            ScrollView(showsIndicators: false) {

                VStack(alignment: .leading, spacing: 26) {

                    locationSection

                    eventTypeSection

                    capacitySection

                    priceSection

                    amenitiesSection

                    actionButtons
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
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

        ZStack {

            Text("Venues")
                .font(.system(size: 30, weight: .bold))

            HStack {

                Button {
                    // Back navigation will be added later
                } label: {

                    Image(systemName: "arrow.left")
                        .font(.system(size: 25, weight: .medium))
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    // Filter functionality will be added later
                } label: {

                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 25))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    // MARK: - Location Section

    private var locationSection: some View {

        HStack {

            Spacer()

            Button {
                // Location selection will be added later
            } label: {

                HStack(spacing: 5) {

                    Image(systemName: "mappin.and.ellipse")

                    Text("Detroit, MI")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background {

                    capsuleBackground(isSelected: true)
                }
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    // MARK: - Event Type Section

    private var eventTypeSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("Event Type")

            HStack(spacing: 10) {

                ForEach(eventTypes, id: \.self) { event in

                    filterCapsule(
                        title: event,
                        isSelected: event == "Wedding"
                    )
                }
            }
        }
    }

    // MARK: - Guest Capacity Section

    private var capacitySection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("Guest Capacity")

            HStack {

                Text("50")

                Spacer()

                Text("300+")
            }
            .font(.system(size: 16))

            capacitySlider

            Text("100-300 guests")
                .font(.system(size: 16))
                .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Capacity Slider UI

    private var capacitySlider: some View {

        GeometryReader { geometry in

            let width = geometry.size.width

            let lowerPosition = width * 0.25
            let upperPosition = width * 0.76

            ZStack(alignment: .leading) {

                // Full slider track

                Capsule()
                    .fill(Color.gray.opacity(0.35))
                    .frame(height: 5)

                // Selected range

                Capsule()
                    .fill(Color.gray)
                    .frame(
                        width: upperPosition - lowerPosition,
                        height: 5
                    )
                    .offset(x: lowerPosition)

                // Lower handle

                Circle()
                    .fill(Color.white)
                    .frame(width: 15, height: 15)
                    .overlay {

                        Circle()
                            .stroke(Color.gray, lineWidth: 1.5)
                    }
                    .position(
                        x: lowerPosition,
                        y: geometry.size.height / 2
                    )

                // Upper handle

                Circle()
                    .fill(Color.white)
                    .frame(width: 15, height: 15)
                    .overlay {

                        Circle()
                            .stroke(Color.gray, lineWidth: 1.5)
                    }
                    .position(
                        x: upperPosition,
                        y: geometry.size.height / 2
                    )
            }
        }
        .frame(height: 20)
        .padding(.horizontal, 2)
    }

    // MARK: - Price Section

    private var priceSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("Price")

            HStack(spacing: 14) {

                ForEach(priceTiers, id: \.self) { price in

                    filterCapsule(
                        title: price,
                        isSelected: price == "$$"
                    )
                    .frame(maxWidth: 65)
                }

                Spacer(minLength: 0)
            }
        }
    }

    // MARK: - Amenities Section

    private var amenitiesSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("Amenities")

            LazyVGrid(
                columns: amenityColumns,
                alignment: .leading,
                spacing: 10
            ) {

                amenityRow(
                    title: "Catering",
                    icon: "fork.knife",
                    isSelected: true
                )

                amenityRow(
                    title: "Bar area",
                    icon: "wineglass",
                    isSelected: false
                )

                amenityRow(
                    title: "Outdoor space",
                    icon: "tree",
                    isSelected: false
                )

                amenityRow(
                    title: "Parking",
                    icon: "car",
                    isSelected: true
                )

                amenityRow(
                    title: "Equipment",
                    icon: "speaker",
                    isSelected: false
                )

                amenityRow(
                    title: "Wi-Fi",
                    icon: "wifi",
                    isSelected: true
                )
            }
        }
    }

    // MARK: - Amenity Row

    private func amenityRow(
        title: String,
        icon: String,
        isSelected: Bool
    ) -> some View {

        Button {
            // Amenity selection will be added later
        } label: {

            HStack(spacing: 6) {

                Image(
                    systemName: isSelected
                    ? "checkmark.square"
                    : "square"
                )
                .font(.system(size: 20))

                Image(systemName: icon)
                    .font(.system(size: 18))
                    .frame(width: 20)

                Text(title)
                    .font(.system(size: 16))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(Color.black)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.system(size: 24, weight: .semibold))
    }

    // MARK: - Filter Capsule

    private func filterCapsule(
        title: String,
        isSelected: Bool
    ) -> some View {

        Button {
            // Filter selection will be added later
        } label: {

            Text(title)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(Color.white)
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background {

                    capsuleBackground(
                        isSelected: isSelected
                    )
                }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Capsule Background

    private func capsuleBackground(
        isSelected: Bool
    ) -> some View {

        Capsule()
            .fill(

                LinearGradient(
                    colors: isSelected
                    ? [
                        Color.gray.opacity(0.75),
                        Color.gray,
                        Color.gray.opacity(0.85)
                    ]
                    : [
                        Color.gray.opacity(0.45),
                        Color.gray.opacity(0.65),
                        Color.gray.opacity(0.50)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay {

                Capsule()
                    .stroke(
                        Color.white.opacity(0.65),
                        lineWidth: 1
                    )
            }
            .shadow(
                color: Color.black.opacity(0.08),
                radius: 4,
                x: 0,
                y: 2
            )
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {

        VStack(spacing: 12) {

            Button {
                // Apply filters will be added later
            } label: {

                Text("Show 24 venues")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background {

                        capsuleBackground(
                            isSelected: true
                        )
                    }
            }
            .buttonStyle(.plain)

            Button {
                // Clear filters will be added later
            } label: {

                Text("Clear all")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background {

                        capsuleBackground(
                            isSelected: false
                        )
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.top, 4)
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
            // Navigation will be added later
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
    FilterView()
}

//
//  FilterView.swift
//  VenueProject
//

import SwiftUI
import Combine

// Remembers the choices made on the filter screen

class FilterStore: ObservableObject {

    @Published var events: [EventType] = []
    @Published var prices: [PriceTier] = []
    @Published var amenities: [Amenity] = []
    @Published var minGuests: Double = 0

    // Does this venue pass every filter?

    func matches(_ venue: Venue) -> Bool {

        // Event type: needs at least one of the picked types

        if events.isEmpty == false {

            var found = false

            for event in venue.eventTypes {

                if events.contains(event) {
                    found = true
                }
            }

            if found == false {
                return false
            }
        }

        // Price

        if prices.isEmpty == false {

            if prices.contains(venue.priceTier) == false {
                return false
            }
        }

        // Amenities: needs every picked amenity

        for amenity in amenities {

            if venue.amenities.contains(amenity) == false {
                return false
            }
        }

        // Guest capacity

        if Double(venue.capacity) < minGuests {
            return false
        }

        return true
    }

    // Add the event if it is not picked, remove it if it is

    func toggleEvent(_ event: EventType) {

        if let index = events.firstIndex(of: event) {
            events.remove(at: index)
        } else {
            events.append(event)
        }
    }

    func togglePrice(_ price: PriceTier) {

        if let index = prices.firstIndex(of: price) {
            prices.remove(at: index)
        } else {
            prices.append(price)
        }
    }

    func toggleAmenity(_ amenity: Amenity) {

        if let index = amenities.firstIndex(of: amenity) {
            amenities.remove(at: index)
        } else {
            amenities.append(amenity)
        }
    }

    // Reset every choice

    func clearAll() {

        events = []
        prices = []
        amenities = []
        minGuests = 0
    }
}

// MARK: - Filter View

struct FilterView: View {

    // The choices, shared with VenueView

    @ObservedObject var filters: FilterStore

    // How many venues match the filters right now

    private var venueCount: Int {

        var count = 0

        for venue in VenueData.venues {

            if filters.matches(venue) {
                count += 1
            }
        }

        return count
    }

    // Used to go back to the venue list

    @Environment(\.dismiss) private var dismiss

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

        ZStack {

            Text("Venue Filters")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(AppTheme.espresso)

            HStack {

                Button {

                    dismiss()

                } label: {

                    Image(systemName: "arrow.left")
                        .font(.system(size: 25, weight: .medium))
                        .foregroundStyle(AppTheme.espresso)
                }
                .buttonStyle(.plain)

                Spacer()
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

            Spacer()
        }
    }

    // MARK: - Event Type Section

    private var eventTypeSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("Event Type")

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {

                ForEach(EventType.allCases, id: \.self) { event in

                    eventTypeCard(event: event)
                }
            }
        }
    }

    // MARK: - Event Type Card

    private func eventTypeCard(event: EventType) -> some View {

        let isSelected = filters.events.contains(event)

        return Button {

            filters.toggleEvent(event)

        } label: {

            VStack(spacing: 10) {

                Image(systemName: eventIcon(for: event))
                    .font(.system(size: 30, weight: .medium))

                Text(event.displayName)
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundStyle(
                isSelected
                ? Color.white
                : AppTheme.espresso
            )
            .frame(maxWidth: .infinity)
            .frame(height: 95)
            .background {

                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isSelected
                        ? AppTheme.sage
                        : AppTheme.cardBackground
                    )
            }
            .overlay {

                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected
                        ? AppTheme.sage
                        : AppTheme.border,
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
    }

    // MARK: - Event Type Icons

    private func eventIcon(for event: EventType) -> String {

        switch event {

        case .party:
            return "party.popper"

        case .wedding:
            return "heart.circle"

        case .corporate:
            return "briefcase"

        case .meeting:
            return "person.3"
        }
    }

    // MARK: - Guest Capacity Section

    private var capacitySection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("Guest Capacity")

            Slider(
                value: $filters.minGuests,
                in: 0...600,
                step: 50
            )
            .tint(AppTheme.sage)

            if filters.minGuests == 0 {

                Text("Any size")
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(maxWidth: .infinity)

            } else {

                Text("At least \(Int(filters.minGuests)) guests")
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - Price Section

    private var priceSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("Price")

            HStack(spacing: 14) {

                ForEach(PriceTier.allCases, id: \.self) { price in

                    filterCapsule(
                        title: price.displayName,
                        isSelected: filters.prices.contains(price)
                    ) {

                        filters.togglePrice(price)
                    }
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

                ForEach(Amenity.allCases, id: \.self) { amenity in

                    amenityRow(amenity: amenity)
                }
            }
        }
    }

    // MARK: - Amenity Row

    private func amenityRow(amenity: Amenity) -> some View {

        let isSelected = filters.amenities.contains(amenity)

        return Button {

            filters.toggleAmenity(amenity)

        } label: {

            HStack(spacing: 6) {

                Image(
                    systemName: isSelected
                    ? "checkmark.square.fill"
                    : "square"
                )
                .font(.system(size: 20))
                .foregroundStyle(
                    isSelected
                    ? AppTheme.sage
                    : AppTheme.espresso
                )

                Image(systemName: amenity.iconName)
                    .font(.system(size: 18))
                    .frame(width: 20)
                    .foregroundStyle(AppTheme.espresso)

                Text(amenity.displayName)
                    .font(.system(size: 16))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .foregroundStyle(AppTheme.espresso)
            }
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
            .foregroundStyle(AppTheme.espresso)
    }

    // MARK: - Filter Capsule

    private func filterCapsule(
        title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {

        Button {

            action()

        } label: {

            Text(title)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(AppTheme.espresso)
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
                isSelected
                ? AppTheme.sage
                : AppTheme.sand.opacity(0.40)
            )
            .overlay {

                Capsule()
                    .stroke(
                        isSelected
                        ? AppTheme.sage
                        : AppTheme.border,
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

    // MARK: - Action Buttons

    private var actionButtons: some View {

        VStack(spacing: 12) {

            // Goes back to the list, which is already filtered

            Button {

                dismiss()

            } label: {

                Text("Show \(venueCount) venues")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.espresso)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background {

                        capsuleBackground(
                            isSelected: true
                        )
                    }
            }
            .buttonStyle(.plain)

            // Resets every choice

            Button {

                filters.clearAll()

            } label: {

                Text("Clear all")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.espresso)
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
}

// MARK: - Preview

#Preview {

    FilterView(filters: FilterStore())
}

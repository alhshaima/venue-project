//
//  DiscoverView.swift
//  MyApp
//
//  Created by Shaima Al-Harethi on 11/30/26.
//


//
//  DiscoverView.swift
//  VenueFinder
//

import SwiftUI

struct DiscoverView: View {

    @State private var searchText = ""
    @State private var selectedEvent: String? = nil
    @State private var savedVenues: Set<String> = []
    @State private var currentPage = 0
    @State private var selectedTab = "Discover"

    // MARK: - Temporary Data

    private let eventTypes = [
        ("Party", "party.popper"),
        ("Wedding", "heart.circle"),
        ("Corporate", "briefcase"),
        ("Meeting", "person.3"),
        ("Event", "figure.dance"),
        ("Other", "ellipsis")
    ]

    private let featuredVenues = [
        "Masonic Temple",
        "Marble Bar",
        "Tangent Gallery"
    ]

    private let tabs = [
        ("Discover", "house"),
        ("Search", "magnifyingglass"),
        ("Map", "map"),
        ("Saved", "heart")
    ]

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    // MARK: - Main View

    var body: some View {
        VStack(spacing: 0) {

            header

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    searchBar

                    eventTypeSection

                    featuredVenueSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }

            bottomTabBar
        }
        .background(Color.white)
        .foregroundStyle(Color.black)
        .preferredColorScheme(.light)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 6) {

            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 24))

            Text("Venue Finder")
                .font(.system(size: 24, weight: .bold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 8) {

            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)

            TextField(
                "Search venues, city, or event",
                text: $searchText
            )
            .font(.system(size: 14))
            .submitLabel(.search)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                }
            } else {
                Image(systemName: "mic")
                    .foregroundStyle(.gray)
            }
        }
        .padding(12)
        .background(Color.gray.opacity(0.10))
        .clipShape(Capsule())
    }

    // MARK: - Event Types Section

    private var eventTypeSection: some View {
        VStack(alignment: .leading, spacing: 10) {

            Text("Event Type")
                .font(.system(size: 21, weight: .semibold))

            LazyVGrid(columns: columns, spacing: 10) {

                ForEach(eventTypes, id: \.0) { event in

                    eventTypeCard(
                        title: event.0,
                        icon: event.1
                    )
                }
            }
        }
    }

    // MARK: - Event Type Card

    private func eventTypeCard(
        title: String,
        icon: String
    ) -> some View {

        Button {
            selectedEvent = title
        } label: {

            VStack(spacing: 10) {

                Image(systemName: icon)
                    .font(.system(size: 28))

                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 95)
            .background(
                selectedEvent == title
                ? Color.gray.opacity(0.18)
                : Color.white
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        selectedEvent == title
                        ? Color.black
                        : Color.gray,
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Featured Venues Section

    private var featuredVenueSection: some View {

        VStack(alignment: .leading, spacing: 10) {

            HStack {

                Text("Featured Venues")
                    .font(.system(size: 21, weight: .semibold))

                Spacer()

                Button {
                    selectedTab = "Search"
                } label: {
                    Text("See All")
                        .font(.system(size: 13, weight: .medium))
                }
                .buttonStyle(.plain)
            }

            TabView(selection: $currentPage) {

                ForEach(featuredVenues.indices, id: \.self) { index in

                    featuredVenueCard(
                        name: featuredVenues[index]
                    )
                    .padding(.horizontal, 2)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 225)

            HStack(spacing: 6) {

                ForEach(featuredVenues.indices, id: \.self) { index in

                    Circle()
                        .fill(
                            currentPage == index
                            ? Color.black
                            : Color.gray.opacity(0.35)
                        )
                        .frame(width: 6, height: 6)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Featured Venue Card

    private func featuredVenueCard(name: String) -> some View {

        VStack(alignment: .leading, spacing: 0) {

            // Temporary image placeholder

            ZStack {

                Rectangle()
                    .fill(Color.gray.opacity(0.35))

                Image(systemName: "photo")
                    .font(.system(size: 40))
                    .foregroundStyle(.gray)
            }
            .frame(height: 165)

            HStack(alignment: .top) {

                VStack(alignment: .leading, spacing: 5) {

                    Text(name)
                        .font(.system(size: 17, weight: .semibold))

                    HStack(spacing: 4) {

                        Image(systemName: "mappin.and.ellipse")

                        Text("Detroit, MI")
                    }
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)
                }

                Spacer()

                Button {

                    if savedVenues.contains(name) {
                        savedVenues.remove(name)
                    } else {
                        savedVenues.insert(name)
                    }

                } label: {

                    Image(
                        systemName: savedVenues.contains(name)
                        ? "heart.fill"
                        : "heart"
                    )
                    .font(.system(size: 20))
                }
                .buttonStyle(.plain)
            }
            .padding(10)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray, lineWidth: 1)
        }
    }

    // MARK: - Bottom Navigation Bar

    private var bottomTabBar: some View {

        HStack(spacing: 0) {

            ForEach(tabs, id: \.0) { tab in

                Button {

                    selectedTab = tab.0

                } label: {

                    VStack(spacing: 4) {

                        Image(systemName: tab.1)
                            .font(.system(size: 20))

                        Text(tab.0)
                            .font(.system(size: 10))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        selectedTab == tab.0
                        ? Color.gray.opacity(0.18)
                        : Color.clear
                    )
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.gray.opacity(0.08))
        .clipShape(Capsule())
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 5)
    }
}

// MARK: - Preview

#Preview {
    DiscoverView()
}

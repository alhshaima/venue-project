import SwiftUI

// The three tabs in the bottom bar
enum AppTab {
    case search
    case map
    case saved
}

struct ContentView: View {

    // Which tab is open right now
    @State private var selectedTab: AppTab = .search

    var body: some View {

        VStack(spacing: 0) {

            // Show the screen for the selected tab
            switch selectedTab {

            case .search:
                VenueView()

            case .map:
                Text("Map coming soon")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            case .saved:
                Text("Saved coming soon")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            BottomTabBar(selectedTab: $selectedTab)
        }
        .background(Color.white)
        .foregroundStyle(Color.black)
        .preferredColorScheme(.light)
    }
}

// The bottom bar shared by every screen
struct BottomTabBar: View {

    @Binding var selectedTab: AppTab

    var body: some View {

        HStack(spacing: 0) {

            tabItem(
                title: "Search",
                icon: "magnifyingglass",
                tab: .search
            )

            tabItem(
                title: "Map",
                icon: "map",
                tab: .map
            )

            tabItem(
                title: "Saved",
                icon: "heart",
                tab: .saved
            )
        }
        .padding(.vertical, 6)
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

    // One button in the bar
    private func tabItem(
        title: String,
        icon: String,
        tab: AppTab
    ) -> some View {

        Button {
            selectedTab = tab
        } label: {

            VStack(spacing: 4) {

                Image(systemName: icon)
                    .font(.system(size: 23))

                Text(title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(.black)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(
                Capsule()
                    .fill(
                        selectedTab == tab
                        ? Color.gray.opacity(0.35)
                        : Color.clear
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}

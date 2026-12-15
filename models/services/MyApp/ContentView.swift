
import SwiftUI
import CoreLocation

struct ContentView: View {

    // MARK: - State Properties

    @State private var stations: [ChargingFeature] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    @StateObject private var locationManager = LocationManager()
    @StateObject private var favoritesManager = FavoritesManager()

    private let apiService = APIService()

    // MARK: - Filter and Sort Charging Stations

    private var filteredStations: [ChargingFeature] {

        let filtered = stations.filter { station in
            guard !searchText.isEmpty else {
                return true
            }

            return station.address.localizedCaseInsensitiveContains(searchText) ||
                   station.operatorName.localizedCaseInsensitiveContains(searchText) ||
                   station.chargingID.localizedCaseInsensitiveContains(searchText)
        }

        guard let userLocation = locationManager.userLocation else {
            return filtered
        }

        return filtered.sorted { first, second in

            let firstLocation = CLLocation(
                latitude: first.coordinate.latitude,
                longitude: first.coordinate.longitude
            )

            let secondLocation = CLLocation(
                latitude: second.coordinate.latitude,
                longitude: second.coordinate.longitude
            )

            return userLocation.distance(from: firstLocation) <
                   userLocation.distance(from: secondLocation)
        }
    }

    // MARK: - Favorite Stations

    private var favoriteStations: [ChargingFeature] {
        stations.filter { station in
            favoritesManager.isFavorite(station)
        }
    }

    // MARK: - Calculate Distance

    private func distanceText(for station: ChargingFeature) -> String {

        guard let userLocation = locationManager.userLocation else {
            return "Waiting for location..."
        }

        let stationLocation = CLLocation(
            latitude: station.coordinate.latitude,
            longitude: station.coordinate.longitude
        )

        let distance = userLocation.distance(from: stationLocation)

        if distance < 1000 {
            return String(format: "%.0f m away", distance)
        } else {
            return String(format: "%.2f km away", distance / 1000)
        }
    }

    // MARK: - Main View

    var body: some View {

        TabView {

            // MARK: Charging Stations Tab

            NavigationStack {
                Group {

                    if isLoading && stations.isEmpty {
                        ProgressView("Loading charging stations...")

                    } else if let errorMessage = errorMessage {
                        ContentUnavailableView(
                            "Unable to Load Data",
                            systemImage: "wifi.exclamationmark",
                            description: Text(errorMessage)
                        )

                    } else if stations.isEmpty {
                        ContentUnavailableView(
                            "No Charging Stations",
                            systemImage: "ev.plug"
                        )

                    } else if filteredStations.isEmpty {
                        ContentUnavailableView.search(text: searchText)

                    } else {
                        List(filteredStations) { station in
                            stationRow(station)
                        }
                    }
                }
                .navigationTitle("Vienna Charging")
                .searchable(
                    text: $searchText,
                    prompt: "Address, operator or ID"
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task {
                                await loadStations()
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .disabled(isLoading)
                    }
                }
            }
            .tabItem {
                Label("Stations", systemImage: "ev.plug")
            }

            // MARK: Favorites Tab

            NavigationStack {
                Group {

                    if favoriteStations.isEmpty {
                        ContentUnavailableView(
                            "No Favorites Yet",
                            systemImage: "heart",
                            description: Text(
                                "Tap the heart next to a charging station to save it here."
                            )
                        )

                    } else {
                        List(favoriteStations) { station in
                            stationRow(station)
                        }
                    }
                }
                .navigationTitle("Favorites")
            }
            .tabItem {
                Label("Favorites", systemImage: "heart.fill")
            }
        }

        // MARK: Initial Loading and Location Permission

        .task {
            await loadStations()
            locationManager.requestPermission()
        }
    }

    // MARK: - Charging Station Row

    private func stationRow(_ station: ChargingFeature) -> some View {

        HStack(spacing: 10) {

            NavigationLink {
                StationDetailView(station: station)
            } label: {

                VStack(alignment: .leading, spacing: 6) {

                    Text(station.address)
                        .font(.headline)

                    Text(station.operatorName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text("ID: \(station.chargingID)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Label(
                        distanceText(for: station),
                        systemImage: "location"
                    )
                    .font(.caption)
                    .foregroundStyle(.green)
                }
                .padding(.vertical, 5)
            }

            // Favorite Button

            Button {
                favoritesManager.toggleFavorite(station)
            } label: {
                Image(
                    systemName: favoritesManager.isFavorite(station)
                    ? "heart.fill"
                    : "heart"
                )
                .font(.title3)
                .foregroundStyle(
                    favoritesManager.isFavorite(station)
                    ? .red
                    : .secondary
                )
                .frame(width: 40, height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                favoritesManager.isFavorite(station)
                ? "Remove from favorites"
                : "Add to favorites"
            )
        }
    }

    // MARK: - Load Charging Stations

    @MainActor
    private func loadStations() async {

        isLoading = true
        errorMessage = nil

        do {
            stations = try await apiService.fetchChargingStations()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}


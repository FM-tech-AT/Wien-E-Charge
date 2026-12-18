
import SwiftUI
import CoreLocation

struct ContentView: View {

    // MARK: - State Properties

    @State private var stations: [ChargingFeature] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    // MARK: - Managers

    @StateObject private var locationManager = LocationManager()
    @StateObject private var favoritesManager = FavoritesManager()

    private let apiService = APIService()

    // MARK: - Filtered Stations

    private var filteredStations: [ChargingFeature] {

        let filtered = stations.filter { station in

            guard !searchText.isEmpty else {
                return true
            }

            return station.address.localizedCaseInsensitiveContains(searchText) ||
                   station.operatorName.localizedCaseInsensitiveContains(searchText) ||
                   station.chargingID.localizedCaseInsensitiveContains(searchText)
        }

        // Sort by distance when user location is available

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
        stations.filter { favoritesManager.isFavorite($0) }
    }

    // MARK: - Main View

    var body: some View {

        TabView {

            // MARK: - Stations Tab

            NavigationStack {

                Group {

                    if isLoading && stations.isEmpty {

                        ProgressView("Loading charging stations...")

                    } else if let errorMessage = errorMessage,
                              stations.isEmpty {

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

                        ContentUnavailableView.search(
                            text: searchText
                        )

                    } else {

                        List(filteredStations) { station in
                            stationRow(station)
                        }
                        .listStyle(.insetGrouped)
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

            // MARK: - Map Tab

            NavigationStack {

                Group {

                    if isLoading && stations.isEmpty {

                        ProgressView("Loading map data...")

                    } else if stations.isEmpty {

                        ContentUnavailableView(
                            "No Charging Stations",
                            systemImage: "map",
                            description: Text(
                                errorMessage ?? "Charging station locations will appear here."
                            )
                        )

                    } else {

                        ChargingStationsMapView(
                            stations: stations
                        )
                    }
                }
                .navigationTitle("Charging Stations Map")
                .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("Map", systemImage: "map.fill")
            }

            // MARK: - Favorites Tab

            NavigationStack {

                Group {

                    if favoriteStations.isEmpty {

                        ContentUnavailableView(
                            "No Favorites Yet",
                            systemImage: "heart",
                            description: Text(
                                "Add charging stations using the heart button."
                            )
                        )

                    } else {

                        List(favoriteStations) { station in
                            stationRow(station)
                        }
                        .listStyle(.insetGrouped)
                    }
                }
                .navigationTitle("Favorites")
            }
            .tabItem {
                Label("Favorites", systemImage: "heart.fill")
            }
        }

        // MARK: - Environment Objects

        .environmentObject(locationManager)
        .environmentObject(favoritesManager)

        // MARK: - Initial Loading

        .task {

            locationManager.requestPermission()

            await loadStations()
        }
    }

    // MARK: - Station Row

    private func stationRow(
        _ station: ChargingFeature
    ) -> some View {

        HStack(spacing: 10) {

            NavigationLink {

                StationDetailView(station: station)

            } label: {

                VStack(alignment: .leading, spacing: 5) {

                    Text(station.address)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(station.operatorName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text("ID: \(station.chargingID)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let distance = distanceText(for: station) {

                        Label(
                            distance,
                            systemImage: "location.fill"
                        )
                        .font(.caption)
                        .foregroundStyle(.green)
                    }
                }
                .padding(.vertical, 5)
            }

            Spacer()

            // Favorite Button

            Button {

                favoritesManager.toggleFavorite(station)

            } label: {

                Image(
                    systemName: favoritesManager.isFavorite(station)
                    ? "heart.fill"
                    : "heart"
                )
                .foregroundStyle(
                    favoritesManager.isFavorite(station)
                    ? .red
                    : .secondary
                )
                .font(.title3)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Distance Calculation

    private func distanceText(
        for station: ChargingFeature
    ) -> String? {

        guard let userLocation = locationManager.userLocation else {
            return nil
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

    // MARK: - Load Stations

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


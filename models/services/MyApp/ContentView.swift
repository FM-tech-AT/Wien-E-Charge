
import SwiftUI
import CoreLocation

struct ContentView: View {

    // MARK: - State Properties

    @State private var stations: [ChargingFeature] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    @StateObject private var locationManager = LocationManager()

    private let apiService = APIService()

    // MARK: - Filter and Sort Charging Stations

    private var filteredStations: [ChargingFeature] {

        // First, filter stations based on search text
        let filtered = stations.filter { station in

            guard !searchText.isEmpty else {
                return true
            }

            return station.address.localizedCaseInsensitiveContains(searchText) ||
                   station.operatorName.localizedCaseInsensitiveContains(searchText) ||
                   station.chargingID.localizedCaseInsensitiveContains(searchText)
        }

        // If user location is not available, keep original order
        guard let userLocation = locationManager.userLocation else {
            return filtered
        }

        // Sort stations by distance from user
        return filtered.sorted { first, second in

            let firstLocation = CLLocation(
                latitude: first.coordinate.latitude,
                longitude: first.coordinate.longitude
            )

            let secondLocation = CLLocation(
                latitude: second.coordinate.latitude,
                longitude: second.coordinate.longitude
            )

            let firstDistance = userLocation.distance(from: firstLocation)
            let secondDistance = userLocation.distance(from: secondLocation)

            return firstDistance < secondDistance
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
                    }
                }
            }

            // MARK: - Navigation Title

            .navigationTitle("Vienna Charging")

            // MARK: - Search

            .searchable(
                text: $searchText,
                prompt: "Address, operator or ID"
            )

            // MARK: - Refresh Button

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

            // MARK: - Initial Loading and Location Permission

            .task {

                await loadStations()
                locationManager.requestPermission()
            }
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


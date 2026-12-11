
import Foundation

struct APIService {

    private let urlString =
        "https://datenkarte.at/api/data/stadt-wien/e-ladestationen"

    func fetchChargingStations() async throws -> [ChargingFeature] {

        // Create API URL
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        // Send API request
        let (data, response) =
            try await URLSession.shared.data(from: url)

        // Check HTTP response
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        // Decode JSON response
        let result = try JSONDecoder().decode(
            GeoJSONResponse.self,
            from: data
        )

        // Return charging stations
        return result.features
    }
}


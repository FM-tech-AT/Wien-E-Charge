
import Foundation

enum APIServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case decodingError
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The API URL is invalid."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .serverError(let statusCode):
            return "Server error. Status code: \(statusCode)"
        case .decodingError:
            return "Unable to process the charging station data."
        case .networkError:
            return "Please check your internet connection and try again."
        }
    }
}

struct APIService {

    private let urlString =
        "https://datenkarte.at/api/data/stadt-wien/e-ladestationen"

    func fetchChargingStations() async throws -> [ChargingFeature] {

        guard let url = URL(string: urlString) else {
            throw APIServiceError.invalidURL
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIServiceError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                throw APIServiceError.serverError(httpResponse.statusCode)
            }

            do {
                let result = try JSONDecoder().decode(
                    GeoJSONResponse.self,
                    from: data
                )

                return result.features

            } catch {
                throw APIServiceError.decodingError
            }

        } catch let error as APIServiceError {
            throw error
        } catch {
            throw APIServiceError.networkError
        }
    }
}


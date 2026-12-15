
import Foundation
import Combine

@MainActor
final class FavoritesManager: ObservableObject {

    // MARK: - Published Properties

    @Published private(set) var favoriteIDs: Set<Int> = []

    private let storageKey = "favoriteChargingStationIDs"

    // MARK: - Initializer

    init() {
        loadFavorites()
    }

    // MARK: - Load Favorites

    private func loadFavorites() {
        let savedIDs = UserDefaults.standard.array(
            forKey: storageKey
        ) as? [Int] ?? []

        favoriteIDs = Set(savedIDs)
    }

    // MARK: - Save Favorites

    private func saveFavorites() {
        let ids = Array(favoriteIDs)

        UserDefaults.standard.set(
            ids,
            forKey: storageKey
        )
    }

    // MARK: - Check Favorite Status

    func isFavorite(_ station: ChargingFeature) -> Bool {
        favoriteIDs.contains(station.id)
    }

    // MARK: - Toggle Favorite

    func toggleFavorite(_ station: ChargingFeature) {

        if favoriteIDs.contains(station.id) {
            favoriteIDs.remove(station.id)
        } else {
            favoriteIDs.insert(station.id)
        }

        saveFavorites()
    }

    // MARK: - Remove Favorite

    func removeFavorite(_ station: ChargingFeature) {
        favoriteIDs.remove(station.id)
        saveFavorites()
    }
}


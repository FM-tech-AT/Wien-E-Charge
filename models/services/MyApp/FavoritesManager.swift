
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
        UserDefaults.standard.set(
            Array(favoriteIDs),
            forKey: storageKey
        )
    }

    // MARK: - Check Favorite Status

    func isFavorite(_ station: ChargingFeature) -> Bool {
        favoriteIDs.contains(station.id)
    }

    // MARK: - Add Favorite

    func addFavorite(_ station: ChargingFeature) {
        guard !favoriteIDs.contains(station.id) else {
            return
        }

        favoriteIDs.insert(station.id)
        saveFavorites()
    }

    // MARK: - Toggle Favorite

    func toggleFavorite(_ station: ChargingFeature) {
        if isFavorite(station) {
            removeFavorite(station)
        } else {
            addFavorite(station)
        }
    }

    // MARK: - Remove Favorite

    func removeFavorite(_ station: ChargingFeature) {
        guard favoriteIDs.contains(station.id) else {
            return
        }

        favoriteIDs.remove(station.id)
        saveFavorites()
    }

    // MARK: - Remove by ID

    func removeFavorite(id: Int) {
        guard favoriteIDs.contains(id) else {
            return
        }

        favoriteIDs.remove(id)
        saveFavorites()
    }
}


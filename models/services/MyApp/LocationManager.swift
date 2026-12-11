
import Foundation
import CoreLocation
import Combine

@MainActor
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    // MARK: - Location Manager

    private let locationManager = CLLocationManager()

    // MARK: - Published Properties

    @Published var userLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus

    @Published var locationError: String?

    // MARK: - Initializer

    override init() {
        authorizationStatus = locationManager.authorizationStatus

        super.init()

        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10
    }

    // MARK: - Request Location Permission

    func requestPermission() {

        switch locationManager.authorizationStatus {

        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()

        case .authorizedWhenInUse, .authorizedAlways:
            startUpdatingLocation()

        case .denied:
            locationError = "Location permission denied. Enable it in Settings."

        case .restricted:
            locationError = "Location access is restricted."

        @unknown default:
            locationError = "Unknown location authorization status."
        }
    }

    // MARK: - Start Location Updates

    func startUpdatingLocation() {

        guard authorizationStatus == .authorizedWhenInUse ||
              authorizationStatus == .authorizedAlways else {
            return
        }

        guard CLLocationManager.locationServicesEnabled() else {
            locationError = "Location Services are disabled."
            return
        }

        locationManager.startUpdatingLocation()
    }

    // MARK: - Stop Location Updates

    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }

    // MARK: - Authorization Changed

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {

        authorizationStatus = manager.authorizationStatus

        switch authorizationStatus {

        case .authorizedWhenInUse, .authorizedAlways:
            locationError = nil
            startUpdatingLocation()

        case .denied:
            locationError = "Location permission denied."

        case .restricted:
            locationError = "Location access is restricted."

        case .notDetermined:
            break

        @unknown default:
            locationError = "Unknown authorization status."
        }
    }

    // MARK: - Location Updated

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {

        guard let latestLocation = locations.last else {
            return
        }

        userLocation = latestLocation
        locationError = nil
    }

    // MARK: - Location Error

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {

        locationError = error.localizedDescription

        print("Location error: \(error.localizedDescription)")
    }
}


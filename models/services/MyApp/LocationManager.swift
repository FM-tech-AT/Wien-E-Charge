
import Foundation
import CoreLocation
import Combine

@MainActor
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    private let locationManager = CLLocationManager()

    @Published var userLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus
    @Published var locationError: String?

    override init() {
        authorizationStatus = locationManager.authorizationStatus
        super.init()

        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10
    }

    func requestPermission() {
        switch locationManager.authorizationStatus {

        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()

        case .authorizedWhenInUse, .authorizedAlways:
            startUpdatingLocation()

        case .denied:
            locationError = "Location permission denied."

        case .restricted:
            locationError = "Location access is restricted."

        @unknown default:
            locationError = "Unknown authorization status."
        }
    }

    func startUpdatingLocation() {
        guard authorizationStatus == .authorizedWhenInUse ||
              authorizationStatus == .authorizedAlways else {
            print("Location permission is not available.")
            return
        }

        locationError = nil

        locationManager.requestLocation()
        locationManager.startUpdatingLocation()

        print("Location updates started.")
    }

    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {
        authorizationStatus = manager.authorizationStatus

        print("Authorization status: \(authorizationStatus.rawValue)")

        switch authorizationStatus {

        case .authorizedWhenInUse, .authorizedAlways:
            startUpdatingLocation()

        case .denied:
            stopUpdatingLocation()
            locationError = "Location permission denied."

        case .restricted:
            stopUpdatingLocation()
            locationError = "Location access is restricted."

        case .notDetermined:
            break

        @unknown default:
            locationError = "Unknown authorization status."
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let latestLocation = locations.last else {
            return
        }

        userLocation = latestLocation
        locationError = nil

        print("Latitude: \(latestLocation.coordinate.latitude)")
        print("Longitude: \(latestLocation.coordinate.longitude)")
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        locationError = error.localizedDescription
        print("Location error: \(error.localizedDescription)")
    }
}


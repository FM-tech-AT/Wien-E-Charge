
import SwiftUI
import MapKit
import CoreLocation

// MARK: - Charging Station Annotation

final class ChargingStationAnnotation: NSObject, MKAnnotation {
    let stationID: Int
    let coordinate: CLLocationCoordinate2D
    let title: String?
    let subtitle: String?

    init(station: ChargingFeature) {
        self.stationID = station.id
        self.coordinate = station.coordinate
        self.title = station.address
        self.subtitle = station.operatorName
        super.init()
    }
}

// MARK: - Map View

struct ChargingStationsMapView: View {

    let stations: [ChargingFeature]

    @EnvironmentObject private var locationManager: LocationManager

    var body: some View {
        ZStack(alignment: .top) {

            ChargingMapRepresentable(
                stations: stations
            )
            .ignoresSafeArea(edges: .bottom)

            Text("\(stations.count.formatted()) Charging Stations")
                .font(.headline)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(.regularMaterial)
                .clipShape(Capsule())
                .padding(.top, 12)
        }
        .navigationTitle("Charging Stations Map")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            locationManager.requestPermission()
        }
    }
}

// MARK: - UIKit Map Representable

struct ChargingMapRepresentable: UIViewRepresentable {

    let stations: [ChargingFeature]

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> MKMapView {

        let mapView = MKMapView()

        mapView.delegate = context.coordinator

        // Show Apple's blue user-location dot
        mapView.showsUserLocation = true

        // Map configuration
        mapView.mapType = .standard
        mapView.showsCompass = true
        mapView.showsScale = true
        mapView.pointOfInterestFilter = .includingAll

        // Initial region: Vienna
        let vienna = CLLocationCoordinate2D(
            latitude: 48.2082,
            longitude: 16.3738
        )

        let region = MKCoordinateRegion(
            center: vienna,
            span: MKCoordinateSpan(
                latitudeDelta: 0.35,
                longitudeDelta: 0.35
            )
        )

        mapView.setRegion(region, animated: false)

        // Add charging station annotations
        let annotations = stations.map {
            ChargingStationAnnotation(station: $0)
        }

        mapView.addAnnotations(annotations)

        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {

        let existingAnnotations = mapView.annotations.compactMap {
            $0 as? ChargingStationAnnotation
        }

        let existingIDs = Set(existingAnnotations.map {
            $0.stationID
        })

        let newIDs = Set(stations.map {
            $0.id
        })

        // Update annotations only if station data changed
        guard existingIDs != newIDs else {
            return
        }

        mapView.removeAnnotations(existingAnnotations)

        let newAnnotations = stations.map {
            ChargingStationAnnotation(station: $0)
        }

        mapView.addAnnotations(newAnnotations)
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, MKMapViewDelegate {

        func mapView(
            _ mapView: MKMapView,
            viewFor annotation: MKAnnotation
        ) -> MKAnnotationView? {

            // Keep Apple's default blue user-location marker
            if annotation is MKUserLocation {
                return nil
            }

            // Cluster annotation
            if annotation is MKClusterAnnotation {

                let identifier = "ChargingCluster"

                let view = mapView.dequeueReusableAnnotationView(
                    withIdentifier: identifier
                ) as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(
                        annotation: annotation,
                        reuseIdentifier: identifier
                    )

                view.annotation = annotation
                view.markerTintColor = .systemGreen
                view.glyphText = "\( (annotation as! MKClusterAnnotation).memberAnnotations.count )"
                view.displayPriority = .required

                return view
            }

            // Individual charging station
            guard annotation is ChargingStationAnnotation else {
                return nil
            }

            let identifier = "ChargingStation"

            let view = mapView.dequeueReusableAnnotationView(
                withIdentifier: identifier
            ) as? MKMarkerAnnotationView
                ?? MKMarkerAnnotationView(
                    annotation: annotation,
                    reuseIdentifier: identifier
                )

            view.annotation = annotation
            view.markerTintColor = .systemGreen
            view.glyphImage = UIImage(systemName: "bolt.fill")
            view.canShowCallout = true
            view.clusteringIdentifier = "chargingStations"
            view.displayPriority = .defaultHigh

            return view
        }
    }
}



import SwiftUI
import MapKit
import CoreLocation

struct ChargingStationsMapView: View {

    let stations: [ChargingFeature]

    @State private var selectedStation: ChargingFeature?

    var body: some View {

        ZStack(alignment: .top) {

            ClusteredChargingMap(
                stations: stations,
                selectedStation: $selectedStation
            )
            .ignoresSafeArea(edges: .bottom)

            Text("\(stations.count) Charging Stations")
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.regularMaterial)
                .clipShape(Capsule())
                .padding(.top, 12)
        }
        .navigationTitle("Charging Stations Map")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedStation) { station in
            NavigationStack {
                StationDetailView(station: station)
            }
        }
    }
}

// MARK: - MapKit Clustering

private struct ClusteredChargingMap: UIViewRepresentable {

    let stations: [ChargingFeature]
    @Binding var selectedStation: ChargingFeature?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> MKMapView {

        let mapView = MKMapView()

        mapView.delegate = context.coordinator
        mapView.mapType = .standard
        mapView.showsCompass = true
        mapView.showsScale = true

        mapView.register(
            MKMarkerAnnotationView.self,
            forAnnotationViewWithReuseIdentifier: "Station"
        )

        mapView.register(
            MKMarkerAnnotationView.self,
            forAnnotationViewWithReuseIdentifier: "Cluster"
        )

        let region = initialRegion

        mapView.setRegion(region, animated: false)

        mapView.addAnnotations(
            stations.map { StationMapAnnotation(station: $0) }
        )

        context.coordinator.stationIDs = Set(stations.map(\.id))

        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {

        context.coordinator.parent = self

        let newIDs = Set(stations.map(\.id))

        guard newIDs != context.coordinator.stationIDs else {
            return
        }

        let oldAnnotations = mapView.annotations.compactMap {
            $0 as? StationMapAnnotation
        }

        mapView.removeAnnotations(oldAnnotations)

        let newAnnotations = stations.map {
            StationMapAnnotation(station: $0)
        }

        mapView.addAnnotations(newAnnotations)

        context.coordinator.stationIDs = newIDs
    }

    // MARK: - Initial Region

    private var initialRegion: MKCoordinateRegion {

        guard !stations.isEmpty else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(
                    latitude: 48.2082,
                    longitude: 16.3738
                ),
                span: MKCoordinateSpan(
                    latitudeDelta: 0.5,
                    longitudeDelta: 0.5
                )
            )
        }

        let latitudes = stations.map { $0.coordinate.latitude }
        let longitudes = stations.map { $0.coordinate.longitude }

        let minLatitude = latitudes.min() ?? 48.2082
        let maxLatitude = latitudes.max() ?? 48.2082
        let minLongitude = longitudes.min() ?? 16.3738
        let maxLongitude = longitudes.max() ?? 16.3738

        let center = CLLocationCoordinate2D(
            latitude: (minLatitude + maxLatitude) / 2,
            longitude: (minLongitude + maxLongitude) / 2
        )

        return MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(
                latitudeDelta: max((maxLatitude - minLatitude) * 1.2, 0.1),
                longitudeDelta: max((maxLongitude - minLongitude) * 1.2, 0.1)
            )
        )
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, MKMapViewDelegate {

        var parent: ClusteredChargingMap
        var stationIDs: Set<Int> = []

        init(_ parent: ClusteredChargingMap) {
            self.parent = parent
        }

        func mapView(
            _ mapView: MKMapView,
            viewFor annotation: MKAnnotation
        ) -> MKAnnotationView? {

            if annotation is MKUserLocation {
                return nil
            }

            if let cluster = annotation as? MKClusterAnnotation {

                let view = mapView.dequeueReusableAnnotationView(
                    withIdentifier: "Cluster",
                    for: annotation
                ) as! MKMarkerAnnotationView

                view.markerTintColor = .systemGreen
                view.glyphText = "\(cluster.memberAnnotations.count)"
                view.glyphImage = nil
                view.displayPriority = .required
                view.canShowCallout = false

                return view
            }

            guard annotation is StationMapAnnotation else {
                return nil
            }

            let view = mapView.dequeueReusableAnnotationView(
                withIdentifier: "Station",
                for: annotation
            ) as! MKMarkerAnnotationView

            view.markerTintColor = .systemGreen
            view.glyphImage = UIImage(systemName: "bolt.fill")
            view.clusteringIdentifier = "chargingStations"
            view.displayPriority = .defaultLow
            view.canShowCallout = false

            return view
        }

        func mapView(
            _ mapView: MKMapView,
            didSelect view: MKAnnotationView
        ) {

            if let cluster = view.annotation as? MKClusterAnnotation {

                let currentSpan = mapView.region.span

                let zoomedSpan = MKCoordinateSpan(
                    latitudeDelta: max(currentSpan.latitudeDelta / 2, 0.005),
                    longitudeDelta: max(currentSpan.longitudeDelta / 2, 0.005)
                )

                let region = MKCoordinateRegion(
                    center: cluster.coordinate,
                    span: zoomedSpan
                )

                mapView.setRegion(region, animated: true)

                return
            }

            if let stationAnnotation = view.annotation as? StationMapAnnotation {
                parent.selectedStation = stationAnnotation.station
            }
        }
    }
}

// MARK: - Station Annotation

private final class StationMapAnnotation: NSObject, MKAnnotation {

    let station: ChargingFeature

    var coordinate: CLLocationCoordinate2D {
        station.coordinate
    }

    var title: String? {
        station.address
    }

    init(station: ChargingFeature) {
        self.station = station
        super.init()
    }
}


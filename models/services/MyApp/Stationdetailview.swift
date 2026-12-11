
import SwiftUI
import MapKit

struct StationDetailView: View {

    let station: ChargingFeature

    private var stationCoordinate: CLLocationCoordinate2D {
        station.coordinate
    }

    private var mapRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: stationCoordinate,
            span: MKCoordinateSpan(
                latitudeDelta: 0.008,
                longitudeDelta: 0.008
            )
        )
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                // MARK: - Station Information

                GroupBox("Charging Station") {

                    VStack(alignment: .leading, spacing: 14) {

                        detailRow(
                            title: "Address",
                            value: station.address
                        )

                        detailRow(
                            title: "Operator",
                            value: station.operatorName
                        )

                        detailRow(
                            title: "Charging ID",
                            value: station.chargingID
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // MARK: - Location Information

                GroupBox("Location") {

                    VStack(alignment: .leading, spacing: 14) {

                        detailRow(
                            title: "Latitude",
                            value: String(
                                format: "%.6f",
                                stationCoordinate.latitude
                            )
                        )

                        detailRow(
                            title: "Longitude",
                            value: String(
                                format: "%.6f",
                                stationCoordinate.longitude
                            )
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // MARK: - Map

                GroupBox("Station Location on Map") {

                    Map(
                        initialPosition: .region(mapRegion)
                    ) {

                        Marker(
                            station.address,
                            coordinate: stationCoordinate
                        )
                        .tint(.green)
                    }
                    .frame(height: 280)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }

                // MARK: - Directions

                Button {

                    let mapItem = MKMapItem(
                        placemark: MKPlacemark(
                            coordinate: stationCoordinate
                        )
                    )

                    mapItem.name = station.address

                    mapItem.openInMaps(
                        launchOptions: [
                            MKLaunchOptionsDirectionsModeKey:
                                MKLaunchOptionsDirectionsModeDriving
                        ]
                    )

                } label: {

                    Label(
                        "Open in Apple Maps",
                        systemImage: "map.fill"
                    )
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .navigationTitle("Station Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Detail Row

    private func detailRow(
        title: String,
        value: String
    ) -> some View {

        HStack(alignment: .top) {

            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
    }
}


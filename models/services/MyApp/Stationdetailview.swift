

import SwiftUI
import MapKit

struct StationDetailView: View {

    let station: ChargingFeature

    @Environment(\.openURL) private var openURL

    // MARK: - Station Coordinate

    private var stationCoordinate: CLLocationCoordinate2D {
        station.coordinate
    }

    // MARK: - Map Region

    private var mapRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: stationCoordinate,
            span: MKCoordinateSpan(
                latitudeDelta: 0.008,
                longitudeDelta: 0.008
            )
        )
    }

    // MARK: - Main View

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

                // MARK: - Coordinates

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

                // MARK: - Custom Map Annotation

                GroupBox("Station Location on Map") {

                    Map(initialPosition: .region(mapRegion)) {

                        Annotation(
                            station.address,
                            coordinate: stationCoordinate,
                            anchor: .bottom
                        ) {

                            VStack(spacing: 0) {

                                VStack(alignment: .leading, spacing: 6) {

                                    Label(
                                        station.address,
                                        systemImage: "bolt .plug.fill"
                                    )
                                    .font(.headline)
                                    .foregroundStyle(.primary)

                                    Text(station.operatorName)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)

                                    Text("ID: \(station.chargingID)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(12)
                                .background(.white)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 12)
                                )
                                .shadow(
                                    color: .black.opacity(0.2),
                                    radius: 5,
                                    y: 3
                                )

                                Image(systemName: "triangle.fill")
                                    .font(.system(size: 12))
                                    .rotationEffect(.degrees(180))
                                    .foregroundStyle(.white)
                                    .offset(y: -2)
                            }
                        }
                    }
                    .mapStyle(.standard)
                    .frame(height: 320)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }

                // MARK: - Directions

                Button {

                    let latitude = stationCoordinate.latitude
                    let longitude = stationCoordinate.longitude

                    if let url = URL(
                        string: "https://maps.apple.com/?daddr=\(latitude),\(longitude)&dirflg=d"
                    ) {
                        openURL(url)
                    }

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

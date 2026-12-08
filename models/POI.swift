import Foundation
import CoreLocation

struct GeoJSONResponse: Decodable {
    let type: String
    let features: [ChargingFeature]
}

struct ChargingFeature: Decodable, Identifiable {
    let id: Int
    let geometry: Geometry
    let properties: POIProperties

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: geometry.coordinates[1],
            longitude: geometry.coordinates[0]
        )
    }

    var address: String {
        properties.adresse ?? "Unknown address"
    }

    var operatorName: String {
        properties.betreiber ?? "Unknown operator"
    }

    var chargingID: String {
        properties.ladepunkt ?? "Unknown ID"
    }
}

struct Geometry: Decodable {
    let type: String
    let coordinates: [Double]
}

struct POIProperties: Decodable {
    let adresse: String?
    let betreiber: String?
    let ladepunkt: String?
}

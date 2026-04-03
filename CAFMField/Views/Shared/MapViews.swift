


import SwiftUI
import MapKit

let sriLankaRegion = MKCoordinateRegion(
    center: CLLocationCoordinate2D(latitude: 7.8731, longitude: 80.7718),
    latitudinalMeters: 300_000,
    longitudinalMeters: 300_000
)

func regionFor(_ coordinate: CLLocationCoordinate2D, span: Double = 0.005) -> MKCoordinateRegion {
    MKCoordinateRegion(
        center: coordinate,
        span: MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span)
    )
}

struct AssetMapView: View {
    let coordinate: CLLocationCoordinate2D
    let polygonCoords: [CLLocationCoordinate2D]?
    let title: String

    @State private var camera: MapCameraPosition

    init(coordinate: CLLocationCoordinate2D, polygonCoords: [CLLocationCoordinate2D]? = nil, title: String) {
        self.coordinate = coordinate
        self.polygonCoords = polygonCoords
        self.title = title
        _camera = State(initialValue: .region(regionFor(coordinate)))
    }

    var body: some View {
        Map(position: $camera) {
            Annotation(title, coordinate: coordinate) {
                Image(systemName: "mappin.circle.fill")
                    .font(.title)
                    .foregroundStyle(.red)
            }
            if let coords = polygonCoords, coords.count >= 3 {
                MapPolygon(coordinates: coords)
                    .foregroundStyle(.blue.opacity(0.2))
                    .stroke(.blue, lineWidth: 2)
            }
        }
        .mapControls {
            MapCompass()
            MapScaleView()
        }
    }
}

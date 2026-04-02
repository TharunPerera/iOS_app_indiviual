
import SwiftUI
import MapKit

// MARK: - Simple Asset Map (display pin + polygon)
struct AssetMapView: View {
    let coordinate: CLLocationCoordinate2D
    let polygonCoords: [CLLocationCoordinate2D]?
    let title: String

    @State private var camera: MapCameraPosition

    init(coordinate: CLLocationCoordinate2D, polygonCoords: [CLLocationCoordinate2D]? = nil, title: String) {
        self.coordinate = coordinate
        self.polygonCoords = polygonCoords
        self.title = title
        _camera = State(initialValue: .region(MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
        )))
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
            MapUserLocationButton()
            MapCompass()
            MapScaleView()
        }
    }
}

// MARK: - Polygon Drawing Map (Supervisor draws boundary)
struct PolygonDrawingMapView: View {
    let assetCoordinate: CLLocationCoordinate2D
    @Binding var polygonPoints: [CLLocationCoordinate2D]
    let onSave: ([CLLocationCoordinate2D]) -> Void

    @State private var camera: MapCameraPosition
    @State private var tapLocation: CLLocationCoordinate2D?

    init(assetCoordinate: CLLocationCoordinate2D, polygonPoints: Binding<[CLLocationCoordinate2D]>, onSave: @escaping ([CLLocationCoordinate2D]) -> Void) {
        self.assetCoordinate = assetCoordinate
        self._polygonPoints = polygonPoints
        self.onSave = onSave
        _camera = State(initialValue: .region(MKCoordinateRegion(
            center: assetCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.003, longitudeDelta: 0.003)
        )))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Map
            Map(position: $camera, interactionModes: .all) {
                Annotation("Asset", coordinate: assetCoordinate) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.title)
                        .foregroundStyle(.red)
                }
                // Draw polygon points
                ForEach(Array(polygonPoints.enumerated()), id: \.offset) { idx, coord in
                    Annotation("P\(idx+1)", coordinate: coord) {
                        Circle()
                            .fill(.blue)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                }
                if polygonPoints.count >= 3 {
                    MapPolygon(coordinates: polygonPoints)
                        .foregroundStyle(.blue.opacity(0.15))
                        .stroke(.blue, lineWidth: 2)
                }
            }
            .onTapGesture { position in
                // Note: MapKit in SwiftUI doesn't directly give coordinates from tap.
                // We use the MapReader approach below as a workaround.
            }
            .overlay(alignment: .top) {
                Text("Tap 'Add Point' then adjust coordinates below")
                    .font(.caption)
                    .padding(8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, 8)
            }

            // Controls
            VStack(spacing: 12) {
                Text("\(polygonPoints.count) boundary points")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // Quick add: offset from asset location
                HStack(spacing: 12) {
                    Button {
                        addPointAtOffset(latOff: 0.001, lngOff: -0.001)
                    } label: {
                        Label("Add point", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)

                    Button(role: .destructive) {
                        if !polygonPoints.isEmpty { polygonPoints.removeLast() }
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(.bordered)
                    .disabled(polygonPoints.isEmpty)

                    Button(role: .destructive) {
                        polygonPoints.removeAll()
                    } label: {
                        Label("Clear", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                    .disabled(polygonPoints.isEmpty)
                }

                // Preset boundary shapes
                HStack(spacing: 12) {
                    Button("Square boundary") {
                        let d = 0.0008
                        polygonPoints = [
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude - d),
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude + d),
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude + d),
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude - d),
                        ]
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button("Wide boundary") {
                        let d = 0.0015
                        polygonPoints = [
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude - d * 1.5),
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude + d * 1.5),
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude + d * 1.5),
                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude - d * 1.5),
                        ]
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }

                Button {
                    guard polygonPoints.count >= 3 else { return }
                    onSave(polygonPoints)
                } label: {
                    Text("Save boundary")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(polygonPoints.count < 3)
            }
            .padding()
            .background(.regularMaterial)
        }
    }

    private func addPointAtOffset(latOff: Double, lngOff: Double) {
        let angle = Double(polygonPoints.count) * (2 * .pi / 6)
        let r = 0.0008
        let pt = CLLocationCoordinate2D(
            latitude: assetCoordinate.latitude + r * cos(angle),
            longitude: assetCoordinate.longitude + r * sin(angle)
        )
        polygonPoints.append(pt)
    }
}

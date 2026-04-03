//
//import SwiftUI
//import MapKit
//
//// MARK: - Simple Asset Map (display pin + polygon)
//struct AssetMapView: View {
//    let coordinate: CLLocationCoordinate2D
//    let polygonCoords: [CLLocationCoordinate2D]?
//    let title: String
//
//    @State private var camera: MapCameraPosition
//
//    init(coordinate: CLLocationCoordinate2D, polygonCoords: [CLLocationCoordinate2D]? = nil, title: String) {
//        self.coordinate = coordinate
//        self.polygonCoords = polygonCoords
//        self.title = title
//        _camera = State(initialValue: .region(MKCoordinateRegion(
//            center: coordinate,
//            span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
//        )))
//    }
//
//    var body: some View {
//        Map(position: $camera) {
//            Annotation(title, coordinate: coordinate) {
//                Image(systemName: "mappin.circle.fill")
//                    .font(.title)
//                    .foregroundStyle(.red)
//            }
//            if let coords = polygonCoords, coords.count >= 3 {
//                MapPolygon(coordinates: coords)
//                    .foregroundStyle(.blue.opacity(0.2))
//                    .stroke(.blue, lineWidth: 2)
//            }
//        }
//        .mapControls {
//            MapUserLocationButton()
//            MapCompass()
//            MapScaleView()
//        }
//    }
//}
//
//// MARK: - Polygon Drawing Map (Supervisor draws boundary)
//struct PolygonDrawingMapView: View {
//    let assetCoordinate: CLLocationCoordinate2D
//    @Binding var polygonPoints: [CLLocationCoordinate2D]
//    let onSave: ([CLLocationCoordinate2D]) -> Void
//
//    @State private var camera: MapCameraPosition
//    @State private var tapLocation: CLLocationCoordinate2D?
//
//    init(assetCoordinate: CLLocationCoordinate2D, polygonPoints: Binding<[CLLocationCoordinate2D]>, onSave: @escaping ([CLLocationCoordinate2D]) -> Void) {
//        self.assetCoordinate = assetCoordinate
//        self._polygonPoints = polygonPoints
//        self.onSave = onSave
//        _camera = State(initialValue: .region(MKCoordinateRegion(
//            center: assetCoordinate,
//            span: MKCoordinateSpan(latitudeDelta: 0.003, longitudeDelta: 0.003)
//        )))
//    }
//
//    var body: some View {
//        VStack(spacing: 0) {
//            // Map
//            Map(position: $camera, interactionModes: .all) {
//                Annotation("Asset", coordinate: assetCoordinate) {
//                    Image(systemName: "mappin.circle.fill")
//                        .font(.title)
//                        .foregroundStyle(.red)
//                }
//                // Draw polygon points
//                ForEach(Array(polygonPoints.enumerated()), id: \.offset) { idx, coord in
//                    Annotation("P\(idx+1)", coordinate: coord) {
//                        Circle()
//                            .fill(.blue)
//                            .frame(width: 14, height: 14)
//                            .overlay(Circle().stroke(.white, lineWidth: 2))
//                    }
//                }
//                if polygonPoints.count >= 3 {
//                    MapPolygon(coordinates: polygonPoints)
//                        .foregroundStyle(.blue.opacity(0.15))
//                        .stroke(.blue, lineWidth: 2)
//                }
//            }
//            .onTapGesture { position in
//                // Note: MapKit in SwiftUI doesn't directly give coordinates from tap.
//                // We use the MapReader approach below as a workaround.
//            }
//            .overlay(alignment: .top) {
//                Text("Tap 'Add Point' then adjust coordinates below")
//                    .font(.caption)
//                    .padding(8)
//                    .background(.ultraThinMaterial, in: Capsule())
//                    .padding(.top, 8)
//            }
//
//            // Controls
//            VStack(spacing: 12) {
//                Text("\(polygonPoints.count) boundary points")
//                    .font(.subheadline)
//                    .foregroundStyle(.secondary)
//
//                // Quick add: offset from asset location
//                HStack(spacing: 12) {
//                    Button {
//                        addPointAtOffset(latOff: 0.001, lngOff: -0.001)
//                    } label: {
//                        Label("Add point", systemImage: "plus.circle.fill")
//                    }
//                    .buttonStyle(.borderedProminent)
//
//                    Button(role: .destructive) {
//                        if !polygonPoints.isEmpty { polygonPoints.removeLast() }
//                    } label: {
//                        Label("Undo", systemImage: "arrow.uturn.backward")
//                    }
//                    .buttonStyle(.bordered)
//                    .disabled(polygonPoints.isEmpty)
//
//                    Button(role: .destructive) {
//                        polygonPoints.removeAll()
//                    } label: {
//                        Label("Clear", systemImage: "trash")
//                    }
//                    .buttonStyle(.bordered)
//                    .disabled(polygonPoints.isEmpty)
//                }
//
//                // Preset boundary shapes
//                HStack(spacing: 12) {
//                    Button("Square boundary") {
//                        let d = 0.0008
//                        polygonPoints = [
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude - d),
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude + d),
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude + d),
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude - d),
//                        ]
//                    }
//                    .buttonStyle(.bordered)
//                    .controlSize(.small)
//
//                    Button("Wide boundary") {
//                        let d = 0.0015
//                        polygonPoints = [
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude - d * 1.5),
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude + d * 1.5),
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude + d * 1.5),
//                            CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude - d * 1.5),
//                        ]
//                    }
//                    .buttonStyle(.bordered)
//                    .controlSize(.small)
//                }
//
//                Button {
//                    guard polygonPoints.count >= 3 else { return }
//                    onSave(polygonPoints)
//                } label: {
//                    Text("Save boundary")
//                        .font(.headline)
//                        .frame(maxWidth: .infinity)
//                }
//                .buttonStyle(.borderedProminent)
//                .disabled(polygonPoints.count < 3)
//            }
//            .padding()
//            .background(.regularMaterial)
//        }
//    }
//
//    private func addPointAtOffset(latOff: Double, lngOff: Double) {
//        let angle = Double(polygonPoints.count) * (2 * .pi / 6)
//        let r = 0.0008
//        let pt = CLLocationCoordinate2D(
//            latitude: assetCoordinate.latitude + r * cos(angle),
//            longitude: assetCoordinate.longitude + r * sin(angle)
//        )
//        polygonPoints.append(pt)
//    }
//}


import SwiftUI
import MapKit

// ═══════════════════════════════════════════════════════════════
// Sri Lanka default region - used everywhere maps appear
// ═══════════════════════════════════════════════════════════════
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

// ═══════════════════════════════════════════════════════════════
// MARK: - Simple Asset Map (display pin + polygon) - SwiftUI native
// ═══════════════════════════════════════════════════════════════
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

// ═══════════════════════════════════════════════════════════════
// MARK: - UIKit MapView for polygon drawing (tap to add points)
// This uses UIViewRepresentable because SwiftUI Map doesn't
// support tap-to-get-coordinate. The previous project's approach
// of using UITapGestureRecognizer on MKMapView is the only way.
// ═══════════════════════════════════════════════════════════════

// Custom Annotations
class AssetPinAnnotation: NSObject, MKAnnotation {
    dynamic var coordinate: CLLocationCoordinate2D
    var title: String?
    init(coordinate: CLLocationCoordinate2D, title: String = "Asset") {
        self.coordinate = coordinate
        self.title = title
    }
}

class PolygonPointAnnotation: NSObject, MKAnnotation {
    dynamic var coordinate: CLLocationCoordinate2D
    var title: String?
    init(coordinate: CLLocationCoordinate2D, index: Int) {
        self.coordinate = coordinate
        self.title = "#\(index + 1)"
    }
}

// UIKit MapView wrapper with tap-to-draw support
struct DrawableMapView: UIViewRepresentable {
    var assetLocation: CLLocationCoordinate2D
    var polygonPoints: [CLLocationCoordinate2D]
    var savedBoundaries: [SavedBoundary]
    var isDrawing: Bool
    var onTap: (CLLocationCoordinate2D) -> Void

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = false
        mapView.mapType = .standard

        // Default to Sri Lanka
        mapView.setRegion(sriLankaRegion, animated: false)

        // Tap gesture for polygon drawing
        let tap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )
        tap.numberOfTapsRequired = 1
        mapView.addGestureRecognizer(tap)

        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        // CRITICAL: update coordinator's parent so isDrawing/onTap are current
        context.coordinator.parent = self

        // Clear and re-add annotations
        mapView.removeAnnotations(mapView.annotations.filter { !($0 is MKUserLocation) })

        // Asset pin
        let assetPin = AssetPinAnnotation(coordinate: assetLocation, title: "Asset")
        mapView.addAnnotation(assetPin)

        // Polygon point pins
        for (i, pt) in polygonPoints.enumerated() {
            mapView.addAnnotation(PolygonPointAnnotation(coordinate: pt, index: i))
        }

        // Zoom to asset on first load
        if !context.coordinator.didCentre {
            mapView.setRegion(regionFor(assetLocation, span: 0.003), animated: true)
            context.coordinator.didCentre = true
        }

        // Clear and re-add overlays
        mapView.removeOverlays(mapView.overlays)

        // Drawing-in-progress preview (dashed orange line)
        if polygonPoints.count >= 2 {
            var pts = polygonPoints
            if pts.count >= 3 { pts.append(pts[0]) } // close the shape
            let polyline = MKPolyline(coordinates: pts, count: pts.count)
            mapView.addOverlay(polyline, level: .aboveRoads)
        }

        // Saved polygon boundaries (filled blue)
        for boundary in savedBoundaries {
            if boundary.type == .polygon, var coords = boundary.coordinates {
                let polygon = MKPolygon(coordinates: &coords, count: coords.count)
                mapView.addOverlay(polygon, level: .aboveRoads)
            } else if boundary.type == .circle, let center = boundary.center, let radius = boundary.radius {
                let circle = MKCircle(center: center, radius: radius)
                mapView.addOverlay(circle, level: .aboveRoads)
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: DrawableMapView
        var didCentre = false

        init(_ parent: DrawableMapView) { self.parent = parent }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard parent.isDrawing, let mapView = gesture.view as? MKMapView else {
                print("[MAP] Tap ignored - isDrawing=\(parent.isDrawing)")
                return
            }
            let point = gesture.location(in: mapView)
            let coord = mapView.convert(point, toCoordinateFrom: mapView)
            print("[MAP] Tap at: \(coord.latitude), \(coord.longitude)")
            parent.onTap(coord)
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemOrange
                renderer.lineWidth = 2.5
                renderer.lineDashPattern = [6, 4]
                return renderer
            }
            if let polygon = overlay as? MKPolygon {
                let renderer = MKPolygonRenderer(polygon: polygon)
                renderer.fillColor = UIColor.systemBlue.withAlphaComponent(0.15)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 2.5
                return renderer
            }
            if let circle = overlay as? MKCircle {
                let renderer = MKCircleRenderer(circle: circle)
                renderer.fillColor = UIColor.systemGreen.withAlphaComponent(0.15)
                renderer.strokeColor = .systemGreen
                renderer.lineWidth = 2.5
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }

            if let asset = annotation as? AssetPinAnnotation {
                let v = MKMarkerAnnotationView(annotation: asset, reuseIdentifier: "asset")
                v.markerTintColor = .systemRed
                v.glyphImage = UIImage(systemName: "mappin.circle.fill")
                v.titleVisibility = .visible
                return v
            }

            if let pt = annotation as? PolygonPointAnnotation {
                let v = MKMarkerAnnotationView(annotation: pt, reuseIdentifier: "polyPt")
                v.markerTintColor = .systemOrange
                v.glyphText = pt.title
                v.displayPriority = .defaultHigh
                return v
            }
            return nil
        }
    }
}

// MARK: - Boundary model for the map
enum BoundaryShapeType {
    case polygon, circle
}

struct SavedBoundary {
    var type: BoundaryShapeType
    var coordinates: [CLLocationCoordinate2D]? // for polygon
    var center: CLLocationCoordinate2D? // for circle
    var radius: Double? // for circle
}

// ═══════════════════════════════════════════════════════════════
// MARK: - Polygon Drawing View (Full screen for Supervisor)
// ═══════════════════════════════════════════════════════════════
struct PolygonDrawingMapView: View {
    let assetCoordinate: CLLocationCoordinate2D
    @Binding var polygonPoints: [CLLocationCoordinate2D]
    let existingBoundary: [CLLocationCoordinate2D]?
    let onSave: ([CLLocationCoordinate2D]) -> Void

    @State private var isDrawing = false
    @State private var showCircleSheet = false
    @State private var circleRadius: Double = 200
    @State private var statusMessage = "Tap 'Draw polygon' to start drawing boundary points."

    var savedBoundaries: [SavedBoundary] {
        var list: [SavedBoundary] = []
        if let coords = existingBoundary, coords.count >= 3, !isDrawing {
            list.append(SavedBoundary(type: .polygon, coordinates: coords))
        }
        return list
    }

    var body: some View {
        VStack(spacing: 0) {
            // Map
            DrawableMapView(
                assetLocation: assetCoordinate,
                polygonPoints: polygonPoints,
                savedBoundaries: savedBoundaries,
                isDrawing: isDrawing,
                onTap: { coord in
                    guard isDrawing else { return }
                    polygonPoints.append(coord)
                    statusMessage = "\(polygonPoints.count) point(s) added. Tap map for more, then 'Finish'."
                    print("[DRAW] Point #\(polygonPoints.count): \(coord.latitude), \(coord.longitude)")
                }
            )
            .ignoresSafeArea(edges: .top)

            // Status bar
            HStack(spacing: 8) {
                Image(systemName: isDrawing ? "pencil.circle.fill" : "info.circle.fill")
                    .foregroundColor(isDrawing ? .orange : .blue)
                Text(statusMessage)
                    .font(.caption)
                Spacer()
                if !polygonPoints.isEmpty {
                    Text("\(polygonPoints.count) pts")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.regularMaterial)

            Divider()

            // Controls
            if isDrawing {
                // Drawing mode controls
                HStack(spacing: 12) {
                    Button {
                        polygonPoints = []
                        isDrawing = false
                        statusMessage = "Drawing cancelled."
                    } label: {
                        Label("Cancel", systemImage: "xmark.circle")
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.red.opacity(0.1))
                            .foregroundColor(.red)
                            .cornerRadius(10)
                    }

                    Button {
                        if !polygonPoints.isEmpty { polygonPoints.removeLast() }
                        statusMessage = "\(polygonPoints.count) point(s). Tap to add more."
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.orange.opacity(0.1))
                            .foregroundColor(.orange)
                            .cornerRadius(10)
                    }
                    .disabled(polygonPoints.isEmpty)

                    Button {
                        guard polygonPoints.count >= 3 else {
                            statusMessage = "Need at least 3 points!"
                            return
                        }
                        isDrawing = false
                        statusMessage = "Polygon ready with \(polygonPoints.count) points. Tap 'Save boundary'."
                    } label: {
                        Label("Finish (\(polygonPoints.count))", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(polygonPoints.count >= 3 ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                            .foregroundColor(polygonPoints.count >= 3 ? .blue : .gray)
                            .cornerRadius(10)
                    }
                    .disabled(polygonPoints.count < 3)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.regularMaterial)
            } else {
                // Normal mode controls
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Button {
                            polygonPoints = []
                            isDrawing = true
                            statusMessage = "Tap on the map to add boundary points."
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "pentagon").font(.title3)
                                Text("Draw\npolygon").font(.caption2).multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(10)
                        }

                        Button {
                            // Generate quick square boundary
                            let d = 0.0008
                            polygonPoints = [
                                CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude - d),
                                CLLocationCoordinate2D(latitude: assetCoordinate.latitude + d, longitude: assetCoordinate.longitude + d),
                                CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude + d),
                                CLLocationCoordinate2D(latitude: assetCoordinate.latitude - d, longitude: assetCoordinate.longitude - d),
                            ]
                            statusMessage = "Square boundary generated. Tap 'Save boundary'."
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "square").font(.title3)
                                Text("Quick\nsquare").font(.caption2).multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.green.opacity(0.1))
                            .foregroundColor(.green)
                            .cornerRadius(10)
                        }

                        Button {
                            polygonPoints = []
                            statusMessage = "Cleared all points."
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: "trash").font(.title3)
                                Text("Clear\nall").font(.caption2).multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.red.opacity(0.1))
                            .foregroundColor(.red)
                            .cornerRadius(10)
                        }
                        .disabled(polygonPoints.isEmpty)
                    }

                    // Save button
                    Button {
                        guard polygonPoints.count >= 3 else {
                            statusMessage = "Need at least 3 points to save."
                            return
                        }
                        onSave(polygonPoints)
                    } label: {
                        Text("Save boundary (\(polygonPoints.count) points)")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(polygonPoints.count < 3)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.regularMaterial)
            }
        }
    }
}

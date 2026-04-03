//
//  PolygonDrawingMapView.swift
//  CAFMField
//
//  Created by COBSC242-046 on 2026-04-03.
//

import SwiftUI
import MapKit

// MARK: - Polygon Point Annotation
class PolygonPointAnnotation: NSObject, MKAnnotation {
    dynamic var coordinate: CLLocationCoordinate2D
    var title: String?
    var index: Int
    
    init(coordinate: CLLocationCoordinate2D, index: Int) {
        self.coordinate = coordinate
        self.index = index
        self.title = "#\(index + 1)"
        super.init()
    }
}

// MARK: - Asset Pin Annotation
class AssetPinAnnotation: NSObject, MKAnnotation {
    dynamic var coordinate: CLLocationCoordinate2D
    var title: String?
    
    init(coordinate: CLLocationCoordinate2D, title: String = "Asset") {
        self.coordinate = coordinate
        self.title = title
        super.init()
    }
}

// MARK: - Drawable Map View
struct DrawableMapView: UIViewRepresentable {
    let assetLocation: CLLocationCoordinate2D
    var polygonPoints: [CLLocationCoordinate2D]
    var savedPolygons: [[CLLocationCoordinate2D]]
    var savedCircles: [(center: CLLocationCoordinate2D, radius: Double)]
    var isDrawing: Bool
    var onTap: (CLLocationCoordinate2D) -> Void
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = true
        mapView.mapType = .standard
        
        let sriLankaRegion = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 7.8731, longitude: 80.7718),
            latitudinalMeters: 500_000,
            longitudinalMeters: 500_000
        )
        mapView.setRegion(sriLankaRegion, animated: false)
        
        let tap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )
        mapView.addGestureRecognizer(tap)
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        context.coordinator.parent = self
        
        let nonUserAnnotations = mapView.annotations.filter { !($0 is MKUserLocation) }
        mapView.removeAnnotations(nonUserAnnotations)
        
        let assetPin = AssetPinAnnotation(coordinate: assetLocation, title: "Asset Location")
        mapView.addAnnotation(assetPin)
        
        for (i, pt) in polygonPoints.enumerated() {
            mapView.addAnnotation(PolygonPointAnnotation(coordinate: pt, index: i))
        }
        
        if !context.coordinator.didCenter {
            let region = MKCoordinateRegion(
                center: assetLocation,
                latitudinalMeters: 200,
                longitudinalMeters: 200
            )
            mapView.setRegion(region, animated: true)
            context.coordinator.didCenter = true
        }
        
        mapView.removeOverlays(mapView.overlays)
        
        if polygonPoints.count >= 2 {
            var pts = polygonPoints
            if polygonPoints.count >= 3 {
                pts.append(polygonPoints[0])
            }
            let polyline = MKPolyline(coordinates: pts, count: pts.count)
            mapView.addOverlay(polyline, level: .aboveRoads)
        }
        
        for polygon in savedPolygons {
            var pts = polygon
            let polygonOverlay = MKPolygon(coordinates: &pts, count: pts.count)
            mapView.addOverlay(polygonOverlay, level: .aboveRoads)
        }
        
        for circle in savedCircles {
            let circleOverlay = MKCircle(center: circle.center, radius: circle.radius)
            mapView.addOverlay(circleOverlay, level: .aboveRoads)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: DrawableMapView
        var didCenter = false
        
        init(_ parent: DrawableMapView) {
            self.parent = parent
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard parent.isDrawing,
                  let mapView = gesture.view as? MKMapView else { return }
            
            let point = gesture.location(in: mapView)
            let coordinate = mapView.convert(point, toCoordinateFrom: mapView)
            parent.onTap(coordinate)
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemOrange
                renderer.lineWidth = 3
                renderer.lineDashPattern = [6, 4]
                return renderer
            }
            
            if let polygon = overlay as? MKPolygon {
                let renderer = MKPolygonRenderer(polygon: polygon)
                renderer.fillColor = UIColor.systemBlue.withAlphaComponent(0.2)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 2.5
                return renderer
            }
            
            if let circle = overlay as? MKCircle {
                let renderer = MKCircleRenderer(circle: circle)
                renderer.fillColor = UIColor.systemGreen.withAlphaComponent(0.2)
                renderer.strokeColor = .systemGreen
                renderer.lineWidth = 2.5
                return renderer
            }
            
            return MKOverlayRenderer(overlay: overlay)
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }
            
            if let assetPin = annotation as? AssetPinAnnotation {
                let view = MKMarkerAnnotationView(annotation: assetPin, reuseIdentifier: "asset")
                view.markerTintColor = .systemRed
                view.glyphImage = UIImage(systemName: "mappin.circle.fill")
                view.canShowCallout = true
                return view
            }
            
            if let polyPt = annotation as? PolygonPointAnnotation {
                let view = MKMarkerAnnotationView(annotation: polyPt, reuseIdentifier: "polyPt")
                view.markerTintColor = .systemOrange
                view.glyphText = polyPt.title
                view.displayPriority = .defaultHigh
                return view
            }
            
            return nil
        }
    }
}

// MARK: - Circle Boundary Sheet
struct CircleBoundarySheetView: View {
    let assetCoordinate: CLLocationCoordinate2D
    @Binding var radius: Double
    let onSave: (CLLocationCoordinate2D, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Set Radius") {
                    HStack {
                        Text("Distance")
                        Spacer()
                        Text("\(Int(radius)) m")
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                    
                    Slider(value: $radius, in: 50...10000, step: 50)
                        .accentColor(.green)
                    
                    HStack {
                        Text("Or type meters:")
                        Spacer()
                        TextField("Meters", value: $radius, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("m").foregroundColor(.secondary)
                    }
                }
                
                Section("Preview") {
                    Label("Centered on asset location", systemImage: "mappin.circle.fill")
                        .foregroundColor(.green)
                    Text(String(format: "%.4f, %.4f", assetCoordinate.latitude, assetCoordinate.longitude))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section {
                    Button(action: {
                        onSave(assetCoordinate, radius)
                        dismiss()
                    }) {
                        Label("Create Circle Boundary", systemImage: "circle.badge.plus")
                            .frame(maxWidth: .infinity)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.green)
                }
            }
            .navigationTitle("Circle Boundary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Polygon Drawing View
struct PolygonDrawingMapView: View {
    let assetCoordinate: CLLocationCoordinate2D
    @Binding var polygonPoints: [CLLocationCoordinate2D]
    let existingBoundary: [CLLocationCoordinate2D]?
    let onSave: ([CLLocationCoordinate2D]) -> Void
    
    @State private var isDrawing = false
    @State private var showCircleSheet = false
    @State private var circleRadius: Double = 200
    @State private var statusMessage = "Tap 'Draw polygon' to start drawing boundary points."
    @State private var savedPolygons: [[CLLocationCoordinate2D]] = []
    @State private var savedCircles: [(center: CLLocationCoordinate2D, radius: Double)] = []
    
    var body: some View {
        VStack(spacing: 0) {
            DrawableMapView(
                assetLocation: assetCoordinate,
                polygonPoints: polygonPoints,
                savedPolygons: savedPolygons,
                savedCircles: savedCircles,
                isDrawing: isDrawing,
                onTap: { coord in
                    guard isDrawing else { return }
                    polygonPoints.append(coord)
                    statusMessage = "\(polygonPoints.count) point(s) added. Tap 'Finish' when done."
                }
            )
            .ignoresSafeArea(edges: .top)
            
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
            
            if isDrawing {
                drawingControls
            } else {
                normalControls
            }
        }
        .onAppear {
            if let existing = existingBoundary, !existing.isEmpty {
                savedPolygons = [existing]
                statusMessage = "Existing boundary loaded. Tap 'Edit' to modify."
            }
        }
        .sheet(isPresented: $showCircleSheet) {
            CircleBoundarySheetView(
                assetCoordinate: assetCoordinate,
                radius: $circleRadius,
                onSave: { center, radius in
                    savedCircles = [(center: center, radius: radius)]
                    statusMessage = "Circle boundary (\(Int(radius))m) created. Tap 'Save boundary' to save."
                }
            )
        }
    }
    
    private var drawingControls: some View {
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
                if !polygonPoints.isEmpty {
                    polygonPoints.removeLast()
                }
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
                Label("Finish", systemImage: "checkmark.circle.fill")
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
    }
    
    private var normalControls: some View {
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
                    showCircleSheet = true
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "circle").font(.title3)
                        Text("Circle\nboundary").font(.caption2).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color.green.opacity(0.1))
                    .foregroundColor(.green)
                    .cornerRadius(10)
                }
                
                Button {
                    if !savedPolygons.isEmpty || !savedCircles.isEmpty {
                        savedPolygons = []
                        savedCircles = []
                        polygonPoints = []
                        statusMessage = "Cleared all boundaries."
                    } else {
                        polygonPoints = []
                        statusMessage = "Cleared all points."
                    }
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
            }
            
            Button {
                if !polygonPoints.isEmpty && polygonPoints.count >= 3 {
                    onSave(polygonPoints)
                } else if !savedPolygons.isEmpty {
                    onSave(savedPolygons[0])
                } else if !savedCircles.isEmpty {
                    let circlePolygon = approximateCircle(center: savedCircles[0].center, radius: savedCircles[0].radius, segments: 36)
                    onSave(circlePolygon)
                } else {
                    statusMessage = "Draw a polygon or create a circle boundary first."
                }
            } label: {
                Text("Save boundary")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(polygonPoints.isEmpty && savedPolygons.isEmpty && savedCircles.isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }
    
    private func approximateCircle(center: CLLocationCoordinate2D, radius: Double, segments: Int) -> [CLLocationCoordinate2D] {
        let radiusInDegrees = radius / 111320.0
        return (0..<segments).map { i in
            let angle = 2.0 * .pi * Double(i) / Double(segments)
            return CLLocationCoordinate2D(
                latitude: center.latitude + radiusInDegrees * cos(angle),
                longitude: center.longitude + radiusInDegrees * sin(angle)
            )
        }
    }
}

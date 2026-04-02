
import Foundation
import CoreLocation

/// Geofence utility functions for boundary checking.
/// Uses the ray-casting algorithm to determine if a GPS coordinate
/// falls within a polygon boundary drawn by the supervisor.
struct GeofenceHelper {

    /// Checks if a coordinate is inside a polygon defined by an array of coordinates.
    /// Uses the ray-casting (even-odd) algorithm.
    /// - Parameters:
    ///   - point: The GPS coordinate to check
    ///   - polygon: Array of coordinates forming the polygon boundary (minimum 3 points)
    /// - Returns: `true` if the point is inside the polygon
    static func isPointInside(
        _ point: CLLocationCoordinate2D,
        polygon: [CLLocationCoordinate2D]
    ) -> Bool {
        let n = polygon.count
        guard n >= 3 else { return false }

        var inside = false
        var j = n - 1

        for i in 0..<n {
            let yi = polygon[i].longitude
            let xi = polygon[i].latitude
            let yj = polygon[j].longitude
            let xj = polygon[j].latitude

            if ((yi > point.longitude) != (yj > point.longitude)) {
                let intersect = (xj - xi) * (point.longitude - yi) / (yj - yi) + xi
                if point.latitude < intersect {
                    inside.toggle()
                }
            }
            j = i
        }
        return inside
    }

    /// Calculates the center of a polygon
    static func center(of polygon: [CLLocationCoordinate2D]) -> CLLocationCoordinate2D {
        guard !polygon.isEmpty else {
            return CLLocationCoordinate2D(latitude: 0, longitude: 0)
        }
        let lat = polygon.reduce(0.0) { $0 + $1.latitude } / Double(polygon.count)
        let lng = polygon.reduce(0.0) { $0 + $1.longitude } / Double(polygon.count)
        return CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }

    /// Calculates approximate area of polygon in square meters
    static func area(of polygon: [CLLocationCoordinate2D]) -> Double {
        guard polygon.count >= 3 else { return 0 }
        var area = 0.0
        let n = polygon.count
        for i in 0..<n {
            let j = (i + 1) % n
            area += polygon[i].latitude * polygon[j].longitude
            area -= polygon[j].latitude * polygon[i].longitude
        }
        area = abs(area) / 2.0
        // Convert degrees² to approximate m² (rough for small areas)
        let metersPerDegree = 111_320.0
        return area * metersPerDegree * metersPerDegree
    }

    /// Generates a regular polygon (square, hexagon etc.) around a center point
    static func generateRegularPolygon(
        center: CLLocationCoordinate2D,
        radiusDegrees: Double = 0.001,
        sides: Int = 4
    ) -> [CLLocationCoordinate2D] {
        (0..<sides).map { i in
            let angle = 2.0 * .pi * Double(i) / Double(sides) - .pi / 4
            return CLLocationCoordinate2D(
                latitude: center.latitude + radiusDegrees * cos(angle),
                longitude: center.longitude + radiusDegrees * sin(angle)
            )
        }
    }

    /// Distance between two coordinates in meters
    static func distance(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        let loc1 = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let loc2 = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return loc1.distance(from: loc2)
    }
}

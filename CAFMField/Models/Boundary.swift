//
//  Boundary.swift
//  CAFMField
//
//  Created by COBSC242-046 on 2026-04-03.
//

import Foundation
import FirebaseFirestore
import CoreLocation

enum BoundaryType: String, Codable {
    case polygon
    case circle
}

struct Boundary: Identifiable, Codable {
    @DocumentID var id: String?
    var type: BoundaryType
    var coordinates: [[String: Double]]?
    var centerLat: Double?
    var centerLng: Double?
    var radius: Double?
    var supervisorUID: String
    var assetId: String
    @ServerTimestamp var createdAt: Timestamp?

    var polygonPoints: [CLLocationCoordinate2D]? {
        guard type == .polygon, let coords = coordinates else { return nil }
        return coords.compactMap { dict in
            guard let lat = dict["latitude"] ?? dict["lat"],
                  let lng = dict["longitude"] ?? dict["lng"] else { return nil }
            return CLLocationCoordinate2D(latitude: lat, longitude: lng)
        }
    }

    var circleCenter: CLLocationCoordinate2D? {
        guard type == .circle, let lat = centerLat, let lng = centerLng else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }
}

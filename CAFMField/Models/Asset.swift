
import Foundation
import FirebaseFirestore
import CoreLocation

struct Asset: Identifiable, Codable {
    @DocumentID var id: String?
    var assetName: String
    var assetTag: String
    var category: String
    var serialNumber: String?
    var notes: String?
    var contractId: String
    var contractName: String
    var companyId: String
    var companyName: String
    var latitude: Double
    var longitude: Double
    var boundaryCoordinates: [[String: Double]]?
    var qrCodeData: String?
    var status: String
    var createdBy: String
    @ServerTimestamp var createdAt: Timestamp?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var polygonCoordinates: [CLLocationCoordinate2D]? {
        boundaryCoordinates?.compactMap { dict in
            guard let lat = dict["latitude"], let lng = dict["longitude"] else { return nil }
            return CLLocationCoordinate2D(latitude: lat, longitude: lng)
        }
    }

    static let categories = ["Electrical", "Plumbing", "HVAC", "Civil", "Carpentry", "Elevator", "Roofing", "Automation", "Lighting"]
}

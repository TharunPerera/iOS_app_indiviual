
import Foundation
import FirebaseFirestore
import CoreLocation

struct Asset: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var assetTag: String
    var assetType: String
    var serialNumber: String?
    var description: String?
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
    var technicianUID: String
    var technicianName: String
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

    init(id: String? = nil, name: String, assetTag: String, assetType: String, serialNumber: String? = nil,
         description: String? = nil, contractId: String, contractName: String, companyId: String,
         companyName: String, latitude: Double, longitude: Double, status: String = "ACTIVE",
         createdBy: String, technicianUID: String, technicianName: String) {
        self.id = id
        self.name = name
        self.assetTag = assetTag
        self.assetType = assetType
        self.serialNumber = serialNumber
        self.description = description
        self.contractId = contractId
        self.contractName = contractName
        self.companyId = companyId
        self.companyName = companyName
        self.latitude = latitude
        self.longitude = longitude
        self.status = status
        self.createdBy = createdBy
        self.technicianUID = technicianUID
        self.technicianName = technicianName
    }

    enum CodingKeys: String, CodingKey {
        case id, name, assetTag, assetType, serialNumber, description, contractId, contractName
        case companyId, companyName, latitude, longitude, boundaryCoordinates, qrCodeData
        case status, createdBy, technicianUID, technicianName, createdAt
    }
}


import Foundation
import FirebaseFirestore

enum RequestPriority: String, Codable, CaseIterable {
    case EMERGENCY, URGENT, NORMAL

    var color: String {
        switch self {
        case .EMERGENCY: return "red"
        case .URGENT: return "orange"
        case .NORMAL: return "green"
        }
    }
    var icon: String {
        switch self {
        case .EMERGENCY: return "exclamationmark.triangle.fill"
        case .URGENT: return "exclamationmark.circle.fill"
        case .NORMAL: return "info.circle.fill"
        }
    }
}

enum RequestStatus: String, Codable, CaseIterable {
    case PENDING, APPROVED, REJECTED
}

struct WorkRequest: Identifiable, Codable {
    @DocumentID var id: String?
    var requestNumber: String
    var tenantId: String
    var tenantName: String
    var assetId: String?
    var assetName: String?
    var assetTag: String?
    var contractId: String
    var companyId: String
    var description: String
    var priority: RequestPriority
    var status: RequestStatus
    var imageUrls: [String]
    var reviewedBy: String?
    var reviewComment: String?
    var reviewedAt: Date?
    @ServerTimestamp var createdAt: Timestamp?
    var updatedAt: Date?
}

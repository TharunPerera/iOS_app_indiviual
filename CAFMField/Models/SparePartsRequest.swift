
import Foundation
import FirebaseFirestore

struct SparePartsRequest: Identifiable, Codable {
    @DocumentID var id: String?
    var workOrderId: String
    var orderNumber: String
    var technicianId: String
    var technicianName: String
    var itemName: String
    var quantity: Int
    var notes: String?
    var status: String  // PENDING, APPROVED, REJECTED
    var reviewedBy: String?
    var reviewComment: String?
    var reviewedAt: Date?
    @ServerTimestamp var requestedAt: Timestamp?
}

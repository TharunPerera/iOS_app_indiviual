
import Foundation
import FirebaseFirestore

struct Contract: Identifiable, Codable {
    @DocumentID var id: String?
    var contractName: String
    var companyId: String
    var companyName: String
    var startDate: Date
    var endDate: Date
    var services: [String]
    var status: String
    var createdBy: String
    @ServerTimestamp var createdAt: Timestamp?
}

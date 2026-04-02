
import Foundation
import FirebaseFirestore

struct Company: Identifiable, Codable {
    @DocumentID var id: String?
    var companyName: String
    var contactEmail: String
    var contactPhone: String
    var address: String
    var createdBy: String
    @ServerTimestamp var createdAt: Timestamp?
}

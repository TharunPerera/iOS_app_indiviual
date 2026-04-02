
import Foundation
import FirebaseFirestore

struct ChecklistTask: Codable, Identifiable {
    var id: String
    var title: String
    var order: Int
}

struct Checklist: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var tasks: [ChecklistTask]
    var createdBy: String
    @ServerTimestamp var createdAt: Timestamp?
}

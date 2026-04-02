
import Foundation
import FirebaseFirestore

struct AppNotification: Identifiable, Codable {
    @DocumentID var id: String?
    var userId: String
    var title: String
    var message: String
    var type: String
    var relatedId: String?
    var isRead: Bool
    @ServerTimestamp var createdAt: Timestamp?
}

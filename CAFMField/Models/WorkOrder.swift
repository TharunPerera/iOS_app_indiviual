
import Foundation
import FirebaseFirestore

enum OrderStatus: String, Codable, CaseIterable {
    case ASSIGNED, IN_PROGRESS, ON_HOLD, COMPLETED, CANCELLED
}

struct TaskCompletion: Codable, Identifiable {
    var id: String  // matches ChecklistTask.id
    var title: String
    var completed: Bool
    var completedAt: Date?
}

struct WorkOrder: Identifiable, Codable {
    @DocumentID var id: String?
    var orderNumber: String
    var workRequestId: String
    var requestNumber: String
    var technicianId: String
    var technicianName: String
    var supervisorId: String
    var assetId: String
    var assetName: String
    var assetTag: String
    var assetLatitude: Double
    var assetLongitude: Double
    var contractId: String
    var companyId: String
    var description: String
    var priority: RequestPriority
    var status: OrderStatus

    // Checklist
    var checklistId: String
    var checklistName: String
    var taskCompletions: [TaskCompletion]

    // Images
    var beforeImageUrl: String?
    var afterImageUrls: [String]

    // Signature
    var signatureImageUrl: String?
    var clientName: String?
    var signatureNotes: String?
    var signedAt: Date?

    // KPI
    var responseTimeMinutes: Double?
    var resolutionTimeMinutes: Double?
    var totalHoldTimeMinutes: Double
    var holdStartedAt: Date?

    // Hold/Cancel
    var holdNote: String?
    var cancelReason: String?

    // Timestamps
    @ServerTimestamp var createdAt: Timestamp?
    var startedAt: Date?
    var completedAt: Date?
    var updatedAt: Date?

    var allTasksCompleted: Bool {
        !taskCompletions.isEmpty && taskCompletions.allSatisfy { $0.completed }
    }
    var canComplete: Bool {
        allTasksCompleted &&
        beforeImageUrl != nil &&
        !afterImageUrls.isEmpty &&
        signatureImageUrl != nil
    }
}

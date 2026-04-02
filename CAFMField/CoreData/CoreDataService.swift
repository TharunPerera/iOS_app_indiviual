
import Foundation
import CoreData

// MARK: - Core Data Manager
/// Provides offline caching for technician work orders.
/// When the device is offline, work orders are stored locally and synced when connectivity returns.
class CoreDataService {
    static let shared = CoreDataService()

    let container: NSPersistentContainer

    private init() {
        // Use programmatic model (no .xcdatamodeld file needed)
        container = ProgrammaticCoreData.createContainer()
    }

    var context: NSManagedObjectContext { container.viewContext }

    // MARK: - Cache Work Orders
    func cacheWorkOrders(_ orders: [WorkOrder]) {
        let ctx = context
        // Clear old cache
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "CachedWorkOrder")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        try? ctx.execute(deleteRequest)

        // Insert new data
        for order in orders {
            let cached = NSEntityDescription.insertNewObject(forEntityName: "CachedWorkOrder", into: ctx)
            cached.setValue(order.id, forKey: "orderId")
            cached.setValue(order.orderNumber, forKey: "orderNumber")
            cached.setValue(order.assetName, forKey: "assetName")
            cached.setValue(order.assetTag, forKey: "assetTag")
            cached.setValue(order.description, forKey: "orderDescription")
            cached.setValue(order.priority.rawValue, forKey: "priority")
            cached.setValue(order.status.rawValue, forKey: "status")
            cached.setValue(order.technicianName, forKey: "technicianName")
            cached.setValue(order.assetLatitude, forKey: "assetLatitude")
            cached.setValue(order.assetLongitude, forKey: "assetLongitude")
            cached.setValue(order.checklistName, forKey: "checklistName")

            // Encode task completions as JSON
            if let data = try? JSONEncoder().encode(order.taskCompletions) {
                cached.setValue(data, forKey: "taskCompletionsData")
            }

            cached.setValue(Date(), forKey: "cachedAt")
        }

        save()
    }

    // MARK: - Retrieve Cached Orders
    func getCachedWorkOrders() -> [CachedOrderData] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "CachedWorkOrder")
        request.sortDescriptors = [NSSortDescriptor(key: "cachedAt", ascending: false)]

        guard let results = try? context.fetch(request) else { return [] }

        return results.compactMap { obj in
            guard let orderId = obj.value(forKey: "orderId") as? String,
                  let orderNumber = obj.value(forKey: "orderNumber") as? String else { return nil }

            var tasks: [TaskCompletion] = []
            if let data = obj.value(forKey: "taskCompletionsData") as? Data {
                tasks = (try? JSONDecoder().decode([TaskCompletion].self, from: data)) ?? []
            }

            return CachedOrderData(
                orderId: orderId,
                orderNumber: orderNumber,
                assetName: obj.value(forKey: "assetName") as? String ?? "",
                assetTag: obj.value(forKey: "assetTag") as? String ?? "",
                description: obj.value(forKey: "orderDescription") as? String ?? "",
                priority: obj.value(forKey: "priority") as? String ?? "NORMAL",
                status: obj.value(forKey: "status") as? String ?? "ASSIGNED",
                technicianName: obj.value(forKey: "technicianName") as? String ?? "",
                assetLatitude: obj.value(forKey: "assetLatitude") as? Double ?? 0,
                assetLongitude: obj.value(forKey: "assetLongitude") as? Double ?? 0,
                checklistName: obj.value(forKey: "checklistName") as? String ?? "",
                taskCompletions: tasks,
                cachedAt: obj.value(forKey: "cachedAt") as? Date ?? Date()
            )
        }
    }

    // MARK: - Store Pending Task Update (offline)
    func storePendingTaskUpdate(orderId: String, taskId: String, completed: Bool) {
        let pending = NSEntityDescription.insertNewObject(forEntityName: "PendingUpdate", into: context)
        pending.setValue(UUID().uuidString, forKey: "updateId")
        pending.setValue(orderId, forKey: "orderId")
        pending.setValue(taskId, forKey: "taskId")
        pending.setValue(completed, forKey: "completed")
        pending.setValue(Date(), forKey: "createdAt")
        pending.setValue(false, forKey: "synced")
        save()
    }

    // MARK: - Get Pending Updates
    func getPendingUpdates() -> [(orderId: String, taskId: String, completed: Bool)] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingUpdate")
        request.predicate = NSPredicate(format: "synced == NO")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]

        guard let results = try? context.fetch(request) else { return [] }
        return results.compactMap { obj in
            guard let orderId = obj.value(forKey: "orderId") as? String,
                  let taskId = obj.value(forKey: "taskId") as? String else { return nil }
            return (orderId, taskId, obj.value(forKey: "completed") as? Bool ?? false)
        }
    }

    // MARK: - Mark Updates as Synced
    func markAllPendingSynced() {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingUpdate")
        request.predicate = NSPredicate(format: "synced == NO")
        guard let results = try? context.fetch(request) else { return }
        for obj in results {
            obj.setValue(true, forKey: "synced")
        }
        save()
    }

    // MARK: - Clear Cache
    func clearAllCache() {
        for entity in ["CachedWorkOrder", "PendingUpdate"] {
            let fetch = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
            let delete = NSBatchDeleteRequest(fetchRequest: fetch)
            try? context.execute(delete)
        }
        save()
    }

    private func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Core Data save error: \(error.localizedDescription)")
        }
    }
}

// MARK: - Cached Data Struct
struct CachedOrderData: Identifiable {
    var id: String { orderId }
    let orderId: String
    let orderNumber: String
    let assetName: String
    let assetTag: String
    let description: String
    let priority: String
    let status: String
    let technicianName: String
    let assetLatitude: Double
    let assetLongitude: Double
    let checklistName: String
    let taskCompletions: [TaskCompletion]
    let cachedAt: Date
}

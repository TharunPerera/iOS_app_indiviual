
import Foundation
import CoreData

// MARK: - Programmatic Core Data Model
/// Since .xcdatamodeld files must be created in Xcode GUI,
/// this class creates the Core Data model programmatically.
/// Use this INSTEAD of the .xcdatamodeld file approach.
///
/// INSTRUCTIONS:
/// In Xcode, you have TWO options:
///
/// OPTION A (Recommended - GUI):
///   1. File → New → File → Core Data → Data Model
///   2. Name it "CAFMField"
///   3. Add entity "CachedWorkOrder" with attributes:
///      - orderId: String
///      - orderNumber: String
///      - assetName: String
///      - assetTag: String
///      - orderDescription: String
///      - priority: String
///      - status: String
///      - technicianName: String
///      - assetLatitude: Double
///      - assetLongitude: Double
///      - checklistName: String
///      - taskCompletionsData: Binary Data
///      - cachedAt: Date
///   4. Add entity "PendingUpdate" with attributes:
///      - updateId: String
///      - orderId: String
///      - taskId: String
///      - completed: Boolean
///      - createdAt: Date
///      - synced: Boolean
///
/// OPTION B (Programmatic - use this file):
///   Replace the CoreDataService init with ProgrammaticCoreData.createContainer()
///

class ProgrammaticCoreData {

    static func createContainer() -> NSPersistentContainer {
        let model = createModel()
        let container = NSPersistentContainer(name: "CAFMField", managedObjectModel: model)

        container.loadPersistentStores { _, error in
            if let error {
                print("Core Data load error: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return container
    }

    private static func createModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        // MARK: CachedWorkOrder Entity
        let cachedOrder = NSEntityDescription()
        cachedOrder.name = "CachedWorkOrder"
        cachedOrder.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        cachedOrder.properties = [
            makeAttribute("orderId", .stringAttributeType),
            makeAttribute("orderNumber", .stringAttributeType),
            makeAttribute("assetName", .stringAttributeType),
            makeAttribute("assetTag", .stringAttributeType),
            makeAttribute("orderDescription", .stringAttributeType),
            makeAttribute("priority", .stringAttributeType),
            makeAttribute("status", .stringAttributeType),
            makeAttribute("technicianName", .stringAttributeType),
            makeAttribute("assetLatitude", .doubleAttributeType),
            makeAttribute("assetLongitude", .doubleAttributeType),
            makeAttribute("checklistName", .stringAttributeType),
            makeAttribute("taskCompletionsData", .binaryDataAttributeType, optional: true),
            makeAttribute("cachedAt", .dateAttributeType),
        ]

        // MARK: PendingUpdate Entity
        let pendingUpdate = NSEntityDescription()
        pendingUpdate.name = "PendingUpdate"
        pendingUpdate.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        pendingUpdate.properties = [
            makeAttribute("updateId", .stringAttributeType),
            makeAttribute("orderId", .stringAttributeType),
            makeAttribute("taskId", .stringAttributeType),
            makeAttribute("completed", .booleanAttributeType),
            makeAttribute("createdAt", .dateAttributeType),
            makeAttribute("synced", .booleanAttributeType),
        ]

        model.entities = [cachedOrder, pendingUpdate]
        return model
    }

    private static func makeAttribute(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
        let attr = NSAttributeDescription()
        attr.name = name
        attr.attributeType = type
        attr.isOptional = optional
        return attr
    }
}

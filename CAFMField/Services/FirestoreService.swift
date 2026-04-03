//
//import Foundation
//import FirebaseFirestore
//import FirebaseAuth
//
//class FirestoreService {
//    static let shared = FirestoreService()
//    private let db = Firestore.firestore()
//    private init() {}
//
//    // MARK: - User
////    func getUser(uid: String) async throws -> AppUser? {
////        let doc = try await db.collection("users").document(uid).getDocument()
////        return try? doc.data(as: AppUser.self)
////    }
//
//    // REPLACE WITH:
//    func getUser(uid: String) async throws -> AppUser? {
//        let doc = try await db.collection("users").document(uid).getDocument()
//        guard doc.exists else {
//            print("❌ No document in 'users' for UID: \(uid)")
//            return nil
//        }
//        print("📄 Raw data: \(doc.data() ?? [:])")
//        do {
//            let user = try doc.data(as: AppUser.self)
//            print("✅ Decoded user: \(user.email) role: \(user.role)")
//            return user
//        } catch {
//            print("❌ DECODE ERROR: \(error)")
//            return nil
//        }
//    }
//    
//    func createUserDocument(_ user: AppUser, uid: String) async throws {
//        try db.collection("users").document(uid).setData(from: user)
//    }
//
//    func updateFCMToken(_ token: String) async {
//        guard let uid = Auth.auth().currentUser?.uid else { return }
//        try? await db.collection("users").document(uid).updateData(["fcmToken": token])
//    }
//
//    func fetchTechnicians() async throws -> [AppUser] {
//        let snap = try await db.collection("users")
//            .whereField("role", isEqualTo: "technician")
//            .whereField("isActive", isEqualTo: true)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: AppUser.self) }
//    }
//
//    func fetchTenants(companyId: String) async throws -> [AppUser] {
//        let snap = try await db.collection("users")
//            .whereField("role", isEqualTo: "tenant")
//            .whereField("companyId", isEqualTo: companyId)
//            .whereField("isActive", isEqualTo: true)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: AppUser.self) }
//    }
//
//    func updateTechnicianAvailability(uid: String, available: Bool) async throws {
//        try await db.collection("users").document(uid).updateData(["isAvailable": available])
//    }
//
//    // MARK: - Company
//    func createCompany(_ company: Company) async throws -> String {
//        let ref = try db.collection("companies").addDocument(from: company)
//        return ref.documentID
//    }
//
//    func fetchCompanies() async throws -> [Company] {
//        let snap = try await db.collection("companies").order(by: "createdAt", descending: true).getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Company.self) }
//    }
//
//    func updateCompany(_ company: Company) async throws {
//        guard let id = company.id else { return }
//        try db.collection("companies").document(id).setData(from: company, merge: true)
//    }
//
//    func deleteCompany(id: String) async throws {
//        try await db.collection("companies").document(id).delete()
//    }
//
//    // MARK: - Contract
//    func createContract(_ contract: Contract) async throws -> String {
//        let ref = try db.collection("contracts").addDocument(from: contract)
//        return ref.documentID
//    }
//
//    func fetchContracts(companyId: String? = nil) async throws -> [Contract] {
//        var query: Query = db.collection("contracts").order(by: "createdAt", descending: true)
//        if let cid = companyId {
//            query = db.collection("contracts").whereField("companyId", isEqualTo: cid)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Contract.self) }
//    }
//
//    func updateContract(_ contract: Contract) async throws {
//        guard let id = contract.id else { return }
//        try db.collection("contracts").document(id).setData(from: contract, merge: true)
//    }
//
//    func deleteContract(id: String) async throws {
//        try await db.collection("contracts").document(id).delete()
//    }
//
//    // MARK: - Asset
//    func createAsset(_ asset: Asset) async throws -> String {
//        let ref = try db.collection("assets").addDocument(from: asset)
//        return ref.documentID
//    }
//
//    func fetchAssets(contractId: String? = nil) async throws -> [Asset] {
//        var query: Query = db.collection("assets").order(by: "createdAt", descending: true)
//        if let cid = contractId {
//            query = db.collection("assets").whereField("contractId", isEqualTo: cid)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Asset.self) }
//    }
//
//    func getAsset(id: String) async throws -> Asset? {
//        let doc = try await db.collection("assets").document(id).getDocument()
//        return try? doc.data(as: Asset.self)
//    }
//
//    func updateAssetBoundary(assetId: String, coordinates: [[String: Double]]) async throws {
//        try await db.collection("assets").document(assetId).updateData([
//            "boundaryCoordinates": coordinates
//        ])
//    }
//
//    func updateAssetQR(assetId: String, qrData: String) async throws {
//        try await db.collection("assets").document(assetId).updateData([
//            "qrCodeData": qrData
//        ])
//    }
//
//    // MARK: - Checklist
//    func createChecklist(_ checklist: Checklist) async throws -> String {
//        let ref = try db.collection("checklists").addDocument(from: checklist)
//        return ref.documentID
//    }
//
//    func fetchChecklists() async throws -> [Checklist] {
//        let snap = try await db.collection("checklists").order(by: "createdAt", descending: true).getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Checklist.self) }
//    }
//
//    func deleteChecklist(id: String) async throws {
//        try await db.collection("checklists").document(id).delete()
//    }
//
//    // MARK: - Work Request
//    func createWorkRequest(_ request: WorkRequest) async throws -> String {
//        let ref = try db.collection("workRequests").addDocument(from: request)
//        return ref.documentID
//    }
//
//    func fetchWorkRequests(status: RequestStatus? = nil) async throws -> [WorkRequest] {
//        var query: Query = db.collection("workRequests").order(by: "createdAt", descending: true)
//        if let s = status {
//            query = db.collection("workRequests")
//                .whereField("status", isEqualTo: s.rawValue)
//                .order(by: "createdAt", descending: true)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: WorkRequest.self) }
//    }
//
//    func fetchTenantRequests(tenantId: String) async throws -> [WorkRequest] {
//        let snap = try await db.collection("workRequests")
//            .whereField("tenantId", isEqualTo: tenantId)
//            .order(by: "createdAt", descending: true)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: WorkRequest.self) }
//    }
//
//    func updateWorkRequestStatus(id: String, status: RequestStatus, reviewedBy: String, comment: String) async throws {
//        try await db.collection("workRequests").document(id).updateData([
//            "status": status.rawValue,
//            "reviewedBy": reviewedBy,
//            "reviewComment": comment,
//            "reviewedAt": FieldValue.serverTimestamp()
//        ])
//    }
//
//    // MARK: - Work Order
//    func createWorkOrder(_ order: WorkOrder) async throws -> String {
//        let ref = try db.collection("workOrders").addDocument(from: order)
//        return ref.documentID
//    }
//
//    func fetchWorkOrders(technicianId: String? = nil) async throws -> [WorkOrder] {
//        var query: Query = db.collection("workOrders").order(by: "createdAt", descending: true)
//        if let tid = technicianId {
//            query = db.collection("workOrders")
//                .whereField("technicianId", isEqualTo: tid)
//                .order(by: "createdAt", descending: true)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: WorkOrder.self) }
//    }
//
//    func fetchTenantWorkOrders(requestIds: [String]) async throws -> [WorkOrder] {
//        guard !requestIds.isEmpty else { return [] }
//        let batches = stride(from: 0, to: requestIds.count, by: 10).map {
//            Array(requestIds[$0..<min($0 + 10, requestIds.count)])
//        }
//        var orders: [WorkOrder] = []
//        for batch in batches {
//            let snap = try await db.collection("workOrders")
//                .whereField("workRequestId", in: batch)
//                .getDocuments()
//            orders += snap.documents.compactMap { try? $0.data(as: WorkOrder.self) }
//        }
//        return orders
//    }
//
//    func updateWorkOrder(id: String, data: [String: Any]) async throws {
//        var d = data
//        d["updatedAt"] = FieldValue.serverTimestamp()
//        try await db.collection("workOrders").document(id).updateData(d)
//    }
//
//    // MARK: - Spare Parts
//    func createSparePartsRequest(_ req: SparePartsRequest) async throws -> String {
//        let ref = try db.collection("sparePartsRequests").addDocument(from: req)
//        return ref.documentID
//    }
//
//    func fetchSparePartsRequests(workOrderId: String? = nil) async throws -> [SparePartsRequest] {
//        var query: Query = db.collection("sparePartsRequests").order(by: "requestedAt", descending: true)
//        if let woid = workOrderId {
//            query = db.collection("sparePartsRequests")
//                .whereField("workOrderId", isEqualTo: woid)
//                .order(by: "requestedAt", descending: true)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: SparePartsRequest.self) }
//    }
//
//    func updateSparePartStatus(id: String, status: String, reviewedBy: String, comment: String) async throws {
//        try await db.collection("sparePartsRequests").document(id).updateData([
//            "status": status,
//            "reviewedBy": reviewedBy,
//            "reviewComment": comment,
//            "reviewedAt": FieldValue.serverTimestamp()
//        ])
//    }
//
//    // MARK: - Notifications
//    func createNotification(_ notif: AppNotification) async throws {
//        try db.collection("notifications").addDocument(from: notif)
//    }
//
//    func fetchNotifications(userId: String) async throws -> [AppNotification] {
//        let snap = try await db.collection("notifications")
//            .whereField("userId", isEqualTo: userId)
//            .order(by: "createdAt", descending: true)
//            .limit(to: 50)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: AppNotification.self) }
//    }
//
//    func markNotificationRead(id: String) async throws {
//        try await db.collection("notifications").document(id).updateData(["isRead": true])
//    }
//
////    // MARK: - Counter (Auto Increment)
////    func getNextNumber(for collection: String) async throws -> Int {
////        let ref = db.collection("counters").document(collection)
////        return try await db.runTransaction { transaction, _ in
////            let snap = try transaction.getDocument(ref)
////            let current = snap.data()?["lastNumber"] as? Int ?? 0
////            let next = current + 1
////            transaction.updateData(["lastNumber": next], forDocument: ref)
////            return next
////        } as! Int
////    }
//
//    func getNextNumber(for collection: String) async throws -> Int {
//        let ref = db.collection("counters").document(collection)
//        
//        return try await db.runTransaction { transaction, _ -> Any? in
//            do {
//                let snap = try transaction.getDocument(ref)
//                let current = snap.data()?["lastNumber"] as? Int ?? 0
//                let next = current + 1
//                transaction.updateData(["lastNumber": next], forDocument: ref)
//                return next
//            } catch {
//                print("Transaction failed: \(error)")
//                return 0
//            }
//        } as? Int ?? 0
//    }
//    
//    // MARK: - Dashboard Stats
//    func getWorkRequestCount(status: RequestStatus) async throws -> Int {
//        let snap = try await db.collection("workRequests")
//            .whereField("status", isEqualTo: status.rawValue)
//            .getDocuments()
//        return snap.count
//    }
//
//    func getWorkOrderCount(status: OrderStatus) async throws -> Int {
//        let snap = try await db.collection("workOrders")
//            .whereField("status", isEqualTo: status.rawValue)
//            .getDocuments()
//        return snap.count
//    }
//
//    func getTechnicianOrderCount(techId: String, status: OrderStatus) async throws -> Int {
//        let snap = try await db.collection("workOrders")
//            .whereField("technicianId", isEqualTo: techId)
//            .whereField("status", isEqualTo: status.rawValue)
//            .getDocuments()
//        return snap.count
//    }
//
//    // MARK: - Real-time Listener
//    func listenToNotifications(userId: String, onChange: @escaping ([AppNotification]) -> Void) -> ListenerRegistration {
//        return db.collection("notifications")
//            .whereField("userId", isEqualTo: userId)
//            .order(by: "createdAt", descending: true)
//            .limit(to: 30)
//            .addSnapshotListener { snapshot, _ in
//                guard let docs = snapshot?.documents else { return }
//                let notifs = docs.compactMap { try? $0.data(as: AppNotification.self) }
//                onChange(notifs)
//            }
//    }
////}
//import Foundation
//import FirebaseFirestore
//import FirebaseAuth
//
//class FirestoreService {
//    static let shared = FirestoreService()
//    private let db = Firestore.firestore()
//    private init() {}
//
//    // MARK: - User
//    func getUser(uid: String) async throws -> AppUser? {
//        let doc = try await db.collection("users").document(uid).getDocument()
//        guard doc.exists else {
//            print("❌ No document in 'users' for UID: \(uid)")
//            return nil
//        }
//        print("📄 Raw data for \(uid): \(doc.data() ?? [:])")
//        do {
//            let user = try doc.data(as: AppUser.self)
//            print("✅ Decoded user: \(user.email) role: \(user.role)")
//            return user
//        } catch {
//            print("❌ DECODE ERROR: \(error)")
//            return nil
//        }
//    }
//
//    func createUserDocument(_ user: AppUser, uid: String) async throws {
//        try db.collection("users").document(uid).setData(from: user)
//        print("✅ Firestore document written for UID: \(uid)")
//    }
//
//    func updateFCMToken(_ token: String) async {
//        guard let uid = Auth.auth().currentUser?.uid else { return }
//        try? await db.collection("users").document(uid).updateData(["fcmToken": token])
//    }
//
//    func fetchTechnicians() async throws -> [AppUser] {
//        let snap = try await db.collection("users")
//            .whereField("role", isEqualTo: "technician")
//            .whereField("isActive", isEqualTo: true)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: AppUser.self) }
//    }
//
//    func fetchTenants(companyId: String) async throws -> [AppUser] {
//        let snap = try await db.collection("users")
//            .whereField("role", isEqualTo: "tenant")
//            .whereField("companyId", isEqualTo: companyId)
//            .whereField("isActive", isEqualTo: true)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: AppUser.self) }
//    }
//
//    func updateTechnicianAvailability(uid: String, available: Bool) async throws {
//        try await db.collection("users").document(uid).updateData(["isAvailable": available])
//    }
//
//    // MARK: - Company
//    func createCompany(_ company: Company) async throws -> String {
//        let ref = try db.collection("companies").addDocument(from: company)
//        return ref.documentID
//    }
//
//    func fetchCompanies() async throws -> [Company] {
//        let snap = try await db.collection("companies").order(by: "createdAt", descending: true).getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Company.self) }
//    }
//
//    func updateCompany(_ company: Company) async throws {
//        guard let id = company.id else { return }
//        try db.collection("companies").document(id).setData(from: company, merge: true)
//    }
//
//    func deleteCompany(id: String) async throws {
//        try await db.collection("companies").document(id).delete()
//    }
//
//    // MARK: - Contract
//    func createContract(_ contract: Contract) async throws -> String {
//        let ref = try db.collection("contracts").addDocument(from: contract)
//        return ref.documentID
//    }
//
//    func fetchContracts(companyId: String? = nil) async throws -> [Contract] {
//        var query: Query = db.collection("contracts").order(by: "createdAt", descending: true)
//        if let cid = companyId {
//            query = db.collection("contracts").whereField("companyId", isEqualTo: cid)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Contract.self) }
//    }
//
//    func updateContract(_ contract: Contract) async throws {
//        guard let id = contract.id else { return }
//        try db.collection("contracts").document(id).setData(from: contract, merge: true)
//    }
//
//    func deleteContract(id: String) async throws {
//        try await db.collection("contracts").document(id).delete()
//    }
//
//    // MARK: - Asset
//    func createAsset(_ asset: Asset) async throws -> String {
//        let ref = try db.collection("assets").addDocument(from: asset)
//        return ref.documentID
//    }
//
//    func fetchAssets(contractId: String? = nil) async throws -> [Asset] {
//        var query: Query = db.collection("assets").order(by: "createdAt", descending: true)
//        if let cid = contractId {
//            query = db.collection("assets").whereField("contractId", isEqualTo: cid)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Asset.self) }
//    }
//
//    func getAsset(id: String) async throws -> Asset? {
//        let doc = try await db.collection("assets").document(id).getDocument()
//        return try? doc.data(as: Asset.self)
//    }
//
//    func updateAssetBoundary(assetId: String, coordinates: [[String: Double]]) async throws {
//        try await db.collection("assets").document(assetId).updateData([
//            "boundaryCoordinates": coordinates
//        ])
//    }
//
//    func updateAssetQR(assetId: String, qrData: String) async throws {
//        try await db.collection("assets").document(assetId).updateData([
//            "qrCodeData": qrData
//        ])
//    }
//
//    // MARK: - Checklist
//    func createChecklist(_ checklist: Checklist) async throws -> String {
//        let ref = try db.collection("checklists").addDocument(from: checklist)
//        return ref.documentID
//    }
//
//    func fetchChecklists() async throws -> [Checklist] {
//        let snap = try await db.collection("checklists").order(by: "createdAt", descending: true).getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Checklist.self) }
//    }
//
//    func deleteChecklist(id: String) async throws {
//        try await db.collection("checklists").document(id).delete()
//    }
//
//    // MARK: - Work Request
//    func createWorkRequest(_ request: WorkRequest) async throws -> String {
//        let ref = try db.collection("workRequests").addDocument(from: request)
//        return ref.documentID
//    }
//
//    func fetchWorkRequests(status: RequestStatus? = nil) async throws -> [WorkRequest] {
//        var query: Query = db.collection("workRequests").order(by: "createdAt", descending: true)
//        if let s = status {
//            query = db.collection("workRequests")
//                .whereField("status", isEqualTo: s.rawValue)
//                .order(by: "createdAt", descending: true)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: WorkRequest.self) }
//    }
//
//    func fetchTenantRequests(tenantId: String) async throws -> [WorkRequest] {
//        let snap = try await db.collection("workRequests")
//            .whereField("tenantId", isEqualTo: tenantId)
//            .order(by: "createdAt", descending: true)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: WorkRequest.self) }
//    }
//
//    func updateWorkRequestStatus(id: String, status: RequestStatus, reviewedBy: String, comment: String) async throws {
//        try await db.collection("workRequests").document(id).updateData([
//            "status": status.rawValue,
//            "reviewedBy": reviewedBy,
//            "reviewComment": comment,
//            "reviewedAt": FieldValue.serverTimestamp()
//        ])
//    }
//
//    // MARK: - Work Order
//    func createWorkOrder(_ order: WorkOrder) async throws -> String {
//        let ref = try db.collection("workOrders").addDocument(from: order)
//        return ref.documentID
//    }
//
//    func fetchWorkOrders(technicianId: String? = nil) async throws -> [WorkOrder] {
//        var query: Query = db.collection("workOrders").order(by: "createdAt", descending: true)
//        if let tid = technicianId {
//            query = db.collection("workOrders")
//                .whereField("technicianId", isEqualTo: tid)
//                .order(by: "createdAt", descending: true)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: WorkOrder.self) }
//    }
//
//    func fetchTenantWorkOrders(requestIds: [String]) async throws -> [WorkOrder] {
//        guard !requestIds.isEmpty else { return [] }
//        let batches = stride(from: 0, to: requestIds.count, by: 10).map {
//            Array(requestIds[$0..<min($0 + 10, requestIds.count)])
//        }
//        var orders: [WorkOrder] = []
//        for batch in batches {
//            let snap = try await db.collection("workOrders")
//                .whereField("workRequestId", in: batch)
//                .getDocuments()
//            orders += snap.documents.compactMap { try? $0.data(as: WorkOrder.self) }
//        }
//        return orders
//    }
//
//    func updateWorkOrder(id: String, data: [String: Any]) async throws {
//        var d = data
//        d["updatedAt"] = FieldValue.serverTimestamp()
//        try await db.collection("workOrders").document(id).updateData(d)
//    }
//
//    // MARK: - Spare Parts
//    func createSparePartsRequest(_ req: SparePartsRequest) async throws -> String {
//        let ref = try db.collection("sparePartsRequests").addDocument(from: req)
//        return ref.documentID
//    }
//
//    func fetchSparePartsRequests(workOrderId: String? = nil) async throws -> [SparePartsRequest] {
//        var query: Query = db.collection("sparePartsRequests").order(by: "requestedAt", descending: true)
//        if let woid = workOrderId {
//            query = db.collection("sparePartsRequests")
//                .whereField("workOrderId", isEqualTo: woid)
//                .order(by: "requestedAt", descending: true)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: SparePartsRequest.self) }
//    }
//
//    func updateSparePartStatus(id: String, status: String, reviewedBy: String, comment: String) async throws {
//        try await db.collection("sparePartsRequests").document(id).updateData([
//            "status": status,
//            "reviewedBy": reviewedBy,
//            "reviewComment": comment,
//            "reviewedAt": FieldValue.serverTimestamp()
//        ])
//    }
//
//    // MARK: - Notifications
//    func createNotification(_ notif: AppNotification) async throws {
//        try db.collection("notifications").addDocument(from: notif)
//    }
//
//    func fetchNotifications(userId: String) async throws -> [AppNotification] {
//        let snap = try await db.collection("notifications")
//            .whereField("userId", isEqualTo: userId)
//            .order(by: "createdAt", descending: true)
//            .limit(to: 50)
//            .getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: AppNotification.self) }
//    }
//
//    func markNotificationRead(id: String) async throws {
//        try await db.collection("notifications").document(id).updateData(["isRead": true])
//    }
//
//    func getNextNumber(for collection: String) async throws -> Int {
//        let ref = db.collection("counters").document(collection)
//        
//        return try await db.runTransaction { transaction, _ -> Any? in
//            do {
//                let snap = try transaction.getDocument(ref)
//                let current = snap.data()?["lastNumber"] as? Int ?? 0
//                let next = current + 1
//                transaction.updateData(["lastNumber": next], forDocument: ref)
//                return next
//            } catch {
//                print("Transaction failed: \(error)")
//                return 0
//            }
//        } as? Int ?? 0
//    }
//
//    // MARK: - Dashboard Stats
//    func getWorkRequestCount(status: RequestStatus) async throws -> Int {
//        let snap = try await db.collection("workRequests")
//            .whereField("status", isEqualTo: status.rawValue)
//            .getDocuments()
//        return snap.count
//    }
//
//    func getWorkOrderCount(status: OrderStatus) async throws -> Int {
//        let snap = try await db.collection("workOrders")
//            .whereField("status", isEqualTo: status.rawValue)
//            .getDocuments()
//        return snap.count
//    }
//
//    func getTechnicianOrderCount(techId: String, status: OrderStatus) async throws -> Int {
//        let snap = try await db.collection("workOrders")
//            .whereField("technicianId", isEqualTo: techId)
//            .whereField("status", isEqualTo: status.rawValue)
//            .getDocuments()
//        return snap.count
//    }
//
//    // MARK: - Real-time Listener
//    func listenToNotifications(userId: String, onChange: @escaping ([AppNotification]) -> Void) -> ListenerRegistration {
//        return db.collection("notifications")
//            .whereField("userId", isEqualTo: userId)
//            .order(by: "createdAt", descending: true)
//            .limit(to: 30)
//            .addSnapshotListener { snapshot, _ in
//                guard let docs = snapshot?.documents else { return }
//                let notifs = docs.compactMap { try? $0.data(as: AppNotification.self) }
//                onChange(notifs)
//            }
//    }
//}

import Foundation
import FirebaseFirestore
import FirebaseAuth

class FirestoreService {
    static let shared = FirestoreService()
    private let db = Firestore.firestore()
    private init() {}
    
    // MARK: - User
    func getUser(uid: String) async throws -> AppUser? {
        let doc = try await db.collection("users").document(uid).getDocument()
        guard doc.exists else {
            print("❌ No document in 'users' for UID: \(uid)")
            return nil
        }
        print("📄 Raw data for \(uid): \(doc.data() ?? [:])")
        do {
            let user = try doc.data(as: AppUser.self)
            print("✅ Decoded user: \(user.email) role: \(user.role)")
            return user
        } catch {
            print("❌ DECODE ERROR: \(error)")
            return nil
        }
    }
    
    // ═══════════════════════════════════════════════════════════════
    // FIX #1: Use raw dictionary instead of setData(from:)
    // The Codable encoder was silently failing because of
    // @DocumentID and @ServerTimestamp property wrappers.
    // Raw dictionary ALWAYS works.
    // ═══════════════════════════════════════════════════════════════
    func createUserDocument(_ user: AppUser, uid: String) async throws {
        var data: [String: Any] = [
            "email": user.email,
            "firstName": user.firstName,
            "lastName": user.lastName,
            "phone": user.phone,
            "role": user.role.rawValue,
            "isAvailable": user.isAvailable,
            "isActive": user.isActive,
            "createdAt": FieldValue.serverTimestamp()
        ]
        // Only add optional fields if they have values
        if let spec = user.specialization { data["specialization"] = spec }
        if let cid = user.companyId { data["companyId"] = cid }
        if let ctid = user.contractId { data["contractId"] = ctid }
        
        try await db.collection("users").document(uid).setData(data)
        print("✅ Firestore document written for UID: \(uid) with data: \(data)")
        
        // Verify it was actually written
        let verify = try await db.collection("users").document(uid).getDocument()
        if verify.exists {
            print("✅ VERIFIED: Document exists in Firestore for \(uid)")
        } else {
            print("❌ VERIFICATION FAILED: Document NOT found for \(uid)")
        }
    }
    
    func updateFCMToken(_ token: String) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        try? await db.collection("users").document(uid).updateData(["fcmToken": token])
    }
    
    func fetchTechnicians() async throws -> [AppUser] {
        let snap = try await db.collection("users")
            .whereField("role", isEqualTo: "technician")
            .whereField("isActive", isEqualTo: true)
            .getDocuments()
        return snap.documents.compactMap { try? $0.data(as: AppUser.self) }
    }
    
    func fetchTenants(companyId: String) async throws -> [AppUser] {
        let snap = try await db.collection("users")
            .whereField("role", isEqualTo: "tenant")
            .whereField("companyId", isEqualTo: companyId)
            .whereField("isActive", isEqualTo: true)
            .getDocuments()
        return snap.documents.compactMap { try? $0.data(as: AppUser.self) }
    }
    
    func updateTechnicianAvailability(uid: String, available: Bool) async throws {
        try await db.collection("users").document(uid).updateData(["isAvailable": available])
    }
    
    // MARK: - Company
    func createCompany(_ company: Company) async throws -> String {
        let ref = try db.collection("companies").addDocument(from: company)
        return ref.documentID
    }
    
    func fetchCompanies() async throws -> [Company] {
        let snap = try await db.collection("companies").order(by: "createdAt", descending: true).getDocuments()
        return snap.documents.compactMap { try? $0.data(as: Company.self) }
    }
    
    func updateCompany(_ company: Company) async throws {
        guard let id = company.id else { return }
        try db.collection("companies").document(id).setData(from: company, merge: true)
    }
    
    func deleteCompany(id: String) async throws {
        try await db.collection("companies").document(id).delete()
    }
    
    // MARK: - Contract
    func createContract(_ contract: Contract) async throws -> String {
        let ref = try db.collection("contracts").addDocument(from: contract)
        return ref.documentID
    }
    
    func fetchContracts(companyId: String? = nil) async throws -> [Contract] {
        var query: Query = db.collection("contracts").order(by: "createdAt", descending: true)
        if let cid = companyId {
            query = db.collection("contracts").whereField("companyId", isEqualTo: cid)
        }
        let snap = try await query.getDocuments()
        return snap.documents.compactMap { try? $0.data(as: Contract.self) }
    }
    
    func updateContract(_ contract: Contract) async throws {
        guard let id = contract.id else { return }
        try db.collection("contracts").document(id).setData(from: contract, merge: true)
    }
    
    func deleteContract(id: String) async throws {
        try await db.collection("contracts").document(id).delete()
    }
    
    // MARK: - Asset
    func createAsset(_ asset: Asset) async throws -> String {
        let ref = try db.collection("assets").addDocument(from: asset)
        return ref.documentID
    }
    
//    func fetchAssets(contractId: String? = nil) async throws -> [Asset] {
//        var query: Query = db.collection("assets").order(by: "createdAt", descending: true)
//        if let cid = contractId {
//            query = db.collection("assets").whereField("contractId", isEqualTo: cid)
//        }
//        let snap = try await query.getDocuments()
//        return snap.documents.compactMap { try? $0.data(as: Asset.self) }
//    }
    
    func getAsset(id: String) async throws -> Asset? {
        let doc = try await db.collection("assets").document(id).getDocument()
        return try? doc.data(as: Asset.self)
    }
    
    func updateAssetBoundary(assetId: String, coordinates: [[String: Double]]) async throws {
        try await db.collection("assets").document(assetId).updateData([
            "boundaryCoordinates": coordinates
        ])
    }
    
    func updateAssetQR(assetId: String, qrData: String) async throws {
        try await db.collection("assets").document(assetId).updateData([
            "qrCodeData": qrData
        ])
    }
    
    // MARK: - Checklist
    func createChecklist(_ checklist: Checklist) async throws -> String {
        let ref = try db.collection("checklists").addDocument(from: checklist)
        return ref.documentID
    }
    
    func fetchChecklists() async throws -> [Checklist] {
        let snap = try await db.collection("checklists").order(by: "createdAt", descending: true).getDocuments()
        return snap.documents.compactMap { try? $0.data(as: Checklist.self) }
    }
    
    func deleteChecklist(id: String) async throws {
        try await db.collection("checklists").document(id).delete()
    }
    
    // MARK: - Work Request
    func createWorkRequest(_ request: WorkRequest) async throws -> String {
        let ref = try db.collection("workRequests").addDocument(from: request)
        return ref.documentID
    }
    
    func fetchWorkRequests(status: RequestStatus? = nil) async throws -> [WorkRequest] {
        var query: Query = db.collection("workRequests").order(by: "createdAt", descending: true)
        if let s = status {
            query = db.collection("workRequests")
                .whereField("status", isEqualTo: s.rawValue)
                .order(by: "createdAt", descending: true)
        }
        let snap = try await query.getDocuments()
        return snap.documents.compactMap { try? $0.data(as: WorkRequest.self) }
    }
    
    func fetchTenantRequests(tenantId: String) async throws -> [WorkRequest] {
        let snap = try await db.collection("workRequests")
            .whereField("tenantId", isEqualTo: tenantId)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        return snap.documents.compactMap { try? $0.data(as: WorkRequest.self) }
    }
    
    func updateWorkRequestStatus(id: String, status: RequestStatus, reviewedBy: String, comment: String) async throws {
        try await db.collection("workRequests").document(id).updateData([
            "status": status.rawValue,
            "reviewedBy": reviewedBy,
            "reviewComment": comment,
            "reviewedAt": FieldValue.serverTimestamp()
        ])
    }
    
    // MARK: - Work Order
    func createWorkOrder(_ order: WorkOrder) async throws -> String {
        let ref = try db.collection("workOrders").addDocument(from: order)
        return ref.documentID
    }
    
    func fetchWorkOrders(technicianId: String? = nil) async throws -> [WorkOrder] {
        var query: Query = db.collection("workOrders").order(by: "createdAt", descending: true)
        if let tid = technicianId {
            query = db.collection("workOrders")
                .whereField("technicianId", isEqualTo: tid)
                .order(by: "createdAt", descending: true)
        }
        let snap = try await query.getDocuments()
        return snap.documents.compactMap { try? $0.data(as: WorkOrder.self) }
    }
    
    func fetchTenantWorkOrders(requestIds: [String]) async throws -> [WorkOrder] {
        guard !requestIds.isEmpty else { return [] }
        let batches = stride(from: 0, to: requestIds.count, by: 10).map {
            Array(requestIds[$0..<min($0 + 10, requestIds.count)])
        }
        var orders: [WorkOrder] = []
        for batch in batches {
            let snap = try await db.collection("workOrders")
                .whereField("workRequestId", in: batch)
                .getDocuments()
            orders += snap.documents.compactMap { try? $0.data(as: WorkOrder.self) }
        }
        return orders
    }
    
    func updateWorkOrder(id: String, data: [String: Any]) async throws {
        var d = data
        d["updatedAt"] = FieldValue.serverTimestamp()
        try await db.collection("workOrders").document(id).updateData(d)
    }
    
    // MARK: - Spare Parts
    func createSparePartsRequest(_ req: SparePartsRequest) async throws -> String {
        let ref = try db.collection("sparePartsRequests").addDocument(from: req)
        return ref.documentID
    }
    
    func fetchSparePartsRequests(workOrderId: String? = nil) async throws -> [SparePartsRequest] {
        var query: Query = db.collection("sparePartsRequests").order(by: "requestedAt", descending: true)
        if let woid = workOrderId {
            query = db.collection("sparePartsRequests")
                .whereField("workOrderId", isEqualTo: woid)
                .order(by: "requestedAt", descending: true)
        }
        let snap = try await query.getDocuments()
        return snap.documents.compactMap { try? $0.data(as: SparePartsRequest.self) }
    }
    
    func updateSparePartStatus(id: String, status: String, reviewedBy: String, comment: String) async throws {
        try await db.collection("sparePartsRequests").document(id).updateData([
            "status": status,
            "reviewedBy": reviewedBy,
            "reviewComment": comment,
            "reviewedAt": FieldValue.serverTimestamp()
        ])
    }
    
    // MARK: - Notifications
    func createNotification(_ notif: AppNotification) async throws {
        try db.collection("notifications").addDocument(from: notif)
    }
    
    func fetchNotifications(userId: String) async throws -> [AppNotification] {
        let snap = try await db.collection("notifications")
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .limit(to: 50)
            .getDocuments()
        return snap.documents.compactMap { try? $0.data(as: AppNotification.self) }
    }
    
    func markNotificationRead(id: String) async throws {
        try await db.collection("notifications").document(id).updateData(["isRead": true])
    }
    
    func getNextNumber(for collection: String) async throws -> Int {
        let ref = db.collection("counters").document(collection)
        return try await db.runTransaction { transaction, _ -> Any? in
            do {
                let snap = try transaction.getDocument(ref)
                let current = snap.data()?["lastNumber"] as? Int ?? 0
                let next = current + 1
                transaction.updateData(["lastNumber": next], forDocument: ref)
                return next
            } catch {
                print("Transaction failed: \(error)")
                return 0
            }
        } as? Int ?? 0
    }
    
    // MARK: - Dashboard Stats
    func getWorkRequestCount(status: RequestStatus) async throws -> Int {
        let snap = try await db.collection("workRequests")
            .whereField("status", isEqualTo: status.rawValue)
            .getDocuments()
        return snap.count
    }
    
    func getWorkOrderCount(status: OrderStatus) async throws -> Int {
        let snap = try await db.collection("workOrders")
            .whereField("status", isEqualTo: status.rawValue)
            .getDocuments()
        return snap.count
    }
    
    func getTechnicianOrderCount(techId: String, status: OrderStatus) async throws -> Int {
        let snap = try await db.collection("workOrders")
            .whereField("technicianId", isEqualTo: techId)
            .whereField("status", isEqualTo: status.rawValue)
            .getDocuments()
        return snap.count
    }
    
    // MARK: - Real-time Listener
    func listenToNotifications(userId: String, onChange: @escaping ([AppNotification]) -> Void) -> ListenerRegistration {
        return db.collection("notifications")
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .limit(to: 30)
            .addSnapshotListener { snapshot, _ in
                guard let docs = snapshot?.documents else { return }
                let notifs = docs.compactMap { try? $0.data(as: AppNotification.self) }
                onChange(notifs)
            }
    }
    
    // MARK: - Asset with Dictionary (add this method)
    func createAssetWithDict(_ dict: [String: Any]) async throws -> String {
        let ref = try await db.collection("assets").addDocument(data: dict)
        return ref.documentID
    }

    // MARK: - Boundaries (add these methods)
    func fetchBoundaries(assetId: String) async throws -> [Boundary] {
        let snap = try await db.collection("boundaries")
            .whereField("assetId", isEqualTo: assetId)
            .getDocuments()
        return snap.documents.compactMap { try? $0.data(as: Boundary.self) }
    }

    func saveBoundary(_ boundary: Boundary) async throws -> String {
        let ref = try db.collection("boundaries").addDocument(from: boundary)
        return ref.documentID
    }

    func deleteBoundary(id: String) async throws {
        try await db.collection("boundaries").document(id).delete()
    }

    func deleteAllBoundaries(assetId: String) async throws {
        let snap = try await db.collection("boundaries")
            .whereField("assetId", isEqualTo: assetId)
            .getDocuments()
        for doc in snap.documents {
            try await doc.reference.delete()
        }
    }

    // MARK: - Update fetchAssets to handle both formats
    func fetchAssets(contractId: String? = nil) async throws -> [Asset] {
        var query: Query = db.collection("assets").order(by: "createdAt", descending: true)
        if let cid = contractId {
            query = db.collection("assets").whereField("contractId", isEqualTo: cid)
        }
        let snap = try await query.getDocuments()
        return snap.documents.compactMap { try? $0.data(as: Asset.self) }
    }
    
    // MARK: - Update user profile
        /// Updates only the supplied fields on a user document.
        /// Called from EditProfileView (ProfileViews.swift).
        func updateUserProfile(uid: String, data: [String: Any]) async throws {
            try await db.collection("users").document(uid).updateData(data)
        }
    
}

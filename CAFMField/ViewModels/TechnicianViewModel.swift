
import Foundation
import FirebaseAuth
import UIKit
import CoreLocation
import Combine
import FirebaseFirestore

@MainActor
class TechnicianViewModel: ObservableObject {
    @Published var assets: [Asset] = []
    @Published var workOrders: [WorkOrder] = []
    @Published var contracts: [Contract] = []
    @Published var sparePartsRequests: [SparePartsRequest] = []

    @Published var assignedCount = 0
    @Published var inProgressCount = 0
    @Published var completedCount = 0

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var successMessage: String?
    @Published var showSuccess = false

    private let fs = FirestoreService.shared
    private var uid: String { Auth.auth().currentUser?.uid ?? "" }

    // MARK: - Dashboard
    func loadDashboard() async {
        do {
            assignedCount = try await fs.getTechnicianOrderCount(techId: uid, status: .ASSIGNED)
            inProgressCount = try await fs.getTechnicianOrderCount(techId: uid, status: .IN_PROGRESS)
            completedCount = try await fs.getTechnicianOrderCount(techId: uid, status: .COMPLETED)
        } catch { setError(error) }
    }

    // MARK: - Contracts (for asset creation)
    func loadContracts() async {
        do { contracts = try await fs.fetchContracts() } catch { setError(error) }
    }

    // MARK: - Assets
    func loadAssets() async {
        do {
            let all = try await fs.fetchAssets()
            assets = all.filter { $0.createdBy == uid }
        } catch { setError(error) }
    }

//    func createAsset(name: String, category: String, serial: String?, notes: String?, contractId: String, contractName: String, companyId: String, companyName: String, location: CLLocationCoordinate2D) async -> String? {
//        isLoading = true
//        do {
//            let num = try await fs.getNextNumber(for: "assets")
//            let prefix = companyName.prefix(3).uppercased()
//            let catPrefix = category.prefix(3).uppercased()
//            let tag = "\(prefix)-\(catPrefix)-\(String(format: "%05d", num))"
//
//            let asset = Asset(
//                assetName: name,
//                assetTag: tag,
//                category: category,
//                serialNumber: serial,
//                notes: notes,
//                contractId: contractId,
//                contractName: contractName,
//                companyId: companyId,
//                companyName: companyName,
//                latitude: location.latitude,
//                longitude: location.longitude,
//                status: "ACTIVE",
//                createdBy: uid
//            )
//            let assetId = try await fs.createAsset(asset)
//            // Store QR data = assetId
//            try await fs.updateAssetQR(assetId: assetId, qrData: assetId)
//            await loadAssets()
//            setSuccess("Asset created: \(tag)")
//            isLoading = false
//            return assetId
//        } catch { setError(error) }
//        isLoading = false
//        return nil
//    }

    func createAsset(name: String, category: String, serial: String?, notes: String?, contractId: String, contractName: String, companyId: String, companyName: String, location: CLLocationCoordinate2D) async -> String? {
        isLoading = true
        do {
            let num = try await fs.getNextNumber(for: "assets")
            let prefix = companyName.prefix(3).uppercased()
            let catPrefix = category.prefix(3).uppercased()
            let tag = "\(prefix)-\(catPrefix)-\(String(format: "%05d", num))"
            
            let currentUser = Auth.auth().currentUser
            let technicianName = currentUser?.displayName ?? "\(currentUser?.email?.components(separatedBy: "@").first ?? "Technician")"
            
            var dict: [String: Any] = [
                "name": name,
                "assetTag": tag,
                "assetType": category,
                "contractId": contractId,
                "contractName": contractName,
                "companyId": companyId,
                "companyName": companyName,
                "latitude": location.latitude,
                "longitude": location.longitude,
                "status": "ACTIVE",
                "createdBy": uid,
                "technicianUID": uid,
                "technicianName": technicianName,
                "createdAt": FieldValue.serverTimestamp()
            ]
            if let serial = serial { dict["serialNumber"] = serial }
            if let notes = notes { dict["description"] = notes }
            
            let assetId = try await fs.createAssetWithDict(dict)
            await loadAssets()
            setSuccess("Asset created: \(tag)")
            isLoading = false
            return assetId
        } catch {
            setError(error)
            isLoading = false
            return nil
        }
    }
    
    func generateQRCode(for assetId: String) -> UIImage? {
        QRCodeService.shared.generate(from: assetId)
    }

    // MARK: - Work Orders
    func loadWorkOrders() async {
        do { workOrders = try await fs.fetchWorkOrders(technicianId: uid) } catch { setError(error) }
    }

    func captureBeforeImage(orderId: String, image: UIImage) async {
        isLoading = true
        do {
            let url = try await CloudinaryService.shared.uploadImage(image, folder: "work-orders/\(orderId)")
            try await fs.updateWorkOrder(id: orderId, data: ["beforeImageUrl": url])
            await loadWorkOrders()
            setSuccess("Before image saved")
        } catch { setError(error) }
        isLoading = false
    }

    func beginWork(order: WorkOrder, currentLocation: CLLocationCoordinate2D) async -> Bool {
        guard let orderId = order.id else { return false }
        // Check geofence
        if let asset = try? await fs.getAsset(id: order.assetId),
           let polygon = asset.polygonCoordinates, !polygon.isEmpty {
            let inside = LocationService.isPointInsidePolygon(point: currentLocation, polygon: polygon)
            if !inside {
                setError(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "You are outside the work area boundary. Move closer to the asset location to begin work."]))
                return false
            }
        }
        do {
            let now = Date()
            let created = order.createdAt?.dateValue() ?? now
            let responseMinutes = now.timeIntervalSince(created) / 60.0
            try await fs.updateWorkOrder(id: orderId, data: [
                "status": OrderStatus.IN_PROGRESS.rawValue,
                "startedAt": now,
                "responseTimeMinutes": responseMinutes
            ])
            await loadWorkOrders()
            return true
        } catch { setError(error); return false }
    }

    func toggleTaskCompletion(order: WorkOrder, taskId: String) async {
        guard let orderId = order.id else { return }
        var completions = order.taskCompletions
        if let idx = completions.firstIndex(where: { $0.id == taskId }) {
            completions[idx].completed.toggle()
            completions[idx].completedAt = completions[idx].completed ? Date() : nil
        }
        let encoded = completions.map { tc -> [String: Any] in
            var d: [String: Any] = ["id": tc.id, "title": tc.title, "completed": tc.completed]
            if let ca = tc.completedAt { d["completedAt"] = ca }
            return d
        }
        do {
            try await fs.updateWorkOrder(id: orderId, data: ["taskCompletions": encoded])
            await loadWorkOrders()
        } catch { setError(error) }
    }

    func holdWork(orderId: String, note: String) async {
        do {
            try await fs.updateWorkOrder(id: orderId, data: [
                "status": OrderStatus.ON_HOLD.rawValue,
                "holdNote": note,
                "holdStartedAt": Date()
            ])
            await loadWorkOrders()
        } catch { setError(error) }
    }

    func resumeWork(order: WorkOrder) async {
        guard let orderId = order.id, let holdStart = order.holdStartedAt else { return }
        let holdMinutes = Date().timeIntervalSince(holdStart) / 60.0
        let total = order.totalHoldTimeMinutes + holdMinutes
        do {
            try await fs.updateWorkOrder(id: orderId, data: [
                "status": OrderStatus.IN_PROGRESS.rawValue,
                "totalHoldTimeMinutes": total,
                "holdStartedAt": NSNull()
            ])
            await loadWorkOrders()
        } catch { setError(error) }
    }

    func addAfterImage(orderId: String, image: UIImage, existingUrls: [String]) async {
        isLoading = true
        do {
            let url = try await CloudinaryService.shared.uploadImage(image, folder: "work-orders/\(orderId)")
            var urls = existingUrls
            urls.append(url)
            try await fs.updateWorkOrder(id: orderId, data: ["afterImageUrls": urls])
            await loadWorkOrders()
            setSuccess("After image saved")
        } catch { setError(error) }
        isLoading = false
    }

    func saveSignature(orderId: String, signatureImage: UIImage, clientName: String, notes: String?) async {
        isLoading = true
        do {
            let url = try await CloudinaryService.shared.uploadImage(signatureImage, folder: "signatures/\(orderId)")
            try await fs.updateWorkOrder(id: orderId, data: [
                "signatureImageUrl": url,
                "clientName": clientName,
                "signatureNotes": notes ?? "",
                "signedAt": Date()
            ])
            await loadWorkOrders()
            setSuccess("Signature saved")
        } catch { setError(error) }
        isLoading = false
    }

    func completeWorkOrder(_ order: WorkOrder) async {
        guard let orderId = order.id else { return }
        isLoading = true
        do {
            let now = Date()
            let started = order.startedAt ?? now
            let totalWork = now.timeIntervalSince(started) / 60.0
            let resolution = totalWork - order.totalHoldTimeMinutes

            try await fs.updateWorkOrder(id: orderId, data: [
                "status": OrderStatus.COMPLETED.rawValue,
                "completedAt": now,
                "resolutionTimeMinutes": resolution
            ])
            try await fs.updateTechnicianAvailability(uid: uid, available: true)

            // Notify via Firestore (acts as in-app notification for supervisor + tenant)
            if let req = try? await fs.fetchWorkRequests().first(where: { $0.id == order.workRequestId }) {
                let notif = AppNotification(userId: req.tenantId, title: "Work Completed", message: "Work order \(order.orderNumber) has been completed", type: "WORK_ORDER_COMPLETED", relatedId: orderId, isRead: false)
                try await fs.createNotification(notif)
            }
            await loadWorkOrders()
            await loadDashboard()
            setSuccess("Work order completed!")
        } catch { setError(error) }
        isLoading = false
    }

    // MARK: - Spare Parts
    func requestSparePart(workOrder: WorkOrder, itemName: String, quantity: Int, notes: String?) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        do {
            let user = try await fs.getUser(uid: uid)
            let req = SparePartsRequest(
                workOrderId: workOrder.id ?? "",
                orderNumber: workOrder.orderNumber,
                technicianId: uid,
                technicianName: user?.fullName ?? "",
                itemName: itemName,
                quantity: quantity,
                notes: notes,
                status: "PENDING"
            )
            _ = try await fs.createSparePartsRequest(req)
            setSuccess("Spare parts request submitted")
        } catch { setError(error) }
    }

    func loadSparePartsRequests(workOrderId: String) async {
        do { sparePartsRequests = try await fs.fetchSparePartsRequests(workOrderId: workOrderId) } catch { setError(error) }
    }

    // MARK: - Helpers
    private func setError(_ error: Error) { errorMessage = error.localizedDescription; showError = true }
    private func setSuccess(_ msg: String) { successMessage = msg; showSuccess = true }
}

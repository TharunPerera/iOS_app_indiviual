import SwiftUI
import FirebaseCore       // ← Add this line
import FirebaseFirestore
import Foundation
import FirebaseAuth
import UIKit
import Combine
import FirebaseFirestore

@MainActor
class TenantViewModel: ObservableObject {
    @Published var workRequests: [WorkRequest] = []
    @Published var workOrders: [WorkOrder] = []
    @Published var notifications: [AppNotification] = []
    @Published var scannedAsset: Asset?

    @Published var totalRequests = 0
    @Published var approvedCount = 0
    @Published var completedOrderCount = 0

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var successMessage: String?
    @Published var showSuccess = false

    private let fs = FirestoreService.shared
    private var uid: String { Auth.auth().currentUser?.uid ?? "" }
    private var listener: Any?

    // MARK: - Dashboard
    func loadDashboard() async {
        await loadWorkRequests()
        totalRequests = workRequests.count
        approvedCount = workRequests.filter { $0.status == .APPROVED }.count
        let requestIds = workRequests.compactMap { $0.id }
        do {
            workOrders = try await fs.fetchTenantWorkOrders(requestIds: requestIds)
            completedOrderCount = workOrders.filter { $0.status == .COMPLETED }.count
        } catch { setError(error) }
    }

    func loadWorkRequests() async {
        do { workRequests = try await fs.fetchTenantRequests(tenantId: uid) } catch { setError(error) }
    }

    func loadNotifications() {
        listener = fs.listenToNotifications(userId: uid) { [weak self] notifs in
            DispatchQueue.main.async { self?.notifications = notifs }
        }
    }

    func markNotificationRead(_ notif: AppNotification) async {
        guard let id = notif.id else { return }
        try? await fs.markNotificationRead(id: id)
    }

    // MARK: - QR Scan
    func lookupAsset(byId assetId: String) async {
        isLoading = true
        do {
            scannedAsset = try await fs.getAsset(id: assetId)
            if scannedAsset == nil {
                setErrorMsg("Asset not found. Check the ID and try again.")
            }
        } catch { setError(error) }
        isLoading = false
    }

    func lookupAssetFromQRImage(_ image: UIImage) async {
        if let decoded = QRCodeService.shared.detectQRCode(in: image) {
            await lookupAsset(byId: decoded)
        } else {
            setErrorMsg("Could not read QR code from image.")
        }
    }

    // MARK: - Submit Work Request
//    func submitWorkRequest(asset: Asset?, description: String, priority: RequestPriority, images: [UIImage]) async {
//        isLoading = true
//        do {
//            let user = try await fs.getUser(uid: uid)
//            let num = try await fs.getNextNumber(for: "workRequests")
//            let reqNum = String(format: "WR-%03d", num)
//
//            var imageUrls: [String] = []
//            for img in images.prefix(2) {
//                let url = try await CloudinaryService.shared.uploadImage(img, folder: "work-requests/\(reqNum)")
//                imageUrls.append(url)
//            }
//
//            let request = WorkRequest(
//                requestNumber: reqNum,
//                tenantId: uid,
//                tenantName: user?.fullName ?? "",
//                assetId: asset?.id,
//                assetName: asset?.assetName,
//                assetTag: asset?.assetTag,
//                contractId: asset?.contractId ?? user?.contractId ?? "",
//                companyId: asset?.companyId ?? user?.companyId ?? "",
//                description: description,
//                priority: priority,
//                status: .PENDING,
//                imageUrls: imageUrls
//            )
//            _ = try await fs.createWorkRequest(request)
//            scannedAsset = nil
//            await loadWorkRequests()
//            await loadDashboard()
//            setSuccess("Request \(reqNum) submitted!")
//        } catch { setError(error) }
//        isLoading = false
//    }
    
    // MARK: - Submit Work Request
    func submitWorkRequest(asset: Asset?, description: String, priority: RequestPriority, images: [UIImage]) async {
        isLoading = true
        do {
            let user = try await fs.getUser(uid: uid)
            let num = try await fs.getNextNumber(for: "workRequests")
            let reqNum = String(format: "WR-%03d", num)

            var imageUrls: [String] = []
            for img in images.prefix(2) {
                let url = try await CloudinaryService.shared.uploadImage(img, folder: "work-requests/\(reqNum)")
                imageUrls.append(url)
            }

            let request = WorkRequest(
                requestNumber: reqNum,
                tenantId: uid,
                tenantName: user?.fullName ?? "",
                assetId: asset?.id,
                assetName: asset?.name,  // FIXED: was asset?.assetName, now asset?.name
                assetTag: asset?.assetTag,
                contractId: asset?.contractId ?? user?.contractId ?? "",
                companyId: asset?.companyId ?? user?.companyId ?? "",
                description: description,
                priority: priority,
                status: .PENDING,
                imageUrls: imageUrls
            )
            _ = try await fs.createWorkRequest(request)
            scannedAsset = nil
            await loadWorkRequests()
            await loadDashboard()
            setSuccess("Request \(reqNum) submitted!")
        } catch { setError(error) }
        isLoading = false
    }

    func workOrder(for request: WorkRequest) -> WorkOrder? {
        workOrders.first { $0.workRequestId == request.id }
    }

    // MARK: - Helpers
    private func setError(_ error: Error) { errorMessage = error.localizedDescription; showError = true }
    private func setErrorMsg(_ msg: String) { errorMessage = msg; showError = true }
    private func setSuccess(_ msg: String) { successMessage = msg; showSuccess = true }

    deinit {
        // listener removed automatically
    }
}


import Foundation
import Network
import Combine
/// Monitors network connectivity to enable offline mode for technicians.
/// When offline, work order data is served from Core Data cache.
/// When connectivity returns, pending updates are synced to Firestore.
class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")

    @Published var isConnected = true
    @Published var connectionType: NWInterface.InterfaceType?

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                self?.connectionType = path.availableInterfaces.first?.type

                // Auto-sync when coming back online
                if path.status == .satisfied {
                    Task { await self?.syncPendingUpdates() }
                }
            }
        }
        monitor.start(queue: queue)
    }

    /// Syncs any pending offline changes to Firestore
    func syncPendingUpdates() async {
        let pending = CoreDataService.shared.getPendingUpdates()
        guard !pending.isEmpty else { return }

        for update in pending {
            do {
                // Fetch current order to get latest task completions
                let orders = try await FirestoreService.shared.fetchWorkOrders()
                guard let order = orders.first(where: { $0.id == update.orderId }) else { continue }

                var completions = order.taskCompletions
                if let idx = completions.firstIndex(where: { $0.id == update.taskId }) {
                    completions[idx].completed = update.completed
                    completions[idx].completedAt = update.completed ? Date() : nil
                }

                let encoded = completions.map { tc -> [String: Any] in
                    var d: [String: Any] = ["id": tc.id, "title": tc.title, "completed": tc.completed]
                    if let ca = tc.completedAt { d["completedAt"] = ca }
                    return d
                }
                try await FirestoreService.shared.updateWorkOrder(id: update.orderId, data: ["taskCompletions": encoded])
            } catch {
                print("Sync failed for order \(update.orderId): \(error)")
                return // Stop syncing on first failure, retry later
            }
        }

        CoreDataService.shared.markAllPendingSynced()
        print("✅ Synced \(pending.count) pending updates")
    }

    deinit {
        monitor.cancel()
    }
}

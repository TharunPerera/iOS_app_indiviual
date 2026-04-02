
import Foundation
import FirebaseFirestore

/// Utility to seed Firebase with initial test data.
/// Call from a debug button or on first launch.
/// Creates counter documents required for auto-increment.
class DataSeeder {
    static let shared = DataSeeder()
    private let db = Firestore.firestore()
    private init() {}

    /// Call this once to set up counter documents
    func seedCounters() async {
        let counters = ["workRequests", "workOrders", "assets"]
        for name in counters {
            let ref = db.collection("counters").document(name)
            let doc = try? await ref.getDocument()
            if doc?.exists != true {
                try? await ref.setData(["lastNumber": 0])
                print("✅ Created counter: \(name)")
            }
        }
    }

    /// Seeds a complete demo dataset
    /// Only run ONCE. Check if data exists before running.
    func seedDemoData(supervisorId: String) async {
        // Check if already seeded
        let companies = try? await db.collection("companies").limit(to: 1).getDocuments()
        if let count = companies?.count, count > 0 {
            print("⚠️ Data already exists, skipping seed")
            return
        }

        await seedCounters()

        // 1. Create Company
        let companyRef = db.collection("companies").document()
        let companyId = companyRef.documentID
        try? await companyRef.setData([
            "companyName": "Al Futtaim Properties",
            "contactEmail": "info@alfuttaim.ae",
            "contactPhone": "+971-4-123-4567",
            "address": "Business Bay, Tower A, Dubai, UAE",
            "createdBy": supervisorId,
            "createdAt": FieldValue.serverTimestamp()
        ])
        print("✅ Company created")

        // 2. Create Contract
        let contractRef = db.collection("contracts").document()
        let contractId = contractRef.documentID
        try? await contractRef.setData([
            "contractName": "Tower A Annual Maintenance",
            "companyId": companyId,
            "companyName": "Al Futtaim Properties",
            "startDate": Calendar.current.date(byAdding: .month, value: -6, to: Date())!,
            "endDate": Calendar.current.date(byAdding: .month, value: 6, to: Date())!,
            "services": ["Electrical Systems", "Plumbing Systems", "HVAC & Mechanical"],
            "status": "ACTIVE",
            "createdBy": supervisorId,
            "createdAt": FieldValue.serverTimestamp()
        ])
        print("✅ Contract created")

        // 3. Create sample checklists
        let checklists: [(String, [String])] = [
            ("Plumbing repair checklist", [
                "Inspect pipe connections",
                "Check water pressure",
                "Test for leaks",
                "Replace damaged sections",
                "Verify water flow"
            ]),
            ("Electrical inspection checklist", [
                "Check circuit breaker panel",
                "Test all outlets with multimeter",
                "Inspect wiring insulation",
                "Verify grounding connections"
            ]),
            ("HVAC maintenance checklist", [
                "Clean or replace air filters",
                "Check refrigerant levels",
                "Inspect ductwork for leaks",
                "Test thermostat operation",
                "Clean condenser coils",
                "Check drainage lines"
            ])
        ]

        for (name, tasks) in checklists {
            let ref = db.collection("checklists").document()
            let taskMaps = tasks.enumerated().map { i, t in
                ["id": UUID().uuidString, "title": t, "order": i] as [String: Any]
            }
            try? await ref.setData([
                "name": name,
                "tasks": taskMaps,
                "createdBy": supervisorId,
                "createdAt": FieldValue.serverTimestamp()
            ])
        }
        print("✅ Checklists created")

        print("✅ Demo data seeded successfully!")
        print("ℹ️ Company ID: \(companyId)")
        print("ℹ️ Contract ID: \(contractId)")
        print("ℹ️ Now create Technician and Tenant users through the app.")
    }
}

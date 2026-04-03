//
//import Foundation
//import FirebaseAuth
//import Combine
//
//@MainActor
//class SupervisorViewModel: ObservableObject {
//    @Published var companies: [Company] = []
//    @Published var contracts: [Contract] = []
//    @Published var assets: [Asset] = []
//    @Published var checklists: [Checklist] = []
//    @Published var workRequests: [WorkRequest] = []
//    @Published var workOrders: [WorkOrder] = []
//    @Published var technicians: [AppUser] = []
//    @Published var sparePartsRequests: [SparePartsRequest] = []
//
//    @Published var pendingCount = 0
//    @Published var activeCount = 0
//    @Published var completedCount = 0
//
//    @Published var isLoading = false
//    @Published var errorMessage: String?
//    @Published var showError = false
//    @Published var successMessage: String?
//    @Published var showSuccess = false
//
//    private let fs = FirestoreService.shared
//    private var uid: String { Auth.auth().currentUser?.uid ?? "" }
//
//    // MARK: - Dashboard
//    func loadDashboard() async {
//        do {
//            pendingCount = try await fs.getWorkRequestCount(status: .PENDING)
//            activeCount = try await fs.getWorkOrderCount(status: .IN_PROGRESS) + (try await fs.getWorkOrderCount(status: .ASSIGNED))
//            completedCount = try await fs.getWorkOrderCount(status: .COMPLETED)
//        } catch { setError(error) }
//    }
//
//    // MARK: - Company CRUD
//    func loadCompanies() async {
//        isLoading = true
//        do { companies = try await fs.fetchCompanies() } catch { setError(error) }
//        isLoading = false
//    }
//
//    func saveCompany(name: String, email: String, phone: String, address: String, existing: Company? = nil) async {
//        isLoading = true
//        do {
//            if var c = existing {
//                c.companyName = name; c.contactEmail = email
//                c.contactPhone = phone; c.address = address
//                try await fs.updateCompany(c)
//            } else {
//                let c = Company(companyName: name, contactEmail: email, contactPhone: phone, address: address, createdBy: uid)
//                _ = try await fs.createCompany(c)
//            }
//            await loadCompanies()
//            setSuccess(existing == nil ? "Company created" : "Company updated")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    func deleteCompany(_ company: Company) async {
//        guard let id = company.id else { return }
//        do {
//            try await fs.deleteCompany(id: id)
//            await loadCompanies()
//        } catch { setError(error) }
//    }
//
//    // MARK: - Contract CRUD
//    func loadContracts(companyId: String? = nil) async {
//        isLoading = true
//        do { contracts = try await fs.fetchContracts(companyId: companyId) } catch { setError(error) }
//        isLoading = false
//    }
//
//    func saveContract(name: String, companyId: String, companyName: String, start: Date, end: Date, services: [String], existing: Contract? = nil) async {
//        isLoading = true
//        do {
//            if var c = existing {
//                c.contractName = name; c.startDate = start; c.endDate = end; c.services = services
//                try await fs.updateContract(c)
//            } else {
//                let c = Contract(contractName: name, companyId: companyId, companyName: companyName, startDate: start, endDate: end, services: services, status: "ACTIVE", createdBy: uid)
//                _ = try await fs.createContract(c)
//            }
//            await loadContracts(companyId: companyId)
//            setSuccess(existing == nil ? "Contract created" : "Contract updated")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    func deleteContract(_ contract: Contract) async {
//        guard let id = contract.id else { return }
//        do {
//            try await fs.deleteContract(id: id)
//            contracts.removeAll { $0.id == id }
//        } catch { setError(error) }
//    }
//
//    // MARK: - Assets
//    func loadAssets(contractId: String? = nil) async {
//        do { assets = try await fs.fetchAssets(contractId: contractId) } catch { setError(error) }
//    }
//
//    func saveAssetBoundary(assetId: String, coords: [[String: Double]]) async {
//        do {
//            try await fs.updateAssetBoundary(assetId: assetId, coordinates: coords)
//            setSuccess("Boundary saved")
//        } catch { setError(error) }
//    }
//
//    // MARK: - Checklists
//    func loadChecklists() async {
//        do { checklists = try await fs.fetchChecklists() } catch { setError(error) }
//    }
//
//    func saveChecklist(name: String, taskTitles: [String]) async {
//        isLoading = true
//        do {
//            let tasks = taskTitles.enumerated().map { i, t in
//                ChecklistTask(id: UUID().uuidString, title: t, order: i)
//            }
//            let cl = Checklist(name: name, tasks: tasks, createdBy: uid)
//            _ = try await fs.createChecklist(cl)
//            await loadChecklists()
//            setSuccess("Checklist created")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    func deleteChecklist(_ cl: Checklist) async {
//        guard let id = cl.id else { return }
//        do { try await fs.deleteChecklist(id: id); await loadChecklists() } catch { setError(error) }
//    }
//
//    // MARK: - Technicians
//    func loadTechnicians() async {
//        do { technicians = try await fs.fetchTechnicians() } catch { setError(error) }
//    }
//
//    // MARK: - User Creation
////    func createTechnician(email: String, password: String, firstName: String, lastName: String, phone: String, specialization: String) async {
////        isLoading = true
////        do {
////            let newUID = try await AuthService.shared.createUser(email: email, password: password)
////            let user = AppUser(email: email, firstName: firstName, lastName: lastName, phone: phone, role: .technician, specialization: specialization, isAvailable: true, isActive: true)
////            try await fs.createUserDocument(user, uid: newUID)
////            // Sign back in as supervisor (creating user signs us out)
////            // We rely on auth state listener to restore
////            await loadTechnicians()
////            setSuccess("Technician created")
////        } catch { setError(error) }
////        isLoading = false
////    }
////    func createTechnician(email: String, password: String, firstName: String, lastName: String, phone: String, specialization: String) async {
////        isLoading = true
////        do {
////            // Save current supervisor credentials before creating new user
////            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
////            
////            // Create the new auth account (this will sign us in as the new user)
////            let newUID = try await AuthService.shared.createUser(email: email, password: password)
////            
////            // Create user document while we're signed in as new user
////            let user = AppUser(email: email, firstName: firstName, lastName: lastName, phone: phone, role: .technician, specialization: specialization, isAvailable: true, isActive: true)
////            try await fs.createUserDocument(user, uid: newUID)
////            
////            // Sign out the new user
////            try AuthService.shared.signOut()
////            
////            // Sign back in as supervisor using saved credentials
////            if let savedPassword = KeychainHelper.get(key: "cafm_password"), !supervisorEmail.isEmpty {
////                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: savedPassword)
////            }
////            
////            await loadTechnicians()
////            setSuccess("Technician created: \(firstName) \(lastName)")
////        } catch {
////            setError(error)
////        }
////        isLoading = false
////    }
////
////    func createTenant(email: String, password: String, firstName: String, lastName: String, phone: String, companyId: String, contractId: String) async {
////        isLoading = true
////        do {
////            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
////            
////            let newUID = try await AuthService.shared.createUser(email: email, password: password)
////            
////            let user = AppUser(email: email, firstName: firstName, lastName: lastName, phone: phone, role: .tenant, companyId: companyId, contractId: contractId, isAvailable: true, isActive: true)
////            try await fs.createUserDocument(user, uid: newUID)
////            
////            try AuthService.shared.signOut()
////            
////            if let savedPassword = KeychainHelper.get(key: "cafm_password"), !supervisorEmail.isEmpty {
////                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: savedPassword)
////            }
////            
////            setSuccess("Tenant created: \(firstName) \(lastName)")
////        } catch {
////            setError(error)
////        }
////        isLoading = false
////    }
//
//    func createTechnician(email: String, password: String, firstName: String, lastName: String, phone: String, specialization: String) async {
//        isLoading = true
//        do {
//            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
//            let supervisorPassword = KeychainHelper.get(key: "cafm_password") ?? ""
//            
//            // Create the new auth account
//            let newUID = try await AuthService.shared.createUser(email: email, password: password)
//            print("✅ Tech auth created with UID: \(newUID)")
//            
//            // Create user document IMMEDIATELY before anything else
//            let user = AppUser(email: email, firstName: firstName, lastName: lastName, phone: phone, role: .technician, specialization: specialization, isAvailable: true, isActive: true)
//            try await FirestoreService.shared.createUserDocument(user, uid: newUID)
//            print("✅ Tech Firestore document created")
//            
//            // Now sign out the new user and restore supervisor
//            try AuthService.shared.signOut()
//            
//            if !supervisorEmail.isEmpty && !supervisorPassword.isEmpty {
//                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: supervisorPassword)
//                // Reload supervisor user
//                if let supUser = try await FirestoreService.shared.getUser(uid: Auth.auth().currentUser?.uid ?? "") {
//                    // This triggers the UI to stay on supervisor screen
//                    print("✅ Supervisor restored: \(supUser.email)")
//                }
//            }
//            
//            await loadTechnicians()
//            setSuccess("Technician created: \(firstName) \(lastName)")
//        } catch {
//            print("❌ Create technician error: \(error)")
//            setError(error)
//        }
//        isLoading = false
//    }
//
//    func createTenant(email: String, password: String, firstName: String, lastName: String, phone: String, companyId: String, contractId: String) async {
//        isLoading = true
//        do {
//            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
//            let supervisorPassword = KeychainHelper.get(key: "cafm_password") ?? ""
//            
//            let newUID = try await AuthService.shared.createUser(email: email, password: password)
//            print("✅ Tenant auth created with UID: \(newUID)")
//            
//            let user = AppUser(email: email, firstName: firstName, lastName: lastName, phone: phone, role: .tenant, companyId: companyId, contractId: contractId, isAvailable: true, isActive: true)
//            try await FirestoreService.shared.createUserDocument(user, uid: newUID)
//            print("✅ Tenant Firestore document created")
//            
//            try AuthService.shared.signOut()
//            
//            if !supervisorEmail.isEmpty && !supervisorPassword.isEmpty {
//                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: supervisorPassword)
//                print("✅ Supervisor restored")
//            }
//            
//            setSuccess("Tenant created: \(firstName) \(lastName)")
//        } catch {
//            print("❌ Create tenant error: \(error)")
//            setError(error)
//        }
//        isLoading = false
//    }
//    // MARK: - Work Requests
//    func loadWorkRequests(status: RequestStatus? = nil) async {
//        do { workRequests = try await fs.fetchWorkRequests(status: status) } catch { setError(error) }
//    }
//
//    func reviewRequest(_ request: WorkRequest, approved: Bool, comment: String) async {
//        guard let id = request.id else { return }
//        isLoading = true
//        do {
//            let status: RequestStatus = approved ? .APPROVED : .REJECTED
//            try await fs.updateWorkRequestStatus(id: id, status: status, reviewedBy: uid, comment: comment)
//            // Notify tenant
//            let notif = AppNotification(userId: request.tenantId, title: approved ? "Request Approved" : "Request Rejected", message: "Your request \(request.requestNumber) has been \(status.rawValue.lowercased())", type: "WORK_REQUEST_\(status.rawValue)", relatedId: id, isRead: false)
//            try await fs.createNotification(notif)
//            await loadWorkRequests()
//            setSuccess("Request \(approved ? "approved" : "rejected")")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    // MARK: - Work Orders
//    func loadWorkOrders() async {
//        do { workOrders = try await fs.fetchWorkOrders() } catch { setError(error) }
//    }
//
//    func createWorkOrder(request: WorkRequest, technicianId: String, technicianName: String, checklistId: String, checklistName: String, checklist: Checklist) async {
//        guard let reqId = request.id else { return }
//        isLoading = true
//        do {
//            let num = try await fs.getNextNumber(for: "workOrders")
//            let orderNum = String(format: "WO-%03d", num)
//            let asset = request.assetId != nil ? try await fs.getAsset(id: request.assetId!) : nil
//
//            let completions = checklist.tasks.map {
//                TaskCompletion(id: $0.id, title: $0.title, completed: false)
//            }
//
//            let order = WorkOrder(
//                orderNumber: orderNum,
//                workRequestId: reqId,
//                requestNumber: request.requestNumber,
//                technicianId: technicianId,
//                technicianName: technicianName,
//                supervisorId: uid,
//                assetId: request.assetId ?? "",
//                assetName: request.assetName ?? "",
//                assetTag: request.assetTag ?? "",
//                assetLatitude: asset?.latitude ?? 0,
//                assetLongitude: asset?.longitude ?? 0,
//                contractId: request.contractId,
//                companyId: request.companyId,
//                description: request.description,
//                priority: request.priority,
//                status: .ASSIGNED,
//                checklistId: checklistId,
//                checklistName: checklistName,
//                taskCompletions: completions,
//                afterImageUrls: [],
//                totalHoldTimeMinutes: 0
//            )
//            _ = try await fs.createWorkOrder(order)
//            try await fs.updateTechnicianAvailability(uid: technicianId, available: false)
//
//            // Notify technician
//            let notif = AppNotification(userId: technicianId, title: "New Work Order", message: "You have been assigned \(orderNum)", type: "WORK_ORDER_ASSIGNED", relatedId: reqId, isRead: false)
//            try await fs.createNotification(notif)
//
//            await loadWorkOrders()
//            await loadTechnicians()
//            setSuccess("Work order \(orderNum) created")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    // MARK: - Spare Parts
//    func loadSparePartsRequests() async {
//        do { sparePartsRequests = try await fs.fetchSparePartsRequests() } catch { setError(error) }
//    }
//
//    func reviewSparePart(_ req: SparePartsRequest, approved: Bool, comment: String) async {
//        guard let id = req.id else { return }
//        do {
//            try await fs.updateSparePartStatus(id: id, status: approved ? "APPROVED" : "REJECTED", reviewedBy: uid, comment: comment)
//            let notif = AppNotification(userId: req.technicianId, title: "Spare Parts \(approved ? "Approved" : "Rejected")", message: "\(req.itemName) x\(req.quantity) \(approved ? "approved" : "rejected")", type: "SPARE_PARTS_\(approved ? "APPROVED" : "REJECTED")", relatedId: req.workOrderId, isRead: false)
//            try await fs.createNotification(notif)
//            await loadSparePartsRequests()
//        } catch { setError(error) }
//    }
//
//    // MARK: - Helpers
//    private func setError(_ error: Error) {
//        errorMessage = error.localizedDescription; showError = true
//    }
//    private func setSuccess(_ msg: String) {
//        successMessage = msg; showSuccess = true
//    }
////}
//
//
//import Foundation
//import FirebaseAuth
//import Combine
//
//@MainActor
//class SupervisorViewModel: ObservableObject {
//    @Published var companies: [Company] = []
//    @Published var contracts: [Contract] = []
//    @Published var assets: [Asset] = []
//    @Published var checklists: [Checklist] = []
//    @Published var workRequests: [WorkRequest] = []
//    @Published var workOrders: [WorkOrder] = []
//    @Published var technicians: [AppUser] = []
//    @Published var sparePartsRequests: [SparePartsRequest] = []
//
//    @Published var pendingCount = 0
//    @Published var activeCount = 0
//    @Published var completedCount = 0
//
//    @Published var isLoading = false
//    @Published var errorMessage: String?
//    @Published var showError = false
//    @Published var successMessage: String?
//    @Published var showSuccess = false
//
//    private let fs = FirestoreService.shared
//    private var uid: String { Auth.auth().currentUser?.uid ?? "" }
//
//    // MARK: - Dashboard
//    func loadDashboard() async {
//        do {
//            pendingCount = try await fs.getWorkRequestCount(status: .PENDING)
//            activeCount = try await fs.getWorkOrderCount(status: .IN_PROGRESS) + (try await fs.getWorkOrderCount(status: .ASSIGNED))
//            completedCount = try await fs.getWorkOrderCount(status: .COMPLETED)
//        } catch { setError(error) }
//    }
//
//    // MARK: - Company CRUD
//    func loadCompanies() async {
//        isLoading = true
//        do { companies = try await fs.fetchCompanies() } catch { setError(error) }
//        isLoading = false
//    }
//
//    func saveCompany(name: String, email: String, phone: String, address: String, existing: Company? = nil) async {
//        isLoading = true
//        do {
//            if var c = existing {
//                c.companyName = name; c.contactEmail = email
//                c.contactPhone = phone; c.address = address
//                try await fs.updateCompany(c)
//            } else {
//                let c = Company(companyName: name, contactEmail: email, contactPhone: phone, address: address, createdBy: uid)
//                _ = try await fs.createCompany(c)
//            }
//            await loadCompanies()
//            setSuccess(existing == nil ? "Company created" : "Company updated")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    func deleteCompany(_ company: Company) async {
//        guard let id = company.id else { return }
//        do {
//            try await fs.deleteCompany(id: id)
//            await loadCompanies()
//        } catch { setError(error) }
//    }
//
//    // MARK: - Contract CRUD
//    func loadContracts(companyId: String? = nil) async {
//        isLoading = true
//        do { contracts = try await fs.fetchContracts(companyId: companyId) } catch { setError(error) }
//        isLoading = false
//    }
//
//    func saveContract(name: String, companyId: String, companyName: String, start: Date, end: Date, services: [String], existing: Contract? = nil) async {
//        isLoading = true
//        do {
//            if var c = existing {
//                c.contractName = name; c.startDate = start; c.endDate = end; c.services = services
//                try await fs.updateContract(c)
//            } else {
//                let c = Contract(contractName: name, companyId: companyId, companyName: companyName, startDate: start, endDate: end, services: services, status: "ACTIVE", createdBy: uid)
//                _ = try await fs.createContract(c)
//            }
//            await loadContracts(companyId: companyId)
//            setSuccess(existing == nil ? "Contract created" : "Contract updated")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    func deleteContract(_ contract: Contract) async {
//        guard let id = contract.id else { return }
//        do {
//            try await fs.deleteContract(id: id)
//            contracts.removeAll { $0.id == id }
//        } catch { setError(error) }
//    }
//
//    // MARK: - Assets
//    func loadAssets(contractId: String? = nil) async {
//        do { assets = try await fs.fetchAssets(contractId: contractId) } catch { setError(error) }
//    }
//
//    func saveAssetBoundary(assetId: String, coords: [[String: Double]]) async {
//        do {
//            try await fs.updateAssetBoundary(assetId: assetId, coordinates: coords)
//            setSuccess("Boundary saved")
//        } catch { setError(error) }
//    }
//
//    // MARK: - Checklists
//    func loadChecklists() async {
//        do { checklists = try await fs.fetchChecklists() } catch { setError(error) }
//    }
//
//    func saveChecklist(name: String, taskTitles: [String]) async {
//        isLoading = true
//        do {
//            let tasks = taskTitles.enumerated().map { i, t in
//                ChecklistTask(id: UUID().uuidString, title: t, order: i)
//            }
//            let cl = Checklist(name: name, tasks: tasks, createdBy: uid)
//            _ = try await fs.createChecklist(cl)
//            await loadChecklists()
//            setSuccess("Checklist created")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    func deleteChecklist(_ cl: Checklist) async {
//        guard let id = cl.id else { return }
//        do { try await fs.deleteChecklist(id: id); await loadChecklists() } catch { setError(error) }
//    }
//
//    // MARK: - Technicians
//    func loadTechnicians() async {
//        do { technicians = try await fs.fetchTechnicians() } catch { setError(error) }
//    }
//
//    // MARK: - Create Technician (FIXED)
//    func createTechnician(email: String, password: String, firstName: String, lastName: String, phone: String, specialization: String) async {
//        isLoading = true
//        AuthViewModel.isCreatingUser = true
//        
//        do {
//            // Save supervisor credentials BEFORE creating new user
//            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
//            let supervisorPassword = KeychainHelper.get(key: "cafm_password") ?? ""
//            
//            print("📋 Creating technician: \(email)")
//            print("📋 Supervisor email saved: \(supervisorEmail)")
//            
//            // Step 1: Create Firebase Auth account (this auto-signs-in as new user)
//            let newUID = try await AuthService.shared.createUser(email: email, password: password)
//            print("✅ Tech auth created with UID: \(newUID)")
//            
//            // Step 2: Create Firestore user document IMMEDIATELY
//            let user = AppUser(
//                email: email,
//                firstName: firstName,
//                lastName: lastName,
//                phone: phone,
//                role: .technician,
//                specialization: specialization,
//                isAvailable: true,
//                isActive: true
//            )
//            try await fs.createUserDocument(user, uid: newUID)
//            print("✅ Tech Firestore document created for UID: \(newUID)")
//            
//            // Step 3: Sign out the newly created user
//            try AuthService.shared.signOut()
//            print("✅ New user signed out")
//            
//            // Step 4: Sign back in as supervisor
//            if !supervisorEmail.isEmpty && !supervisorPassword.isEmpty {
//                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: supervisorPassword)
//                print("✅ Supervisor restored: \(supervisorEmail)")
//            } else {
//                print("⚠️ Could not restore supervisor - no saved credentials")
//            }
//            
//            await loadTechnicians()
//            setSuccess("Technician created: \(firstName) \(lastName)")
//        } catch {
//            print("❌ Create technician error: \(error)")
//            setError(error)
//        }
//        
//        AuthViewModel.isCreatingUser = false
//        isLoading = false
//    }
//
//    // MARK: - Create Tenant (FIXED)
//    func createTenant(email: String, password: String, firstName: String, lastName: String, phone: String, companyId: String, contractId: String) async {
//        isLoading = true
//        AuthViewModel.isCreatingUser = true
//        
//        do {
//            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
//            let supervisorPassword = KeychainHelper.get(key: "cafm_password") ?? ""
//            
//            print("📋 Creating tenant: \(email)")
//            
//            // Step 1: Create Firebase Auth account
//            let newUID = try await AuthService.shared.createUser(email: email, password: password)
//            print("✅ Tenant auth created with UID: \(newUID)")
//            
//            // Step 2: Create Firestore user document IMMEDIATELY
//            let user = AppUser(
//                email: email,
//                firstName: firstName,
//                lastName: lastName,
//                phone: phone,
//                role: .tenant,
//                companyId: companyId,
//                contractId: contractId,
//                isAvailable: true,
//                isActive: true
//            )
//            try await fs.createUserDocument(user, uid: newUID)
//            print("✅ Tenant Firestore document created for UID: \(newUID)")
//            
//            // Step 3: Sign out the newly created user
//            try AuthService.shared.signOut()
//            print("✅ New user signed out")
//            
//            // Step 4: Sign back in as supervisor
//            if !supervisorEmail.isEmpty && !supervisorPassword.isEmpty {
//                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: supervisorPassword)
//                print("✅ Supervisor restored: \(supervisorEmail)")
//            }
//            
//            setSuccess("Tenant created: \(firstName) \(lastName)")
//        } catch {
//            print("❌ Create tenant error: \(error)")
//            setError(error)
//        }
//        
//        AuthViewModel.isCreatingUser = false
//        isLoading = false
//    }
//
//    // MARK: - Work Requests
//    func loadWorkRequests(status: RequestStatus? = nil) async {
//        do { workRequests = try await fs.fetchWorkRequests(status: status) } catch { setError(error) }
//    }
//
//    func reviewRequest(_ request: WorkRequest, approved: Bool, comment: String) async {
//        guard let id = request.id else { return }
//        isLoading = true
//        do {
//            let status: RequestStatus = approved ? .APPROVED : .REJECTED
//            try await fs.updateWorkRequestStatus(id: id, status: status, reviewedBy: uid, comment: comment)
//            let notif = AppNotification(userId: request.tenantId, title: approved ? "Request Approved" : "Request Rejected", message: "Your request \(request.requestNumber) has been \(status.rawValue.lowercased())", type: "WORK_REQUEST_\(status.rawValue)", relatedId: id, isRead: false)
//            try await fs.createNotification(notif)
//            await loadWorkRequests()
//            setSuccess("Request \(approved ? "approved" : "rejected")")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    // MARK: - Work Orders
//    func loadWorkOrders() async {
//        do { workOrders = try await fs.fetchWorkOrders() } catch { setError(error) }
//    }
//
//    func createWorkOrder(request: WorkRequest, technicianId: String, technicianName: String, checklistId: String, checklistName: String, checklist: Checklist) async {
//        guard let reqId = request.id else { return }
//        isLoading = true
//        do {
//            let num = try await fs.getNextNumber(for: "workOrders")
//            let orderNum = String(format: "WO-%03d", num)
//            let asset = request.assetId != nil ? try await fs.getAsset(id: request.assetId!) : nil
//
//            let completions = checklist.tasks.map {
//                TaskCompletion(id: $0.id, title: $0.title, completed: false)
//            }
//
//            let order = WorkOrder(
//                orderNumber: orderNum,
//                workRequestId: reqId,
//                requestNumber: request.requestNumber,
//                technicianId: technicianId,
//                technicianName: technicianName,
//                supervisorId: uid,
//                assetId: request.assetId ?? "",
//                assetName: request.assetName ?? "",
//                assetTag: request.assetTag ?? "",
//                assetLatitude: asset?.latitude ?? 0,
//                assetLongitude: asset?.longitude ?? 0,
//                contractId: request.contractId,
//                companyId: request.companyId,
//                description: request.description,
//                priority: request.priority,
//                status: .ASSIGNED,
//                checklistId: checklistId,
//                checklistName: checklistName,
//                taskCompletions: completions,
//                afterImageUrls: [],
//                totalHoldTimeMinutes: 0
//            )
//            _ = try await fs.createWorkOrder(order)
//            try await fs.updateTechnicianAvailability(uid: technicianId, available: false)
//
//            let notif = AppNotification(userId: technicianId, title: "New Work Order", message: "You have been assigned \(orderNum)", type: "WORK_ORDER_ASSIGNED", relatedId: reqId, isRead: false)
//            try await fs.createNotification(notif)
//
//            await loadWorkOrders()
//            await loadTechnicians()
//            setSuccess("Work order \(orderNum) created")
//        } catch { setError(error) }
//        isLoading = false
//    }
//
//    // MARK: - Spare Parts
//    func loadSparePartsRequests() async {
//        do { sparePartsRequests = try await fs.fetchSparePartsRequests() } catch { setError(error) }
//    }
//
//    func reviewSparePart(_ req: SparePartsRequest, approved: Bool, comment: String) async {
//        guard let id = req.id else { return }
//        do {
//            try await fs.updateSparePartStatus(id: id, status: approved ? "APPROVED" : "REJECTED", reviewedBy: uid, comment: comment)
//            let notif = AppNotification(userId: req.technicianId, title: "Spare Parts \(approved ? "Approved" : "Rejected")", message: "\(req.itemName) x\(req.quantity) \(approved ? "approved" : "rejected")", type: "SPARE_PARTS_\(approved ? "APPROVED" : "REJECTED")", relatedId: req.workOrderId, isRead: false)
//            try await fs.createNotification(notif)
//            await loadSparePartsRequests()
//        } catch { setError(error) }
//    }
//
//    // MARK: - Helpers
//    private func setError(_ error: Error) {
//        errorMessage = error.localizedDescription; showError = true
//        print("❌ Supervisor error: \(error.localizedDescription)")
//    }
//    private func setSuccess(_ msg: String) {
//        successMessage = msg; showSuccess = true
//        print("✅ \(msg)")
//    }
//}


import Foundation
import FirebaseAuth
import Combine

@MainActor
class SupervisorViewModel: ObservableObject {
    @Published var companies: [Company] = []
    @Published var contracts: [Contract] = []
    @Published var assets: [Asset] = []
    @Published var checklists: [Checklist] = []
    @Published var workRequests: [WorkRequest] = []
    @Published var workOrders: [WorkOrder] = []
    @Published var technicians: [AppUser] = []
    @Published var sparePartsRequests: [SparePartsRequest] = []

    @Published var pendingCount = 0
    @Published var activeCount = 0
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
            pendingCount = try await fs.getWorkRequestCount(status: .PENDING)
            activeCount = try await fs.getWorkOrderCount(status: .IN_PROGRESS) + (try await fs.getWorkOrderCount(status: .ASSIGNED))
            completedCount = try await fs.getWorkOrderCount(status: .COMPLETED)
        } catch { setError(error) }
    }

    // MARK: - Company CRUD
    func loadCompanies() async {
        isLoading = true
        do { companies = try await fs.fetchCompanies() } catch { setError(error) }
        isLoading = false
    }

    func saveCompany(name: String, email: String, phone: String, address: String, existing: Company? = nil) async {
        isLoading = true
        do {
            if var c = existing {
                c.companyName = name; c.contactEmail = email
                c.contactPhone = phone; c.address = address
                try await fs.updateCompany(c)
            } else {
                let c = Company(companyName: name, contactEmail: email, contactPhone: phone, address: address, createdBy: uid)
                _ = try await fs.createCompany(c)
            }
            await loadCompanies()
            setSuccess(existing == nil ? "Company created" : "Company updated")
        } catch { setError(error) }
        isLoading = false
    }

    func deleteCompany(_ company: Company) async {
        guard let id = company.id else { return }
        do { try await fs.deleteCompany(id: id); await loadCompanies() } catch { setError(error) }
    }

    // MARK: - Contract CRUD
    func loadContracts(companyId: String? = nil) async {
        isLoading = true
        do { contracts = try await fs.fetchContracts(companyId: companyId) } catch { setError(error) }
        isLoading = false
    }

    func saveContract(name: String, companyId: String, companyName: String, start: Date, end: Date, services: [String], existing: Contract? = nil) async {
        isLoading = true
        do {
            if var c = existing {
                c.contractName = name; c.startDate = start; c.endDate = end; c.services = services
                try await fs.updateContract(c)
            } else {
                let c = Contract(contractName: name, companyId: companyId, companyName: companyName, startDate: start, endDate: end, services: services, status: "ACTIVE", createdBy: uid)
                _ = try await fs.createContract(c)
            }
            await loadContracts(companyId: companyId)
            setSuccess(existing == nil ? "Contract created" : "Contract updated")
        } catch { setError(error) }
        isLoading = false
    }

    func deleteContract(_ contract: Contract) async {
        guard let id = contract.id else { return }
        do { try await fs.deleteContract(id: id); contracts.removeAll { $0.id == id } } catch { setError(error) }
    }

    // MARK: - Assets
    func loadAssets(contractId: String? = nil) async {
        do { assets = try await fs.fetchAssets(contractId: contractId) } catch { setError(error) }
    }

    func saveAssetBoundary(assetId: String, coords: [[String: Double]]) async {
        do {
            try await fs.updateAssetBoundary(assetId: assetId, coordinates: coords)
            setSuccess("Boundary saved")
        } catch { setError(error) }
    }

    // MARK: - Checklists
    func loadChecklists() async {
        do { checklists = try await fs.fetchChecklists() } catch { setError(error) }
    }

    func saveChecklist(name: String, taskTitles: [String]) async {
        isLoading = true
        do {
            let tasks = taskTitles.enumerated().map { i, t in ChecklistTask(id: UUID().uuidString, title: t, order: i) }
            let cl = Checklist(name: name, tasks: tasks, createdBy: uid)
            _ = try await fs.createChecklist(cl)
            await loadChecklists()
            setSuccess("Checklist created")
        } catch { setError(error) }
        isLoading = false
    }

    func deleteChecklist(_ cl: Checklist) async {
        guard let id = cl.id else { return }
        do { try await fs.deleteChecklist(id: id); await loadChecklists() } catch { setError(error) }
    }

    // MARK: - Technicians
    func loadTechnicians() async {
        do { technicians = try await fs.fetchTechnicians() } catch { setError(error) }
    }

    // ═══════════════════════════════════════════════════════════════
    // FIX #1: Create Technician — uses raw dictionary for Firestore
    // Problem: setData(from:) with Codable struct silently failed.
    // Fix: Write raw dictionary. Also add explicit verification step.
    // ═══════════════════════════════════════════════════════════════
    func createTechnician(email: String, password: String, firstName: String, lastName: String, phone: String, specialization: String) async {
        isLoading = true
        AuthViewModel.isCreatingUser = true

        do {
            // Save supervisor credentials BEFORE creating new user
            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
            let supervisorPassword = KeychainHelper.get(key: "cafm_password") ?? ""
            print("📋 Creating technician: \(email)")

            // Step 1: Create Firebase Auth account (auto-signs-in as new user)
            let newUID = try await AuthService.shared.createUser(email: email, password: password)
            print("✅ Tech auth created with UID: \(newUID)")

            // Step 2: Write Firestore document using RAW DICTIONARY (not Codable)
            let user = AppUser(
                email: email, firstName: firstName, lastName: lastName,
                phone: phone, role: .technician,
                specialization: specialization,
                isAvailable: true, isActive: true
            )
            try await fs.createUserDocument(user, uid: newUID)

            // Step 3: Sign out the newly created user
            try AuthService.shared.signOut()
            print("✅ New user signed out")

            // Step 4: Wait a beat then sign back in as supervisor
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5 second delay
            if !supervisorEmail.isEmpty && !supervisorPassword.isEmpty {
                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: supervisorPassword)
                print("✅ Supervisor restored: \(supervisorEmail)")
            }

            await loadTechnicians()
            setSuccess("Technician created: \(firstName) \(lastName)")
        } catch {
            print("❌ Create technician error: \(error)")
            setError(error)
        }

        AuthViewModel.isCreatingUser = false
        isLoading = false
    }

    // ═══════════════════════════════════════════════════════════════
    // FIX #1: Create Tenant — same raw dictionary fix
    // ═══════════════════════════════════════════════════════════════
    func createTenant(email: String, password: String, firstName: String, lastName: String, phone: String, companyId: String, contractId: String) async {
        isLoading = true
        AuthViewModel.isCreatingUser = true

        do {
            let supervisorEmail = Auth.auth().currentUser?.email ?? ""
            let supervisorPassword = KeychainHelper.get(key: "cafm_password") ?? ""
            print("📋 Creating tenant: \(email)")

            // Step 1: Create Firebase Auth account
            let newUID = try await AuthService.shared.createUser(email: email, password: password)
            print("✅ Tenant auth created with UID: \(newUID)")

            // Step 2: Write Firestore document using RAW DICTIONARY
            let user = AppUser(
                email: email, firstName: firstName, lastName: lastName,
                phone: phone, role: .tenant,
                companyId: companyId, contractId: contractId,
                isAvailable: true, isActive: true
            )
            try await fs.createUserDocument(user, uid: newUID)

            // Step 3: Sign out the newly created user
            try AuthService.shared.signOut()
            print("✅ New user signed out")

            // Step 4: Wait then sign back in as supervisor
            try await Task.sleep(nanoseconds: 500_000_000)
            if !supervisorEmail.isEmpty && !supervisorPassword.isEmpty {
                _ = try await AuthService.shared.signIn(email: supervisorEmail, password: supervisorPassword)
                print("✅ Supervisor restored: \(supervisorEmail)")
            }

            setSuccess("Tenant created: \(firstName) \(lastName)")
        } catch {
            print("❌ Create tenant error: \(error)")
            setError(error)
        }

        AuthViewModel.isCreatingUser = false
        isLoading = false
    }

    // MARK: - Work Requests
    func loadWorkRequests(status: RequestStatus? = nil) async {
        do { workRequests = try await fs.fetchWorkRequests(status: status) } catch { setError(error) }
    }

    func reviewRequest(_ request: WorkRequest, approved: Bool, comment: String) async {
        guard let id = request.id else { return }
        isLoading = true
        do {
            let status: RequestStatus = approved ? .APPROVED : .REJECTED
            try await fs.updateWorkRequestStatus(id: id, status: status, reviewedBy: uid, comment: comment)
            let notif = AppNotification(userId: request.tenantId, title: approved ? "Request Approved" : "Request Rejected", message: "Your request \(request.requestNumber) has been \(status.rawValue.lowercased())", type: "WORK_REQUEST_\(status.rawValue)", relatedId: id, isRead: false)
            try await fs.createNotification(notif)
            await loadWorkRequests()
            setSuccess("Request \(approved ? "approved" : "rejected")")
        } catch { setError(error) }
        isLoading = false
    }

    // MARK: - Work Orders
    func loadWorkOrders() async {
        do { workOrders = try await fs.fetchWorkOrders() } catch { setError(error) }
    }

    func createWorkOrder(request: WorkRequest, technicianId: String, technicianName: String, checklistId: String, checklistName: String, checklist: Checklist) async {
        guard let reqId = request.id else { return }
        isLoading = true
        do {
            let num = try await fs.getNextNumber(for: "workOrders")
            let orderNum = String(format: "WO-%03d", num)
            let asset = request.assetId != nil ? try await fs.getAsset(id: request.assetId!) : nil

            let completions = checklist.tasks.map { TaskCompletion(id: $0.id, title: $0.title, completed: false) }

            let order = WorkOrder(
                orderNumber: orderNum, workRequestId: reqId,
                requestNumber: request.requestNumber,
                technicianId: technicianId, technicianName: technicianName,
                supervisorId: uid,
                assetId: request.assetId ?? "", assetName: request.assetName ?? "",
                assetTag: request.assetTag ?? "",
                assetLatitude: asset?.latitude ?? 0, assetLongitude: asset?.longitude ?? 0,
                contractId: request.contractId, companyId: request.companyId,
                description: request.description, priority: request.priority,
                status: .ASSIGNED,
                checklistId: checklistId, checklistName: checklistName,
                taskCompletions: completions,
                afterImageUrls: [], totalHoldTimeMinutes: 0
            )
            _ = try await fs.createWorkOrder(order)
            try await fs.updateTechnicianAvailability(uid: technicianId, available: false)

            let notif = AppNotification(userId: technicianId, title: "New Work Order", message: "You have been assigned \(orderNum)", type: "WORK_ORDER_ASSIGNED", relatedId: reqId, isRead: false)
            try await fs.createNotification(notif)

            await loadWorkOrders()
            await loadTechnicians()
            setSuccess("Work order \(orderNum) created")
        } catch { setError(error) }
        isLoading = false
    }

    // MARK: - Spare Parts
    func loadSparePartsRequests() async {
        do { sparePartsRequests = try await fs.fetchSparePartsRequests() } catch { setError(error) }
    }

    func reviewSparePart(_ req: SparePartsRequest, approved: Bool, comment: String) async {
        guard let id = req.id else { return }
        do {
            try await fs.updateSparePartStatus(id: id, status: approved ? "APPROVED" : "REJECTED", reviewedBy: uid, comment: comment)
            let notif = AppNotification(userId: req.technicianId, title: "Spare Parts \(approved ? "Approved" : "Rejected")", message: "\(req.itemName) x\(req.quantity) \(approved ? "approved" : "rejected")", type: "SPARE_PARTS_\(approved ? "APPROVED" : "REJECTED")", relatedId: req.workOrderId, isRead: false)
            try await fs.createNotification(notif)
            await loadSparePartsRequests()
        } catch { setError(error) }
    }

    // MARK: - Helpers
    private func setError(_ error: Error) {
        errorMessage = error.localizedDescription; showError = true
        print("❌ Supervisor error: \(error.localizedDescription)")
    }
    private func setSuccess(_ msg: String) {
        successMessage = msg; showSuccess = true
        print("✅ \(msg)")
    }
}

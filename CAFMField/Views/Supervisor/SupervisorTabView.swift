////
////import SwiftUI
////
////struct SupervisorTabView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////    @StateObject private var vm = SupervisorViewModel()
////
////    var body: some View {
////        TabView {
////            SupervisorDashboardView(vm: vm)
////                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }
////
////            CompanyListView(vm: vm)
////                .tabItem { Label("Companies", systemImage: "building.2.fill") }
////
////            WorkRequestReviewListView(vm: vm)
////                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
////
////            WorkOrderListView(vm: vm)
////                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
////
////            SupervisorMoreView(vm: vm)
////                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
////        }
////    }
////}
////
////struct SupervisorMoreView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @EnvironmentObject var authVM: AuthViewModel
////
////    var body: some View {
////        NavigationStack {
////            List {
////                Section("Management") {
////                    NavigationLink { ChecklistListView(vm: vm) } label: {
////                        Label("Checklists", systemImage: "checklist")
////                    }
////                    NavigationLink { SparePartsReviewListView(vm: vm) } label: {
////                        Label("Spare parts requests", systemImage: "shippingbox.fill")
////                    }
////                }
////                Section("Users") {
////                    NavigationLink { CreateTechnicianView(vm: vm) } label: {
////                        Label("Register technician", systemImage: "person.badge.plus")
////                    }
////                    NavigationLink { CreateTenantView(vm: vm) } label: {
////                        Label("Register tenant", systemImage: "person.crop.circle.badge.plus")
////                    }
////                }
////                Section {
////                    Button(role: .destructive) { authVM.signOut() } label: {
////                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
////                    }
////                }
////            }
////            .navigationTitle("More")
////        }
////    }
////}
//
//
//import SwiftUI
//import CoreLocation
//
//struct SupervisorTabView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var vm = SupervisorViewModel()
//
//    var body: some View {
//        TabView {
//            SupervisorDashboardView(vm: vm)
//                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }
//
//            // NEW: Assets tab with company/contract filters
//            SupervisorAssetManagementView(vm: vm)
//                .tabItem { Label("Assets", systemImage: "wrench.and.screwdriver.fill") }
//
//            WorkRequestReviewListView(vm: vm)
//                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
//
//            WorkOrderListView(vm: vm)
//                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
//
//            SupervisorMoreView(vm: vm)
//                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
//        }
//    }
//}
//
//// MARK: - Asset Management with Filters
//struct SupervisorAssetManagementView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var selectedCompanyId: String?
//    @State private var selectedContractId: String?
//    @State private var showBoundaryEditor = false
//    @State private var selectedAsset: Asset?
//    @State private var polygonPoints: [CLLocationCoordinate2D] = []
//    @State private var existingBoundaryCoords: [CLLocationCoordinate2D] = []
//    
//    // Pagination
//    @State private var currentPage = 0
//    private let pageSize = 10
//    
//    var filteredAssets: [Asset] {
//        var filtered = vm.assets
//        if let companyId = selectedCompanyId {
//            filtered = filtered.filter { $0.companyId == companyId }
//        }
//        if let contractId = selectedContractId {
//            filtered = filtered.filter { $0.contractId == contractId }
//        }
//        return filtered
//    }
//    
//    var paginatedAssets: [Asset] {
//        let start = currentPage * pageSize
//        let end = min(start + pageSize, filteredAssets.count)
//        guard start < end else { return [] }
//        return Array(filteredAssets[start..<end])
//    }
//    
//    var totalPages: Int {
//        max(1, Int(ceil(Double(filteredAssets.count) / Double(pageSize))))
//    }
//    
//    var body: some View {
//        NavigationStack {
//            VStack(spacing: 0) {
//                // Filter section
//                filterSection
//                
//                Divider()
//                
//                // Asset cards grid/list
//                ScrollView {
//                    LazyVStack(spacing: 16) {
//                        ForEach(paginatedAssets) { asset in
//                            SupervisorAssetCardView(
//                                asset: asset,
//                                onEditBoundary: {
//                                    selectedAsset = asset
//                                    if let existing = asset.polygonCoordinates {
//                                        existingBoundaryCoords = existing
//                                        polygonPoints = existing
//                                    } else {
//                                        existingBoundaryCoords = []
//                                        polygonPoints = []
//                                    }
//                                    showBoundaryEditor = true
//                                }
//                            )
//                        }
//                        
//                        if filteredAssets.isEmpty {
//                            EmptyStateView(
//                                icon: "wrench.and.screwdriver",
//                                title: "No assets found",
//                                subtitle: "Try changing filters or wait for technicians to create assets"
//                            )
//                            .padding(.top, 40)
//                        }
//                        
//                        // Pagination
//                        if totalPages > 1 {
//                            paginationControls
//                        }
//                    }
//                    .padding()
//                }
//            }
//            .navigationTitle("Asset Management")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Text("\(filteredAssets.count) assets")
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                }
//            }
//            .task {
//                await vm.loadAssets()
//                await vm.loadCompanies()
//                await vm.loadContracts()
//            }
//            .refreshable {
//                await vm.loadAssets()
//                await vm.loadContracts()
//            }
//            .sheet(isPresented: $showBoundaryEditor) {
//                if let asset = selectedAsset {
//                    NavigationStack {
//                        PolygonDrawingMapView(
//                            assetCoordinate: asset.coordinate,
//                            polygonPoints: $polygonPoints,
//                            existingBoundary: existingBoundaryCoords.isEmpty ? nil : existingBoundaryCoords
//                        ) { coords in
//                            let dictCoords = coords.map {
//                                ["latitude": $0.latitude, "longitude": $0.longitude]
//                            }
//                            Task {
//                                await vm.saveAssetBoundary(assetId: asset.id ?? "", coords: dictCoords)
//                                showBoundaryEditor = false
//                                await vm.loadAssets()
//                            }
//                        }
//                        .navigationTitle("Draw boundary for \(asset.name)")
//                        .navigationBarTitleDisplayMode(.inline)
//                        .toolbar {
//                            ToolbarItem(placement: .cancellationAction) {
//                                Button("Cancel") { showBoundaryEditor = false }
//                            }
//                        }
//                    }
//                }
//            }
//        }
//    }
//    
//    // MARK: - Filter Section
//    @ViewBuilder
//    private var filterSection: some View {
//        VStack(spacing: 12) {
//            // Company Picker
//            HStack {
//                Text("Company:")
//                    .font(.subheadline)
//                    .foregroundStyle(.secondary)
//                    .frame(width: 70, alignment: .leading)
//                
//                Picker("Company", selection: $selectedCompanyId) {
//                    Text("All Companies").tag(nil as String?)
//                    ForEach(vm.companies) { company in
//                        Text(company.companyName).tag(company.id as String?)
//                    }
//                }
//                .pickerStyle(.menu)
//                .onChange(of: selectedCompanyId) { _ in
//                    selectedContractId = nil
//                    currentPage = 0
//                    loadContractsForSelectedCompany()
//                }
//                
//                Spacer()
//            }
//            .padding(.horizontal)
//            
//            // Contract Picker (depends on selected company)
//            if selectedCompanyId != nil {
//                HStack {
//                    Text("Contract:")
//                        .font(.subheadline)
//                        .foregroundStyle(.secondary)
//                        .frame(width: 70, alignment: .leading)
//                    
//                    Picker("Contract", selection: $selectedContractId) {
//                        Text("All Contracts").tag(nil as String?)
//                        ForEach(vm.contracts.filter { $0.companyId == selectedCompanyId }) { contract in
//                            Text(contract.contractName).tag(contract.id as String?)
//                        }
//                    }
//                    .pickerStyle(.menu)
//                    .onChange(of: selectedContractId) { _ in
//                        currentPage = 0
//                    }
//                    
//                    Spacer()
//                }
//                .padding(.horizontal)
//            }
//        }
//        .padding(.vertical, 12)
//        .background(.regularMaterial)
//    }
//    
//    // MARK: - Pagination Controls
//    @ViewBuilder
//    private var paginationControls: some View {
//        HStack(spacing: 20) {
//            Button {
//                if currentPage > 0 {
//                    currentPage -= 1
//                }
//            } label: {
//                Image(systemName: "chevron.left")
//                    .padding(10)
//                    .background(currentPage > 0 ? Color.blue : Color.gray.opacity(0.3))
//                    .foregroundColor(.white)
//                    .clipShape(Circle())
//            }
//            .disabled(currentPage == 0)
//            
//            Text("Page \(currentPage + 1) of \(totalPages)")
//                .font(.caption)
//                .foregroundStyle(.secondary)
//            
//            Button {
//                if currentPage < totalPages - 1 {
//                    currentPage += 1
//                }
//            } label: {
//                Image(systemName: "chevron.right")
//                    .padding(10)
//                    .background(currentPage < totalPages - 1 ? Color.blue : Color.gray.opacity(0.3))
//                    .foregroundColor(.white)
//                    .clipShape(Circle())
//            }
//            .disabled(currentPage >= totalPages - 1)
//        }
//        .padding(.vertical, 12)
//    }
//    
//    private func loadContractsForSelectedCompany() {
//        Task {
//            if let companyId = selectedCompanyId {
//                await vm.loadContracts(companyId: companyId)
//            }
//        }
//    }
//}
//
//// MARK: - Asset Card
//struct SupervisorAssetCardView: View {
//    let asset: Asset
//    let onEditBoundary: () -> Void
//    @State private var showDetail = false
//
//    var body: some View {
//        Button {
//            showDetail = true
//        } label: {
//            VStack(alignment: .leading, spacing: 12) {
//                // Header
//                HStack {
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text(asset.name)
//                            .font(.headline)
//                            .foregroundStyle(.primary)
//                        Text(asset.assetTag)
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                    }
//
//                    Spacer()
//
//                    if asset.boundaryCoordinates != nil {
//                        Image(systemName: "checkmark.seal.fill")
//                            .foregroundStyle(.green)
//                            .font(.caption)
//                    }
//                }
//
//                // Details row
//                HStack(spacing: 16) {
//                    Label(asset.assetType, systemImage: "tag.fill")
//                        .font(.caption2)
//                        .foregroundStyle(.blue)
//
//                    Label(asset.technicianName, systemImage: "person.fill")
//                        .font(.caption2)
//                        .foregroundStyle(.secondary)
//
//                    Spacer()
//
//                    Label(
//                        String(format: "%.4f, %.4f", asset.latitude, asset.longitude),
//                        systemImage: "location.fill"
//                    )
//                    .font(.caption2)
//                    .foregroundStyle(.red)
//                }
//
//                // Mini map preview
//                AssetMapView(coordinate: asset.coordinate, polygonCoords: asset.polygonCoordinates, title: asset.name)
//                    .frame(height: 120)
//                    .clipShape(RoundedRectangle(cornerRadius: 8))
//
//                // Action buttons
//                HStack(spacing: 12) {
//                    Button {
//                        onEditBoundary()
//                    } label: {
//                        Label(
//                            asset.boundaryCoordinates == nil ? "Add boundary" : "Edit boundary",
//                            systemImage: asset.boundaryCoordinates == nil ? "plus.circle" : "pencil.circle"
//                        )
//                        .font(.subheadline)
//                        .frame(maxWidth: .infinity)
//                        .padding(.vertical, 8)
//                    }
//                    .buttonStyle(.bordered)
//                    .tint(.blue)
//                }
//            }
//            .padding()
//            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
//        }
//        .buttonStyle(.plain)
//        .sheet(isPresented: $showDetail) {
//            SupervisorAssetDetailSheet(asset: asset)
//        }
//    }
//}
//
//// MARK: - Asset Detail Sheet
//struct SupervisorAssetDetailSheet: View {
//    let asset: Asset
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 20) {
//                    GroupBox {
//                        VStack(alignment: .leading, spacing: 10) {
//                            LabeledContent("Name", value: asset.name)
//                            LabeledContent("Tag", value: asset.assetTag)
//                            LabeledContent("Type", value: asset.assetType)
//                            if let serial = asset.serialNumber {
//                                LabeledContent("Serial", value: serial)
//                            }
//                            if let notes = asset.description {
//                                LabeledContent("Notes", value: notes)
//                            }
//                            LabeledContent("Created by", value: asset.technicianName)
//                            LabeledContent("Contract", value: asset.contractName)
//                            LabeledContent("Company", value: asset.companyName)
//                            LabeledContent("Status", value: asset.status)
//                        }
//                    } label: {
//                        Label("Asset Details", systemImage: "info.circle")
//                    }
//
//                    GroupBox {
//                        AssetMapView(
//                            coordinate: asset.coordinate,
//                            polygonCoords: asset.polygonCoordinates,
//                            title: asset.name
//                        )
//                        .frame(height: 300)
//                        .clipShape(RoundedRectangle(cornerRadius: 12))
//                    } label: {
//                        Label("Location", systemImage: "map")
//                    }
//
//                    if let coords = asset.polygonCoordinates, !coords.isEmpty {
//                        GroupBox {
//                            VStack(alignment: .leading, spacing: 8) {
//                                HStack {
//                                    Image(systemName: "checkmark.seal.fill")
//                                        .foregroundStyle(.green)
//                                    Text("Geofence boundary active")
//                                        .font(.headline)
//                                }
//                                Text("\(coords.count) boundary points")
//                                    .font(.caption)
//                                    .foregroundStyle(.secondary)
//                                Text("Area: \(String(format: "%.2f", GeofenceHelper.area(of: coords))) m²")
//                                    .font(.caption)
//                                    .foregroundStyle(.secondary)
//                            }
//                        }
//                    }
//                }
//                .padding()
//            }
//            .navigationTitle(asset.name)
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Done") { dismiss() }
//                }
//            }
//        }
//    }
//}
//
//// MARK: - More Tab with Company and Contract Management
//struct SupervisorMoreView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    var body: some View {
//        NavigationStack {
//            List {
//                Section("Management") {
//                    NavigationLink { ChecklistListView(vm: vm) } label: {
//                        Label("Checklists", systemImage: "checklist")
//                    }
//                    NavigationLink { SparePartsReviewListView(vm: vm) } label: {
//                        Label("Spare parts requests", systemImage: "shippingbox.fill")
//                    }
//                }
//                
//                Section("Company & Contract Management") {
//                    NavigationLink { CompanyListView(vm: vm) } label: {
//                        Label("Manage Companies", systemImage: "building.2.fill")
//                    }
//                    NavigationLink { AllContractsListView(vm: vm) } label: {
//                        Label("Manage Contracts", systemImage: "doc.text.fill")
//                    }
//                }
//                
//                Section("Users") {
//                    NavigationLink { CreateTechnicianView(vm: vm) } label: {
//                        Label("Register technician", systemImage: "person.badge.plus")
//                    }
//                    NavigationLink { CreateTenantView(vm: vm) } label: {
//                        Label("Register tenant", systemImage: "person.crop.circle.badge.plus")
//                    }
//                }
//                
//                Section {
//                    Button(role: .destructive) { authVM.signOut() } label: {
//                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
//                    }
//                }
//            }
//            .navigationTitle("More")
//        }
//    }
//}
//
//// MARK: - All Contracts List View
//struct AllContractsListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var showForm = false
//    @State private var editingContract: Contract?
//    @State private var selectedCompanyId: String?
//
//    var body: some View {
//        VStack(spacing: 0) {
//            // Company filter
//            Picker("Filter by Company", selection: $selectedCompanyId) {
//                Text("All Contracts").tag(nil as String?)
//                ForEach(vm.companies) { company in
//                    Text(company.companyName).tag(company.id as String?)
//                }
//            }
//            .pickerStyle(.menu)
//            .padding()
//            .background(.regularMaterial)
//            
//            List {
//                let filtered = selectedCompanyId == nil ? vm.contracts : vm.contracts.filter { $0.companyId == selectedCompanyId }
//                if filtered.isEmpty {
//                    EmptyStateView(icon: "doc.text", title: "No contracts", subtitle: "Tap + to create a contract")
//                }
//                ForEach(filtered) { contract in
//                    VStack(alignment: .leading, spacing: 6) {
//                        Text(contract.contractName).font(.headline)
//                        Text("Company: \(contract.companyName)")
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                        HStack {
//                            Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
//                            Image(systemName: "arrow.right")
//                                .font(.caption2)
//                            Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
//                        }
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                    }
//                    .padding(.vertical, 4)
//                    .swipeActions(edge: .trailing) {
//                        Button(role: .destructive) {
//                            Task { await vm.deleteContract(contract) }
//                        } label: { Label("Delete", systemImage: "trash") }
//                        
//                        Button {
//                            editingContract = contract
//                            showForm = true
//                        } label: { Label("Edit", systemImage: "pencil") }
//                            .tint(.orange)
//                    }
//                }
//            }
//        }
//        .navigationTitle("All Contracts")
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button { editingContract = nil; showForm = true } label: { Image(systemName: "plus") }
//            }
//        }
//        .sheet(isPresented: $showForm) {
//            if let companyId = editingContract?.companyId,
//               let company = vm.companies.first(where: { $0.id == companyId }) {
//                ContractFormView(vm: vm, company: company, existing: editingContract)
//            } else if let firstCompany = vm.companies.first {
//                ContractFormView(vm: vm, company: firstCompany, existing: nil)
//            }
//        }
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .refreshable {
//            await vm.loadContracts()
//        }
//    }
//}


import SwiftUI
import CoreLocation

// MARK: - Supervisor Tab View
struct SupervisorTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = SupervisorViewModel()

    var body: some View {
        TabView {
            SupervisorDashboardView(vm: vm)
                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }

            SupervisorAssetManagementView(vm: vm)
                .tabItem { Label("Assets", systemImage: "wrench.and.screwdriver.fill") }

            WorkRequestReviewListView(vm: vm)
                .tabItem { Label("Requests", systemImage: "doc.text.fill") }

            WorkOrderListView(vm: vm)
                .tabItem { Label("Orders", systemImage: "clipboard.fill") }

            SupervisorMoreView(vm: vm)
                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
        }
    }
}

// MARK: - More Tab
// Profile & logout have moved to the dashboard header (ProfileAvatarButton).
// This tab contains management tools only.
struct SupervisorMoreView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Management") {
                    NavigationLink {
                        ChecklistListView(vm: vm)
                    } label: {
                        Label("Checklists", systemImage: "checklist")
                    }
                    NavigationLink {
                        SparePartsReviewListView(vm: vm)
                    } label: {
                        Label("Spare parts requests", systemImage: "shippingbox.fill")
                    }
                }

                Section("Company & Contract") {
                    NavigationLink {
                        CompanyListView(vm: vm)
                    } label: {
                        Label("Manage Companies", systemImage: "building.2.fill")
                    }
                    NavigationLink {
                        AllContractsListView(vm: vm)
                    } label: {
                        Label("Manage Contracts", systemImage: "doc.text.fill")
                    }
                }

                Section("Users") {
                    NavigationLink {
                        CreateTechnicianView(vm: vm)
                    } label: {
                        Label("Register technician", systemImage: "person.badge.plus")
                    }
                    NavigationLink {
                        CreateTenantView(vm: vm)
                    } label: {
                        Label("Register tenant", systemImage: "person.crop.circle.badge.plus")
                    }
                }
            }
            .navigationTitle("More")
        }
    }
}

// MARK: - Asset Management with Filters
struct SupervisorAssetManagementView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var selectedCompanyId: String?
    @State private var selectedContractId: String?
    @State private var showBoundaryEditor = false
    @State private var selectedAsset: Asset?
    @State private var polygonPoints: [CLLocationCoordinate2D] = []
    @State private var existingBoundaryCoords: [CLLocationCoordinate2D] = []

    @State private var currentPage = 0
    private let pageSize = 10

    var filteredAssets: [Asset] {
        var result = vm.assets
        if let cid = selectedCompanyId  { result = result.filter { $0.companyId  == cid } }
        if let cid = selectedContractId { result = result.filter { $0.contractId == cid } }
        return result
    }

    var paginatedAssets: [Asset] {
        let start = currentPage * pageSize
        let end   = min(start + pageSize, filteredAssets.count)
        guard start < end else { return [] }
        return Array(filteredAssets[start..<end])
    }

    var totalPages: Int {
        max(1, Int(ceil(Double(filteredAssets.count) / Double(pageSize))))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterSection
                Divider()
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(paginatedAssets) { asset in
                            SupervisorAssetCardView(
                                asset: asset,
                                onEditBoundary: {
                                    selectedAsset = asset
                                    existingBoundaryCoords = asset.polygonCoordinates ?? []
                                    polygonPoints           = asset.polygonCoordinates ?? []
                                    showBoundaryEditor = true
                                }
                            )
                        }

                        if filteredAssets.isEmpty {
                            EmptyStateView(
                                icon: "wrench.and.screwdriver",
                                title: "No assets found",
                                subtitle: "Try changing filters or wait for technicians to create assets"
                            )
                            .padding(.top, 40)
                        }

                        if totalPages > 1 { paginationControls }
                    }
                    .padding()
                }
            }
            .navigationTitle("Asset Management")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text("\(filteredAssets.count) assets")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .task {
                await vm.loadAssets()
                await vm.loadCompanies()
                await vm.loadContracts()
            }
            .refreshable {
                await vm.loadAssets()
                await vm.loadContracts()
            }
            .sheet(isPresented: $showBoundaryEditor) {
                if let asset = selectedAsset {
                    NavigationStack {
                        PolygonDrawingMapView(
                            assetCoordinate: asset.coordinate,
                            polygonPoints: $polygonPoints,
                            existingBoundary: existingBoundaryCoords.isEmpty ? nil : existingBoundaryCoords
                        ) { coords in
                            let dict = coords.map { ["latitude": $0.latitude, "longitude": $0.longitude] }
                            Task {
                                await vm.saveAssetBoundary(assetId: asset.id ?? "", coords: dict)
                                showBoundaryEditor = false
                                await vm.loadAssets()
                            }
                        }
                        .navigationTitle("Draw boundary")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { showBoundaryEditor = false }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: Filter Section
    @ViewBuilder
    private var filterSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Company:")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .frame(width: 72, alignment: .leading)
                Picker("Company", selection: $selectedCompanyId) {
                    Text("All").tag(nil as String?)
                    ForEach(vm.companies) { c in Text(c.companyName).tag(c.id as String?) }
                }
                .pickerStyle(.menu)
                .onChange(of: selectedCompanyId) { _ in
                    selectedContractId = nil
                    currentPage = 0
                    if let id = selectedCompanyId {
                        Task { await vm.loadContracts(companyId: id) }
                    }
                }
                Spacer()
            }
            .padding(.horizontal)

            if selectedCompanyId != nil {
                HStack {
                    Text("Contract:")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .frame(width: 72, alignment: .leading)
                    Picker("Contract", selection: $selectedContractId) {
                        Text("All").tag(nil as String?)
                        ForEach(vm.contracts.filter { $0.companyId == selectedCompanyId }) { c in
                            Text(c.contractName).tag(c.id as String?)
                        }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: selectedContractId) { _ in currentPage = 0 }
                    Spacer()
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }

    // MARK: Pagination
    @ViewBuilder
    private var paginationControls: some View {
        HStack(spacing: 20) {
            Button {
                if currentPage > 0 { currentPage -= 1 }
            } label: {
                Image(systemName: "chevron.left")
                    .padding(10)
                    .background(currentPage > 0 ? Color.blue : Color.gray.opacity(0.3))
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            .disabled(currentPage == 0)

            Text("Page \(currentPage + 1) of \(totalPages)")
                .font(.caption).foregroundStyle(.secondary)

            Button {
                if currentPage < totalPages - 1 { currentPage += 1 }
            } label: {
                Image(systemName: "chevron.right")
                    .padding(10)
                    .background(currentPage < totalPages - 1 ? Color.blue : Color.gray.opacity(0.3))
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            .disabled(currentPage >= totalPages - 1)
        }
        .padding(.vertical, 12)
    }
}

// MARK: - Supervisor Asset Card
struct SupervisorAssetCardView: View {
    let asset: Asset
    let onEditBoundary: () -> Void
    @State private var showDetail = false

    var body: some View {
        Button { showDetail = true } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(asset.name).font(.headline).foregroundStyle(.primary)
                        Text(asset.assetTag).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if asset.boundaryCoordinates != nil {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.green).font(.caption)
                    }
                }

                HStack(spacing: 16) {
                    Label(asset.assetType, systemImage: "tag.fill")
                        .font(.caption2).foregroundStyle(.blue)
                    Label(asset.technicianName, systemImage: "person.fill")
                        .font(.caption2).foregroundStyle(.secondary)
                    Spacer()
                    Label(
                        String(format: "%.4f, %.4f", asset.latitude, asset.longitude),
                        systemImage: "location.fill"
                    )
                    .font(.caption2).foregroundStyle(.red)
                }

                AssetMapView(
                    coordinate: asset.coordinate,
                    polygonCoords: asset.polygonCoordinates,
                    title: asset.name
                )
                .frame(height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Button {
                    onEditBoundary()
                } label: {
                    Label(
                        asset.boundaryCoordinates == nil ? "Add boundary" : "Edit boundary",
                        systemImage: asset.boundaryCoordinates == nil ? "plus.circle" : "pencil.circle"
                    )
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.bordered).tint(.blue)
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            SupervisorAssetDetailSheet(asset: asset)
        }
    }
}

// MARK: - Supervisor Asset Detail Sheet
struct SupervisorAssetDetailSheet: View {
    let asset: Asset
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 10) {
                            LabeledContent("Name",       value: asset.name)
                            LabeledContent("Tag",        value: asset.assetTag)
                            LabeledContent("Type",       value: asset.assetType)
                            if let s = asset.serialNumber { LabeledContent("Serial", value: s) }
                            if let n = asset.description  { LabeledContent("Notes",  value: n) }
                            LabeledContent("Created by", value: asset.technicianName)
                            LabeledContent("Contract",   value: asset.contractName)
                            LabeledContent("Company",    value: asset.companyName)
                            LabeledContent("Status",     value: asset.status)
                        }
                    } label: { Label("Asset Details", systemImage: "info.circle") }

                    GroupBox {
                        AssetMapView(
                            coordinate: asset.coordinate,
                            polygonCoords: asset.polygonCoordinates,
                            title: asset.name
                        )
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    } label: { Label("Location", systemImage: "map") }

                    if let coords = asset.polygonCoordinates, !coords.isEmpty {
                        GroupBox {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
                                    Text("Geofence boundary active").font(.headline)
                                }
                                Text("\(coords.count) boundary points")
                                    .font(.caption).foregroundStyle(.secondary)
                                Text("Area: \(String(format: "%.2f", GeofenceHelper.area(of: coords))) m²")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(asset.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}

// MARK: - All Contracts List View
struct AllContractsListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var showForm = false
    @State private var editingContract: Contract?
    @State private var selectedCompanyId: String?

    var body: some View {
        VStack(spacing: 0) {
            Picker("Filter by Company", selection: $selectedCompanyId) {
                Text("All Contracts").tag(nil as String?)
                ForEach(vm.companies) { c in Text(c.companyName).tag(c.id as String?) }
            }
            .pickerStyle(.menu)
            .padding()
            .background(.regularMaterial)

            List {
                let filtered = selectedCompanyId == nil
                    ? vm.contracts
                    : vm.contracts.filter { $0.companyId == selectedCompanyId }

                if filtered.isEmpty {
                    EmptyStateView(icon: "doc.text", title: "No contracts", subtitle: "Tap + to create a contract")
                }
                ForEach(filtered) { contract in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(contract.contractName).font(.headline)
                        Text("Company: \(contract.companyName)")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
                            Image(systemName: "arrow.right").font(.caption2)
                            Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
                        }
                        .font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            Task { await vm.deleteContract(contract) }
                        } label: { Label("Delete", systemImage: "trash") }

                        Button {
                            editingContract = contract; showForm = true
                        } label: { Label("Edit", systemImage: "pencil") }
                            .tint(.orange)
                    }
                }
            }
        }
        .navigationTitle("All Contracts")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { editingContract = nil; showForm = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showForm) {
            if let companyId = editingContract?.companyId,
               let company = vm.companies.first(where: { $0.id == companyId }) {
                ContractFormView(vm: vm, company: company, existing: editingContract)
            } else if let firstCompany = vm.companies.first {
                ContractFormView(vm: vm, company: firstCompany, existing: nil)
            }
        }
        .task { await vm.loadCompanies(); await vm.loadContracts() }
        .refreshable { await vm.loadContracts() }
    }
}

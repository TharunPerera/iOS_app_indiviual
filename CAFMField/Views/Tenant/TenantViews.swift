//
//
//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore// MARK: - Tenant Tab View
//struct TenantTabView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var vm = TenantViewModel()
//
//    var body: some View {
//        TabView {
//            TenantDashboardView(vm: vm)
//                .tabItem { Label("Home", systemImage: "house.fill") }
//
//            TenantQRScanView(vm: vm)
//                .tabItem { Label("Scan QR", systemImage: "qrcode.viewfinder") }
//
//            TenantRequestListView(vm: vm)
//                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
//
//            TenantNotificationsView(vm: vm)
//                .tabItem { Label("Alerts", systemImage: "bell.fill") }
//        }
//    }
//}
//
//// MARK: - Tenant Dashboard
//struct TenantDashboardView: View {
//    @ObservedObject var vm: TenantViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 24) {
//                    HStack {
//                        VStack(alignment: .leading, spacing: 4) {
//                            Text("Hello")
//                                .font(.subheadline).foregroundStyle(.secondary)
//                            Text(authVM.currentUser?.fullName ?? "Tenant")
//                                .font(.title2.bold())
//                        }
//                        Spacer()
//                        Button { authVM.signOut() } label: {
//                            Image(systemName: "rectangle.portrait.and.arrow.right")
//                                .foregroundStyle(.secondary)
//                        }
//                    }
//                    .padding(.horizontal)
//
//                    HStack(spacing: 12) {
//                        StatCard(title: "My\nRequests", value: vm.totalRequests, icon: "doc.text.fill", color: .blue)
//                        StatCard(title: "Approved", value: vm.approvedCount, icon: "checkmark.circle.fill", color: .green)
//                        StatCard(title: "Completed\nOrders", value: vm.completedOrderCount, icon: "wrench.fill", color: .purple)
//                    }
//                    .padding(.horizontal)
//
//                    SectionHeader(title: "Recent updates")
//                    if vm.workRequests.prefix(5).isEmpty {
//                        EmptyStateView(icon: "doc.text", title: "No requests yet", subtitle: "Scan a QR code to report an issue")
//                    } else {
//                        LazyVStack(spacing: 8) {
//                            ForEach(vm.workRequests.prefix(5)) { req in
//                                NavigationLink {
//                                    TenantRequestDetailView(vm: vm, request: req)
//                                } label: {
//                                    WorkRequestRowView(request: req)
//                                }
//                                .buttonStyle(.plain)
//                            }
//                        }
//                        .padding(.horizontal)
//                    }
//                }
//                .padding(.vertical)
//            }
//            .navigationTitle("Dashboard")
//            .refreshable { await vm.loadDashboard() }
//            .task { await vm.loadDashboard() }
//        }
//    }
//}
//
//// MARK: - QR Code Scanner / Manual Entry
//struct TenantQRScanView: View {
//    @ObservedObject var vm: TenantViewModel
//    @State private var manualId = ""
//    @State private var showImagePicker = false
//    @State private var pickedQRImage: UIImage?
//    @State private var showSubmitForm = false
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 24) {
//                    // QR visual
//                    VStack(spacing: 16) {
//                        Image(systemName: "qrcode.viewfinder")
//                            .font(.system(size: 80))
//                            .foregroundStyle(.blue)
//
//                        Text("Scan the QR code on the asset")
//                            .font(.headline)
//                        Text("Or enter the asset ID manually below")
//                            .font(.subheadline).foregroundStyle(.secondary)
//                    }
//                    .padding(.top, 32)
//
//                    // Scan from image (simulator workaround)
//                    Button {
//                        showImagePicker = true
//                    } label: {
//                        Label("Scan QR from image", systemImage: "photo.fill")
//                            .font(.headline)
//                            .frame(maxWidth: .infinity)
//                            .padding(.vertical, 14)
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .padding(.horizontal)
//
//                    // Manual entry
//                    VStack(spacing: 12) {
//                        Divider().padding(.horizontal, 40)
//                        Text("or enter manually").font(.caption).foregroundStyle(.tertiary)
//
//                        HStack(spacing: 10) {
//                            TextField("Asset ID", text: $manualId)
//                                .textInputAutocapitalization(.never)
//                                .padding(12)
//                                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
//
//                            Button {
//                                Task { await vm.lookupAsset(byId: manualId.trimmingCharacters(in: .whitespaces)) }
//                            } label: {
//                                Image(systemName: "magnifyingglass")
//                                    .padding(12)
//                                    .background(.blue, in: RoundedRectangle(cornerRadius: 10))
//                                    .foregroundStyle(.white)
//                            }
//                            .disabled(manualId.trimmingCharacters(in: .whitespaces).isEmpty)
//                        }
//                        .padding(.horizontal)
//                    }
//
//                    // Found asset preview
//                    if let asset = vm.scannedAsset {
//                        GroupBox {
//                            VStack(alignment: .leading, spacing: 8) {
//                                HStack {
//                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
//                                    Text("Asset found!").font(.headline)
//                                }
//                                LabeledContent("Name", value: asset.name)  // FIXED: was asset.assetName
//                                LabeledContent("Tag", value: asset.assetTag)
//                                LabeledContent("Category", value: asset.assetType)  // FIXED: was asset.category
//
//                                Button {
//                                    showSubmitForm = true
//                                } label: {
//                                    Label("Report issue", systemImage: "exclamationmark.bubble.fill")
//                                        .font(.headline)
//                                        .frame(maxWidth: .infinity).padding(.vertical, 12)
//                                }
//                                .buttonStyle(.borderedProminent)
//                            }
//                        }
//                        .padding(.horizontal)
//                    }
//
//                    // Or submit without asset
//                    Button {
//                        vm.scannedAsset = nil
//                        showSubmitForm = true
//                    } label: {
//                        Text("Submit without scanning")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                    }
//                    .padding(.top, 8)
//                }
//            }
//            .navigationTitle("Scan QR")
//            .sheet(isPresented: $showImagePicker) {
//                ImagePicker(image: $pickedQRImage) { img in
//                    Task { await vm.lookupAssetFromQRImage(img) }
//                }
//            }
//            .sheet(isPresented: $showSubmitForm) {
//                SubmitWorkRequestView(vm: vm, asset: vm.scannedAsset)
//            }
//            .loadingOverlay(vm.isLoading)
//            .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
//        }
//    }
//}
//
//// MARK: - Submit Work Request
//struct SubmitWorkRequestView: View {
//    @ObservedObject var vm: TenantViewModel
//    let asset: Asset?
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var description = ""
//    @State private var priority: RequestPriority = .NORMAL
//    @State private var images: [UIImage] = []
//    @State private var showImagePicker = false
//
//    var body: some View {
//        NavigationStack {
//            Form {
//                if let asset {
//                    Section("Asset") {
//                        LabeledContent("Name", value: asset.name)  // FIXED: was asset.assetName
//                        LabeledContent("Tag", value: asset.assetTag)
//                        LabeledContent("Category", value: asset.assetType)  // FIXED: was asset.category
//                    }
//                }
//
//                Section("Priority") {
//                    Picker("Priority", selection: $priority) {
//                        ForEach(RequestPriority.allCases, id: \.self) { p in
//                            Label(p.rawValue, systemImage: p.icon).tag(p)
//                        }
//                    }
//                    .pickerStyle(.segmented)
//                }
//
//                Section("Describe the issue") {
//                    TextField("What's the problem?", text: $description, axis: .vertical)
//                        .lineLimit(4...8)
//                }
//
//                Section("Photos (max 2)") {
//                    ScrollView(.horizontal) {
//                        HStack(spacing: 10) {
//                            ForEach(images.indices, id: \.self) { i in
//                                ZStack(alignment: .topTrailing) {
//                                    Image(uiImage: images[i])
//                                        .resizable().scaledToFill()
//                                        .frame(width: 100, height: 100)
//                                        .clipShape(RoundedRectangle(cornerRadius: 10))
//                                    Button { images.remove(at: i) } label: {
//                                        Image(systemName: "xmark.circle.fill")
//                                            .foregroundStyle(.white, .red)
//                                    }
//                                    .offset(x: 6, y: -6)
//                                }
//                            }
//                            if images.count < 2 {
//                                Button { showImagePicker = true } label: {
//                                    VStack {
//                                        Image(systemName: "camera.fill")
//                                        Text("Add").font(.caption2)
//                                    }
//                                    .frame(width: 100, height: 100)
//                                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
//                                }
//                            }
//                        }
//                    }
//                }
//
//                Section {
//                    Button {
//                        Task {
//                            await vm.submitWorkRequest(asset: asset, description: description, priority: priority, images: images)
//                            dismiss()
//                        }
//                    } label: {
//                        Text("Submit request").font(.headline).frame(maxWidth: .infinity)
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .disabled(description.trimmingCharacters(in: .whitespaces).isEmpty)
//                }
//            }
//            .navigationTitle("Report issue")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//            }
//            .sheet(isPresented: $showImagePicker) {
//                ImagePicker(image: .constant(nil)) { img in images.append(img) }
//            }
//            .loadingOverlay(vm.isLoading)
//            .alert("Success", isPresented: $vm.showSuccess) { Button("OK") { dismiss() } } message: { Text(vm.successMessage ?? "") }
//        }
//    }
//}
//
//// MARK: - Tenant Request List
//struct TenantRequestListView: View {
//    @ObservedObject var vm: TenantViewModel
//
//    var body: some View {
//        NavigationStack {
//            List {
//                if vm.workRequests.isEmpty {
//                    EmptyStateView(icon: "doc.text", title: "No requests", subtitle: "Scan a QR code to report your first issue")
//                }
//                ForEach(vm.workRequests) { req in
//                    NavigationLink {
//                        TenantRequestDetailView(vm: vm, request: req)
//                    } label: {
//                        WorkRequestRowView(request: req)
//                    }
//                    .listRowSeparator(.hidden)
//                    .listRowBackground(Color.clear)
//                }
//            }
//            .listStyle(.plain)
//            .navigationTitle("My requests")
//            .refreshable { await vm.loadWorkRequests(); await vm.loadDashboard() }
//            .task { await vm.loadWorkRequests() }
//        }
//    }
//}
//
//// MARK: - Tenant Request Detail
//struct TenantRequestDetailView: View {
//    @ObservedObject var vm: TenantViewModel
//    let request: WorkRequest
//
//    var workOrder: WorkOrder? { vm.workOrder(for: request) }
//
//    var body: some View {
//        ScrollView {
//            VStack(alignment: .leading, spacing: 20) {
//                HStack {
//                    Text(request.requestNumber).font(.title2.bold())
//                    Spacer()
//                    StatusBadge.forRequestStatus(request.status)
//                }
//
//                PriorityBadge(priority: request.priority)
//
//                GroupBox("Issue details") {
//                    VStack(alignment: .leading, spacing: 8) {
//                        if let name = request.assetName { LabeledContent("Asset", value: name) }
//                        if let tag = request.assetTag { LabeledContent("Tag", value: tag) }
//                        Text(request.description).font(.body)
//                    }
//                }
//
//                if !request.imageUrls.isEmpty {
//                    GroupBox("My photos") {
//                        ScrollView(.horizontal) {
//                            HStack(spacing: 10) {
//                                ForEach(request.imageUrls, id: \.self) { url in
//                                    RemoteImage(url: url)
//                                        .frame(width: 140, height: 140)
//                                        .clipShape(RoundedRectangle(cornerRadius: 12))
//                                }
//                            }
//                        }
//                    }
//                }
//
//                if let comment = request.reviewComment, !comment.isEmpty {
//                    GroupBox("Reviewer comment") {
//                        Text(comment).font(.subheadline)
//                    }
//                }
//
//                // Work order tracking
//                if let wo = workOrder {
//                    GroupBox {
//                        VStack(alignment: .leading, spacing: 10) {
//                            HStack {
//                                Text(wo.orderNumber).font(.headline)
//                                Spacer()
//                                StatusBadge.forOrderStatus(wo.status)
//                            }
//                            LabeledContent("Technician", value: wo.technicianName)
//                            if let started = wo.startedAt {
//                                LabeledContent("Started", value: started.formatted(date: .abbreviated, time: .shortened))
//                            }
//                            if let completed = wo.completedAt {
//                                LabeledContent("Completed", value: completed.formatted(date: .abbreviated, time: .shortened))
//                            }
//
//                            // Before/after photos
//                            if wo.status == .COMPLETED {
//                                if let before = wo.beforeImageUrl {
//                                    Text("Before:").font(.caption.weight(.medium))
//                                    RemoteImage(url: before)
//                                        .frame(height: 120).clipShape(RoundedRectangle(cornerRadius: 10))
//                                }
//                                if !wo.afterImageUrls.isEmpty {
//                                    Text("After:").font(.caption.weight(.medium))
//                                    ScrollView(.horizontal) {
//                                        HStack {
//                                            ForEach(wo.afterImageUrls, id: \.self) { url in
//                                                RemoteImage(url: url).frame(width: 100, height: 100).clipShape(RoundedRectangle(cornerRadius: 10))
//                                            }
//                                        }
//                                    }
//                                }
//                                if let sig = wo.signatureImageUrl {
//                                    Text("Client signature:").font(.caption.weight(.medium))
//                                    RemoteImage(url: sig).frame(height: 80).clipShape(RoundedRectangle(cornerRadius: 10))
//                                    if let name = wo.clientName { Text("Signed by: \(name)").font(.caption).foregroundStyle(.secondary) }
//                                }
//                            }
//                        }
//                    } label: { Label("Work order", systemImage: "clipboard.fill") }
//                }
//            }
//            .padding()
//        }
//        .navigationTitle("Request details")
//        .navigationBarTitleDisplayMode(.inline)
//        .task { await vm.loadDashboard() }
//    }
//}
//
//// MARK: - Notifications
//struct TenantNotificationsView: View {
//    @ObservedObject var vm: TenantViewModel
//
//    var body: some View {
//        NavigationStack {
//            List {
//                if vm.notifications.isEmpty {
//                    EmptyStateView(icon: "bell", title: "No notifications", subtitle: "Updates about your requests will appear here")
//                }
//                ForEach(vm.notifications) { notif in
//                    HStack(spacing: 12) {
//                        Circle()
//                            .fill(notif.isRead ? .clear : .blue)
//                            .frame(width: 8, height: 8)
//                        VStack(alignment: .leading, spacing: 4) {
//                            Text(notif.title).font(.subheadline.weight(.semibold))
//                            Text(notif.message).font(.caption).foregroundStyle(.secondary)
//                            if let date = notif.createdAt?.dateValue() {
//                                Text(date.formatted(.relative(presentation: .named)))
//                                    .font(.caption2).foregroundStyle(.tertiary)
//                            }
//                        }
//                    }
//                    .padding(.vertical, 4)
//                    .onTapGesture {
//                        Task { await vm.markNotificationRead(notif) }
//                    }
//                }
//            }
//            .navigationTitle("Notifications")
//            .task { vm.loadNotifications() }
//        }
//    }
//}


import SwiftUI
import FirebaseCore
import FirebaseFirestore

// MARK: - Tenant Tab View
struct TenantTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = TenantViewModel()

    var body: some View {
        TabView {
            TenantDashboardView(vm: vm)
                .tabItem { Label("Home",     systemImage: "house.fill") }

            TenantQRScanView(vm: vm)
                .tabItem { Label("Scan QR",  systemImage: "qrcode.viewfinder") }

            TenantRequestListView(vm: vm)
                .tabItem { Label("Requests", systemImage: "doc.text.fill") }

            TenantNotificationsView(vm: vm)
                .tabItem { Label("Alerts",   systemImage: "bell.fill") }
        }
        // Note: Profile is accessed via the avatar button in the dashboard header.
    }
}

// MARK: - Tenant Dashboard
struct TenantDashboardView: View {
    @ObservedObject var vm: TenantViewModel
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // MARK: Header with profile avatar
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hello")
                                .font(.subheadline).foregroundStyle(.secondary)
                            Text(authVM.currentUser?.fullName ?? "Tenant")
                                .font(.title2.bold())
                        }
                        Spacer()
                        // Tap avatar to open profile sheet (contains logout)
                        ProfileAvatarButton()
                            .environmentObject(authVM)
                    }
                    .padding(.horizontal)

                    // MARK: Stats
                    HStack(spacing: 12) {
                        StatCard(title: "My\nRequests",      value: vm.totalRequests,       icon: "doc.text.fill",       color: .blue)
                        StatCard(title: "Approved",          value: vm.approvedCount,        icon: "checkmark.circle.fill", color: .green)
                        StatCard(title: "Completed\nOrders", value: vm.completedOrderCount,  icon: "wrench.fill",           color: .purple)
                    }
                    .padding(.horizontal)

                    // MARK: Recent updates
                    SectionHeader(title: "Recent updates")

                    if vm.workRequests.prefix(5).isEmpty {
                        EmptyStateView(
                            icon: "doc.text",
                            title: "No requests yet",
                            subtitle: "Scan a QR code to report an issue"
                        )
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(vm.workRequests.prefix(5)) { req in
                                NavigationLink {
                                    TenantRequestDetailView(vm: vm, request: req)
                                } label: {
                                    WorkRequestRowView(request: req)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Dashboard")
            .refreshable { await vm.loadDashboard() }
            .task { await vm.loadDashboard() }
        }
    }
}

// MARK: - QR Scan View
struct TenantQRScanView: View {
    @ObservedObject var vm: TenantViewModel
    @State private var manualId = ""
    @State private var showImagePicker  = false
    @State private var pickedQRImage: UIImage?
    @State private var showSubmitForm   = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 80)).foregroundStyle(.blue)
                        Text("Scan the QR code on the asset").font(.headline)
                        Text("Or enter the asset ID manually below")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.top, 32)

                    Button {
                        showImagePicker = true
                    } label: {
                        Label("Scan QR from image", systemImage: "photo.fill")
                            .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent).padding(.horizontal)

                    VStack(spacing: 12) {
                        Divider().padding(.horizontal, 40)
                        Text("or enter manually").font(.caption).foregroundStyle(.tertiary)
                        HStack(spacing: 10) {
                            TextField("Asset ID", text: $manualId)
                                .textInputAutocapitalization(.never)
                                .padding(12)
                                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
                            Button {
                                Task { await vm.lookupAsset(byId: manualId.trimmingCharacters(in: .whitespaces)) }
                            } label: {
                                Image(systemName: "magnifyingglass")
                                    .padding(12)
                                    .background(.blue, in: RoundedRectangle(cornerRadius: 10))
                                    .foregroundStyle(.white)
                            }
                            .disabled(manualId.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                        .padding(.horizontal)
                    }

                    if let asset = vm.scannedAsset {
                        GroupBox {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                    Text("Asset found!").font(.headline)
                                }
                                LabeledContent("Name",     value: asset.name)
                                LabeledContent("Tag",      value: asset.assetTag)
                                LabeledContent("Category", value: asset.assetType)
                                Button {
                                    showSubmitForm = true
                                } label: {
                                    Label("Report issue", systemImage: "exclamationmark.bubble.fill")
                                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 12)
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        .padding(.horizontal)
                    }

                    Button {
                        vm.scannedAsset = nil; showSubmitForm = true
                    } label: {
                        Text("Submit without scanning")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Scan QR")
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $pickedQRImage) { img in
                    Task { await vm.lookupAssetFromQRImage(img) }
                }
            }
            .sheet(isPresented: $showSubmitForm) {
                SubmitWorkRequestView(vm: vm, asset: vm.scannedAsset)
            }
            .loadingOverlay(vm.isLoading)
            .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
        }
    }
}

// MARK: - Submit Work Request
struct SubmitWorkRequestView: View {
    @ObservedObject var vm: TenantViewModel
    let asset: Asset?
    @Environment(\.dismiss) private var dismiss

    @State private var description  = ""
    @State private var priority: RequestPriority = .NORMAL
    @State private var images: [UIImage] = []
    @State private var showImagePicker = false

    var body: some View {
        NavigationStack {
            Form {
                if let asset {
                    Section("Asset") {
                        LabeledContent("Name",     value: asset.name)
                        LabeledContent("Tag",      value: asset.assetTag)
                        LabeledContent("Category", value: asset.assetType)
                    }
                }

                Section("Priority") {
                    Picker("Priority", selection: $priority) {
                        ForEach(RequestPriority.allCases, id: \.self) { p in
                            Label(p.rawValue, systemImage: p.icon).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Describe the issue") {
                    TextField("What's the problem?", text: $description, axis: .vertical)
                        .lineLimit(4...8)
                }

                Section("Photos (max 2)") {
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(images.indices, id: \.self) { i in
                                ZStack(alignment: .topTrailing) {
                                    Image(uiImage: images[i])
                                        .resizable().scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                    Button { images.remove(at: i) } label: {
                                        Image(systemName: "xmark.circle.fill").foregroundStyle(.white, .red)
                                    }
                                    .offset(x: 6, y: -6)
                                }
                            }
                            if images.count < 2 {
                                Button { showImagePicker = true } label: {
                                    VStack {
                                        Image(systemName: "camera.fill")
                                        Text("Add").font(.caption2)
                                    }
                                    .frame(width: 100, height: 100)
                                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }
                    }
                }

                Section {
                    Button {
                        Task {
                            await vm.submitWorkRequest(
                                asset: asset,
                                description: description,
                                priority: priority,
                                images: images
                            )
                            dismiss()
                        }
                    } label: {
                        Text("Submit request").font(.headline).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(description.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle("Report issue")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: .constant(nil)) { img in images.append(img) }
            }
            .loadingOverlay(vm.isLoading)
            .alert("Success", isPresented: $vm.showSuccess) {
                Button("OK") { dismiss() }
            } message: { Text(vm.successMessage ?? "") }
        }
    }
}

// MARK: - Tenant Request List
struct TenantRequestListView: View {
    @ObservedObject var vm: TenantViewModel

    var body: some View {
        NavigationStack {
            List {
                if vm.workRequests.isEmpty {
                    EmptyStateView(
                        icon: "doc.text",
                        title: "No requests",
                        subtitle: "Scan a QR code to report your first issue"
                    )
                }
                ForEach(vm.workRequests) { req in
                    NavigationLink {
                        TenantRequestDetailView(vm: vm, request: req)
                    } label: {
                        WorkRequestRowView(request: req)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .navigationTitle("My requests")
            .refreshable { await vm.loadWorkRequests(); await vm.loadDashboard() }
            .task { await vm.loadWorkRequests() }
        }
    }
}

// MARK: - Tenant Request Detail
struct TenantRequestDetailView: View {
    @ObservedObject var vm: TenantViewModel
    let request: WorkRequest

    var workOrder: WorkOrder? { vm.workOrder(for: request) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text(request.requestNumber).font(.title2.bold())
                    Spacer()
                    StatusBadge.forRequestStatus(request.status)
                }
                PriorityBadge(priority: request.priority)

                GroupBox("Issue details") {
                    VStack(alignment: .leading, spacing: 8) {
                        if let name = request.assetName { LabeledContent("Asset", value: name) }
                        if let tag  = request.assetTag  { LabeledContent("Tag",   value: tag)  }
                        Text(request.description).font(.body)
                    }
                }

                if !request.imageUrls.isEmpty {
                    GroupBox("My photos") {
                        ScrollView(.horizontal) {
                            HStack(spacing: 10) {
                                ForEach(request.imageUrls, id: \.self) { url in
                                    RemoteImage(url: url)
                                        .frame(width: 140, height: 140)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                }

                if let comment = request.reviewComment, !comment.isEmpty {
                    GroupBox("Reviewer comment") { Text(comment).font(.subheadline) }
                }

                if let wo = workOrder {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(wo.orderNumber).font(.headline)
                                Spacer()
                                StatusBadge.forOrderStatus(wo.status)
                            }
                            LabeledContent("Technician", value: wo.technicianName)
                            if let started = wo.startedAt {
                                LabeledContent("Started", value: started.formatted(date: .abbreviated, time: .shortened))
                            }
                            if let completed = wo.completedAt {
                                LabeledContent("Completed", value: completed.formatted(date: .abbreviated, time: .shortened))
                            }
                            if wo.status == .COMPLETED {
                                if let before = wo.beforeImageUrl {
                                    Text("Before:").font(.caption.weight(.medium))
                                    RemoteImage(url: before)
                                        .frame(height: 120)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                                if !wo.afterImageUrls.isEmpty {
                                    Text("After:").font(.caption.weight(.medium))
                                    ScrollView(.horizontal) {
                                        HStack {
                                            ForEach(wo.afterImageUrls, id: \.self) { url in
                                                RemoteImage(url: url)
                                                    .frame(width: 100, height: 100)
                                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                            }
                                        }
                                    }
                                }
                                if let sig = wo.signatureImageUrl {
                                    Text("Client signature:").font(.caption.weight(.medium))
                                    RemoteImage(url: sig)
                                        .frame(height: 80)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                    if let name = wo.clientName {
                                        Text("Signed by: \(name)").font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    } label: { Label("Work order", systemImage: "clipboard.fill") }
                }
            }
            .padding()
        }
        .navigationTitle("Request details")
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.loadDashboard() }
    }
}

// MARK: - Tenant Notifications
struct TenantNotificationsView: View {
    @ObservedObject var vm: TenantViewModel

    var body: some View {
        NavigationStack {
            List {
                if vm.notifications.isEmpty {
                    EmptyStateView(
                        icon: "bell",
                        title: "No notifications",
                        subtitle: "Updates about your requests will appear here"
                    )
                }
                ForEach(vm.notifications) { notif in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(notif.isRead ? Color.clear : Color.blue)
                            .frame(width: 8, height: 8)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(notif.title).font(.subheadline.weight(.semibold))
                            Text(notif.message).font(.caption).foregroundStyle(.secondary)
                            if let date = notif.createdAt?.dateValue() {
                                Text(date.formatted(.relative(presentation: .named)))
                                    .font(.caption2).foregroundStyle(.tertiary)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    .onTapGesture { Task { await vm.markNotificationRead(notif) } }
                }
            }
            .navigationTitle("Notifications")
            .task { vm.loadNotifications() }
        }
    }
}

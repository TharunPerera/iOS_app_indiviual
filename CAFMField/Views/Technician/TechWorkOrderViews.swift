
import SwiftUI
import MapKit

struct TechWorkOrderListView: View {
    @ObservedObject var vm: TechnicianViewModel

    var body: some View {
        NavigationStack {
            List {
                if vm.workOrders.isEmpty {
                    EmptyStateView(icon: "clipboard", title: "No work orders", subtitle: "Assigned orders will appear here")
                }
                ForEach(vm.workOrders) { order in
                    NavigationLink { TechWorkOrderDetailView(vm: vm, order: order) } label: {
                        TechOrderRowView(order: order)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Work orders")
            .refreshable { await vm.loadWorkOrders() }
            .task { await vm.loadWorkOrders() }
        }
    }
}

struct TechWorkOrderDetailView: View {
    @ObservedObject var vm: TechnicianViewModel
    @ObservedObject var locationService = LocationService.shared
    let order: WorkOrder

    @State private var showImagePicker = false
    @State private var imagePickerMode: ImagePickerMode = .before
    @State private var pickedImage: UIImage?
    @State private var showHoldSheet = false
    @State private var holdNote = ""
    @State private var showSignature = false
    @State private var showSparePartForm = false

    enum ImagePickerMode { case before, after }

    // Recompute order from VM
    var currentOrder: WorkOrder {
        vm.workOrders.first(where: { $0.id == order.id }) ?? order
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(currentOrder.orderNumber).font(.title2.bold())
                        StatusBadge.forOrderStatus(currentOrder.status)
                    }
                    Spacer()
                    PriorityBadge(priority: currentOrder.priority)
                }

                // Description
                GroupBox("Details") {
                    VStack(alignment: .leading, spacing: 8) {
                        LabeledContent("Asset", value: currentOrder.assetName)
                        LabeledContent("Tag", value: currentOrder.assetTag)
                        Text(currentOrder.description)
                            .font(.body).padding(.top, 4)
                    }
                }

                // Map with boundary
                GroupBox("Location") {
                    AssetMapView(
                        coordinate: CLLocationCoordinate2D(latitude: currentOrder.assetLatitude, longitude: currentOrder.assetLongitude),
                        polygonCoords: nil, // loaded separately if needed
                        title: currentOrder.assetName
                    )
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Button {
                        let coord = CLLocationCoordinate2D(latitude: currentOrder.assetLatitude, longitude: currentOrder.assetLongitude)
                        let placemark = MKPlacemark(coordinate: coord)
                        let item = MKMapItem(placemark: placemark)
                        item.name = currentOrder.assetName
                        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
                    } label: {
                        Label("Navigate", systemImage: "location.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                // ASSIGNED STATE: Capture before + begin work
                if currentOrder.status == .ASSIGNED {
                    assignedSection
                }

                // IN_PROGRESS STATE: Checklist + actions
                if currentOrder.status == .IN_PROGRESS {
                    inProgressSection
                }

                // ON_HOLD STATE: Resume
                if currentOrder.status == .ON_HOLD {
                    onHoldSection
                }

                // COMPLETED STATE: Summary
                if currentOrder.status == .COMPLETED {
                    completedSection
                }

                // KPI Info
                if currentOrder.responseTimeMinutes != nil || currentOrder.resolutionTimeMinutes != nil {
                    kpiSection
                }
            }
            .padding()
        }
        .navigationTitle(currentOrder.orderNumber)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $pickedImage) { img in
                Task {
                    guard let orderId = currentOrder.id else { return }
                    switch imagePickerMode {
                    case .before:
                        await vm.captureBeforeImage(orderId: orderId, image: img)
                    case .after:
                        await vm.addAfterImage(orderId: orderId, image: img, existingUrls: currentOrder.afterImageUrls)
                    }
                }
            }
        }
        .sheet(isPresented: $showSignature) {
            SignatureView { signatureImage, clientName, notes in
                Task {
                    guard let orderId = currentOrder.id else { return }
                    await vm.saveSignature(orderId: orderId, signatureImage: signatureImage, clientName: clientName, notes: notes)
                }
            }
        }
        .sheet(isPresented: $showSparePartForm) {
            SparePartRequestFormView(vm: vm, order: currentOrder)
        }
        .sheet(isPresented: $showHoldSheet) {
            NavigationStack {
                Form {
                    Section("Reason for hold") {
                        TextField("Explain why...", text: $holdNote, axis: .vertical)
                            .lineLimit(3...6)
                    }
                    Section {
                        Button("Confirm hold") {
                            Task {
                                guard let id = currentOrder.id else { return }
                                await vm.holdWork(orderId: id, note: holdNote)
                                showHoldSheet = false
                            }
                        }
                        .disabled(holdNote.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                .navigationTitle("Hold work")
                .navigationBarTitleDisplayMode(.inline)
            }
            .presentationDetents([.medium])
        }
        .loadingOverlay(vm.isLoading)
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
    }

    // MARK: - Assigned Section
    @ViewBuilder
    private var assignedSection: some View {
        GroupBox("Before starting") {
            VStack(spacing: 12) {
                if let url = currentOrder.beforeImageUrl {
                    RemoteImage(url: url)
                        .frame(height: 160)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Label("Before image captured", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green).font(.caption)
                } else {
                    Button {
                        imagePickerMode = .before; showImagePicker = true
                    } label: {
                        Label("Capture before image", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                }

                Button {
                    guard let loc = locationService.currentLocation else { return }
                    Task { let _ = await vm.beginWork(order: currentOrder, currentLocation: loc) }
                } label: {
                    Label("Begin work", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(currentOrder.beforeImageUrl == nil)

                Text("Your location will be verified against the asset boundary before starting.")
                    .font(.caption2).foregroundStyle(.tertiary).multilineTextAlignment(.center)
            }
        }
    }

    // MARK: - In Progress Section
    @ViewBuilder
    private var inProgressSection: some View {
        // Checklist
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Checklist: \(currentOrder.checklistName)")
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    let done = currentOrder.taskCompletions.filter(\.completed).count
                    Text("\(done)/\(currentOrder.taskCompletions.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.blue)
                }
                ForEach(currentOrder.taskCompletions) { task in
                    Button {
                        Task { await vm.toggleTaskCompletion(order: currentOrder, taskId: task.id) }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(task.completed ? .green : .secondary)
                            Text(task.title)
                                .strikethrough(task.completed)
                                .foregroundStyle(task.completed ? .secondary : .primary)
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        } label: { Label("Checklist", systemImage: "checklist") }

        // Action buttons
        HStack(spacing: 12) {
            Button { showHoldSheet = true } label: {
                Label("Hold", systemImage: "pause.fill").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered).tint(.orange)

            Button { showSparePartForm = true } label: {
                Label("Spare parts", systemImage: "shippingbox.fill").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }

        // After images
        GroupBox("After images (\(currentOrder.afterImageUrls.count)/3)") {
            VStack(spacing: 10) {
                if !currentOrder.afterImageUrls.isEmpty {
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(currentOrder.afterImageUrls, id: \.self) { url in
                                RemoteImage(url: url)
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
                if currentOrder.afterImageUrls.count < 3 {
                    Button { imagePickerMode = .after; showImagePicker = true } label: {
                        Label("Add after image", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }

        // Signature
        GroupBox("Client signature") {
            if currentOrder.signatureImageUrl != nil {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    Text("Signature collected").font(.subheadline)
                    if let name = currentOrder.clientName { Text("(\(name))").font(.caption).foregroundStyle(.secondary) }
                }
            } else {
                Button { showSignature = true } label: {
                    Label("Collect signature", systemImage: "pencil.tip")
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
            }
        }

        // Complete button
        Button {
            Task { await vm.completeWorkOrder(currentOrder) }
        } label: {
            Label("Complete work order", systemImage: "checkmark.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity).padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .disabled(!currentOrder.canComplete)

        if !currentOrder.canComplete {
            VStack(alignment: .leading, spacing: 4) {
                Text("To complete, you need:").font(.caption.weight(.medium))
                if !currentOrder.allTasksCompleted { checkItem(false, "All checklist tasks completed") }
                if currentOrder.afterImageUrls.isEmpty { checkItem(false, "At least one after image") }
                if currentOrder.signatureImageUrl == nil { checkItem(false, "Client signature") }
            }
            .padding(.horizontal, 4)
        }
    }

    @ViewBuilder
    private func checkItem(_ done: Bool, _ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(done ? .green : .orange)
                .font(.caption)
            Text(text).font(.caption).foregroundStyle(.secondary)
        }
    }

    // MARK: - On Hold Section
    @ViewBuilder
    private var onHoldSection: some View {
        GroupBox {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "pause.circle.fill").foregroundStyle(.orange)
                    Text("Work is on hold").font(.headline)
                }
                if let note = currentOrder.holdNote {
                    Text("Reason: \(note)").font(.subheadline).foregroundStyle(.secondary)
                }
                Button {
                    Task { await vm.resumeWork(order: currentOrder) }
                } label: {
                    Label("Resume work", systemImage: "play.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    // MARK: - Completed Section
    @ViewBuilder
    private var completedSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                Label("Work completed", systemImage: "checkmark.seal.fill")
                    .font(.headline).foregroundStyle(.green)
                if let at = currentOrder.completedAt {
                    LabeledContent("Completed", value: at.formatted(date: .abbreviated, time: .shortened))
                }
                if let before = currentOrder.beforeImageUrl {
                    Text("Before:").font(.caption.weight(.medium))
                    RemoteImage(url: before).frame(height: 120).clipShape(RoundedRectangle(cornerRadius: 10))
                }
                if !currentOrder.afterImageUrls.isEmpty {
                    Text("After:").font(.caption.weight(.medium))
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(currentOrder.afterImageUrls, id: \.self) { url in
                                RemoteImage(url: url).frame(width: 100, height: 100).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
                if let sig = currentOrder.signatureImageUrl {
                    Text("Signature:").font(.caption.weight(.medium))
                    RemoteImage(url: sig).frame(height: 80).clipShape(RoundedRectangle(cornerRadius: 10))
                    if let name = currentOrder.clientName { Text("Signed by: \(name)").font(.caption).foregroundStyle(.secondary) }
                }
            }
        }
    }

    // MARK: - KPI Section
    @ViewBuilder
    private var kpiSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 6) {
                if let resp = currentOrder.responseTimeMinutes {
                    LabeledContent("Response time", value: String(format: "%.0f min", resp))
                }
                if let res = currentOrder.resolutionTimeMinutes {
                    LabeledContent("Resolution time", value: String(format: "%.0f min", res))
                }
                if currentOrder.totalHoldTimeMinutes > 0 {
                    LabeledContent("Total hold time", value: String(format: "%.0f min", currentOrder.totalHoldTimeMinutes))
                }
            }
        } label: { Label("KPI", systemImage: "chart.bar.fill") }
    }
}

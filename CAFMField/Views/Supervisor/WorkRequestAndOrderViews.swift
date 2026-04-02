
import SwiftUI

// MARK: - Work Request Review List
struct WorkRequestReviewListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var filterStatus: RequestStatus?

    var body: some View {
        NavigationStack {
            List {
                Picker("Filter", selection: $filterStatus) {
                    Text("All").tag(nil as RequestStatus?)
                    ForEach(RequestStatus.allCases, id: \.self) { s in
                        Text(s.rawValue.capitalized).tag(s as RequestStatus?)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .padding(.horizontal)

                let filtered = filterStatus == nil ? vm.workRequests : vm.workRequests.filter { $0.status == filterStatus }
                if filtered.isEmpty {
                    EmptyStateView(icon: "doc.text", title: "No requests", subtitle: "Work requests from tenants appear here")
                }
                ForEach(filtered) { request in
                    NavigationLink {
                        WorkRequestReviewDetailView(vm: vm, request: request)
                    } label: {
                        WorkRequestRowView(request: request)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Work requests")
            .refreshable { await vm.loadWorkRequests() }
            .task { await vm.loadWorkRequests() }
        }
    }
}

// MARK: - Work Request Review Detail
struct WorkRequestReviewDetailView: View {
    @ObservedObject var vm: SupervisorViewModel
    let request: WorkRequest
    @State private var comment = ""
    @State private var showCreateOrder = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Text(request.requestNumber).font(.title2.bold())
                    Spacer()
                    PriorityBadge(priority: request.priority)
                }

                StatusBadge.forRequestStatus(request.status)

                GroupBox("Details") {
                    VStack(alignment: .leading, spacing: 8) {
                        LabeledContent("Tenant", value: request.tenantName)
                        if let asset = request.assetName { LabeledContent("Asset", value: asset) }
                        if let tag = request.assetTag { LabeledContent("Tag", value: tag) }
                        Text(request.description)
                            .font(.body)
                            .padding(.top, 4)
                    }
                }

                // Images
                if !request.imageUrls.isEmpty {
                    GroupBox("Photos") {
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

                // Actions (only for PENDING)
                if request.status == .PENDING {
                    GroupBox("Review") {
                        VStack(spacing: 12) {
                            TextField("Comment", text: $comment, axis: .vertical)
                                .lineLimit(3...6)

                            HStack(spacing: 12) {
                                Button {
                                    Task {
                                        await vm.reviewRequest(request, approved: false, comment: comment)
                                        dismiss()
                                    }
                                } label: {
                                    Label("Reject", systemImage: "xmark.circle.fill")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                                .tint(.red)

                                Button {
                                    Task {
                                        await vm.reviewRequest(request, approved: true, comment: comment)
                                        showCreateOrder = true
                                    }
                                } label: {
                                    Label("Approve", systemImage: "checkmark.circle.fill")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                }

                // Create work order (after approval)
                if request.status == .APPROVED {
                    Button {
                        showCreateOrder = true
                    } label: {
                        Label("Create work order", systemImage: "plus.rectangle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .navigationTitle("Review request")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreateOrder) {
            CreateWorkOrderView(vm: vm, request: request)
        }
        .loadingOverlay(vm.isLoading)
    }
}

// MARK: - Create Work Order
struct CreateWorkOrderView: View {
    @ObservedObject var vm: SupervisorViewModel
    let request: WorkRequest
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTechId: String?
    @State private var selectedChecklistId: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Request info") {
                    LabeledContent("Request", value: request.requestNumber)
                    LabeledContent("Priority", value: request.priority.rawValue)
                    if let name = request.assetName { LabeledContent("Asset", value: name) }
                }

                Section("Assign technician") {
                    if vm.technicians.isEmpty {
                        Text("No technicians available")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(vm.technicians) { tech in
                        Button {
                            selectedTechId = tech.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(tech.fullName).foregroundStyle(.primary)
                                    Text(tech.specialization ?? "General")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if !tech.isAvailable {
                                    Text("Busy").font(.caption).foregroundStyle(.orange)
                                }
                                if selectedTechId == tech.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .disabled(!tech.isAvailable)
                    }
                }

                Section("Assign checklist") {
                    if vm.checklists.isEmpty {
                        Text("No checklists. Create one first.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(vm.checklists) { cl in
                        Button {
                            selectedChecklistId = cl.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(cl.name).foregroundStyle(.primary)
                                    Text("\(cl.tasks.count) tasks")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if selectedChecklistId == cl.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Create work order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        guard let techId = selectedTechId,
                              let clId = selectedChecklistId,
                              let tech = vm.technicians.first(where: { $0.id == techId }),
                              let cl = vm.checklists.first(where: { $0.id == clId }) else { return }
                        Task {
                            await vm.createWorkOrder(
                                request: request,
                                technicianId: techId,
                                technicianName: tech.fullName,
                                checklistId: clId,
                                checklistName: cl.name,
                                checklist: cl
                            )
                            dismiss()
                        }
                    }
                    .disabled(selectedTechId == nil || selectedChecklistId == nil)
                }
            }
            .task {
                await vm.loadTechnicians()
                await vm.loadChecklists()
            }
        }
    }
}

// MARK: - Work Order List (Supervisor view all)
struct WorkOrderListView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        NavigationStack {
            List {
                if vm.workOrders.isEmpty {
                    EmptyStateView(icon: "clipboard", title: "No work orders", subtitle: "Create work orders from approved requests")
                }
                ForEach(vm.workOrders) { order in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(order.orderNumber).font(.subheadline.weight(.semibold))
                            Spacer()
                            StatusBadge.forOrderStatus(order.status)
                        }
                        Text(order.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        HStack {
                            Label(order.technicianName, systemImage: "person.fill")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            PriorityBadge(priority: order.priority)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Work orders")
            .refreshable { await vm.loadWorkOrders() }
            .task { await vm.loadWorkOrders() }
        }
    }
}

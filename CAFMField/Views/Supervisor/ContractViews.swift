
import SwiftUI

struct ContractListView: View {
    @ObservedObject var vm: SupervisorViewModel
    let company: Company
    @State private var showForm = false
    @State private var editingContract: Contract?

    var body: some View {
        List {
            if vm.contracts.isEmpty && !vm.isLoading {
                EmptyStateView(icon: "doc.text", title: "No contracts", subtitle: "Tap + to create a contract")
            }
            ForEach(vm.contracts) { contract in
                NavigationLink {
                    AssetListView(vm: vm, contract: contract)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(contract.contractName).font(.headline)
                        HStack {
                            Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
                            Image(systemName: "arrow.right")
                                .font(.caption2)
                            Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(contract.services, id: \.self) { svc in
                                    Text(svc)
                                        .font(.caption2.weight(.medium))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(.blue.opacity(0.1), in: Capsule())
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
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
        .navigationTitle(company.companyName)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { editingContract = nil; showForm = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showForm) {
            ContractFormView(vm: vm, company: company, existing: editingContract)
        }
        .task { await vm.loadContracts(companyId: company.id) }
        .refreshable { await vm.loadContracts(companyId: company.id) }
    }
}

struct ContractFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    let company: Company
    var existing: Contract?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var startDate = Date()
    @State private var endDate = Calendar.current.date(byAdding: .year, value: 1, to: Date())!
    @State private var selectedServices: Set<String> = []

    private let availableServices = ["Electrical Systems", "Plumbing Systems", "HVAC & Mechanical", "Civil & Masonry", "Carpentry & Joinery", "Elevator Maintenance", "Roofing Systems", "Automation Systems", "Lighting Systems"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Contract details") {
                    TextField("Contract name", text: $name)
                    DatePicker("Start date", selection: $startDate, displayedComponents: .date)
                    DatePicker("End date", selection: $endDate, displayedComponents: .date)
                }
                Section("Services") {
                    ForEach(availableServices, id: \.self) { service in
                        Button {
                            if selectedServices.contains(service) {
                                selectedServices.remove(service)
                            } else {
                                selectedServices.insert(service)
                            }
                        } label: {
                            HStack {
                                Text(service).foregroundStyle(.primary)
                                Spacer()
                                if selectedServices.contains(service) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(existing == nil ? "New contract" : "Edit contract")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await vm.saveContract(
                                name: name, companyId: company.id ?? "",
                                companyName: company.companyName,
                                start: startDate, end: endDate,
                                services: Array(selectedServices),
                                existing: existing
                            )
                            dismiss()
                        }
                    }
                    .disabled(name.isEmpty || selectedServices.isEmpty)
                }
            }
            .onAppear {
                if let c = existing {
                    name = c.contractName; startDate = c.startDate
                    endDate = c.endDate; selectedServices = Set(c.services)
                }
            }
        }
    }
}

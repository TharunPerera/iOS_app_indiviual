
import SwiftUI

struct CompanyListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var showForm = false
    @State private var editingCompany: Company?

    var body: some View {
        NavigationStack {
            List {
                if vm.companies.isEmpty && !vm.isLoading {
                    EmptyStateView(icon: "building.2", title: "No companies", subtitle: "Tap + to add your first company")
                }
                ForEach(vm.companies) { company in
                    NavigationLink {
                        ContractListView(vm: vm, company: company)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(company.companyName).font(.headline)
                            Text(company.contactEmail).font(.caption).foregroundStyle(.secondary)
                            Text(company.address).font(.caption).foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            Task { await vm.deleteCompany(company) }
                        } label: { Label("Delete", systemImage: "trash") }

                        Button {
                            editingCompany = company
                            showForm = true
                        } label: { Label("Edit", systemImage: "pencil") }
                            .tint(.orange)
                    }
                }
            }
            .navigationTitle("Companies")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editingCompany = nil; showForm = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showForm) {
                CompanyFormView(vm: vm, existing: editingCompany)
            }
            .refreshable { await vm.loadCompanies() }
            .task { await vm.loadCompanies() }
            .loadingOverlay(vm.isLoading)
        }
    }
}

struct CompanyFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: Company?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var address = ""

    var isEdit: Bool { existing != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Company details") {
                    TextField("Company name", text: $name)
                    TextField("Contact email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("Contact phone", text: $phone)
                        .keyboardType(.phonePad)
                    TextField("Address", text: $address)
                }
            }
            .navigationTitle(isEdit ? "Edit company" : "New company")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await vm.saveCompany(name: name, email: email, phone: phone, address: address, existing: existing)
                            dismiss()
                        }
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                if let c = existing {
                    name = c.companyName; email = c.contactEmail
                    phone = c.contactPhone; address = c.address
                }
            }
        }
    }
}

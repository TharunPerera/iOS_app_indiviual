
import SwiftUI

// MARK: - Spare Parts Review
struct SparePartsReviewListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var reviewComment = ""

    var body: some View {
        List {
            if vm.sparePartsRequests.isEmpty {
                EmptyStateView(icon: "shippingbox", title: "No requests", subtitle: "Technician spare parts requests appear here")
            }
            ForEach(vm.sparePartsRequests) { req in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(req.orderNumber).font(.subheadline.weight(.semibold))
                        Spacer()
                        StatusBadge(req.status, color: req.status == "PENDING" ? .orange : req.status == "APPROVED" ? .green : .red)
                    }
                    LabeledContent("Item", value: req.itemName)
                    LabeledContent("Quantity", value: "\(req.quantity)")
                    LabeledContent("Technician", value: req.technicianName)
                    if let notes = req.notes { Text(notes).font(.caption).foregroundStyle(.secondary) }

                    if req.status == "PENDING" {
                        HStack(spacing: 12) {
                            Button {
                                Task { await vm.reviewSparePart(req, approved: false, comment: "Rejected") }
                            } label: { Text("Reject").frame(maxWidth: .infinity) }
                                .buttonStyle(.bordered).tint(.red)
                            Button {
                                Task { await vm.reviewSparePart(req, approved: true, comment: "Approved") }
                            } label: { Text("Approve").frame(maxWidth: .infinity) }
                                .buttonStyle(.borderedProminent)
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Spare parts")
        .task { await vm.loadSparePartsRequests() }
        .refreshable { await vm.loadSparePartsRequests() }
    }
}

// MARK: - Create Technician
struct CreateTechnicianView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var phone = ""
    @State private var specialization = "Electrical"

    private let specializations = ["Electrical", "Plumbing", "HVAC", "Civil", "Carpentry", "General"]

    var body: some View {
        Form {
            Section("Personal info") {
                TextField("First name", text: $firstName)
                TextField("Last name", text: $lastName)
                TextField("Phone", text: $phone).keyboardType(.phonePad)
            }
            Section("Account") {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress).textInputAutocapitalization(.never)
                SecureField("Password (min 6 chars)", text: $password)
            }
            Section("Specialization") {
                Picker("Specialization", selection: $specialization) {
                    ForEach(specializations, id: \.self) { Text($0) }
                }
            }
            Section {
                Button {
                    Task {
                        await vm.createTechnician(email: email, password: password, firstName: firstName, lastName: lastName, phone: phone, specialization: specialization)
                    }
                } label: {
                    Text("Create technician").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(firstName.isEmpty || email.isEmpty || password.count < 6)
            }
        }
        .navigationTitle("Register technician")
        .loadingOverlay(vm.isLoading)
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") { dismiss() } } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
    }
}

// MARK: - Create Tenant
struct CreateTenantView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var phone = ""
    @State private var selectedCompanyId = ""
    @State private var selectedContractId = ""

    var body: some View {
        Form {
            Section("Personal info") {
                TextField("First name", text: $firstName)
                TextField("Last name", text: $lastName)
                TextField("Phone", text: $phone).keyboardType(.phonePad)
            }
            Section("Account") {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress).textInputAutocapitalization(.never)
                SecureField("Password (min 6 chars)", text: $password)
            }
            Section("Assignment") {
                Picker("Company", selection: $selectedCompanyId) {
                    Text("Select...").tag("")
                    ForEach(vm.companies) { c in
                        Text(c.companyName).tag(c.id ?? "")
                    }
                }
                Picker("Contract", selection: $selectedContractId) {
                    Text("Select...").tag("")
                    ForEach(vm.contracts.filter { $0.companyId == selectedCompanyId }) { c in
                        Text(c.contractName).tag(c.id ?? "")
                    }
                }
            }
            Section {
                Button {
                    Task {
                        await vm.createTenant(email: email, password: password, firstName: firstName, lastName: lastName, phone: phone, companyId: selectedCompanyId, contractId: selectedContractId)
                    }
                } label: { Text("Create tenant").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent)
                    .disabled(firstName.isEmpty || email.isEmpty || password.count < 6 || selectedCompanyId.isEmpty)
            }
        }
        .navigationTitle("Register tenant")
        .task {
            await vm.loadCompanies()
            await vm.loadContracts()
        }
        .loadingOverlay(vm.isLoading)
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") { dismiss() } } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
    }
}

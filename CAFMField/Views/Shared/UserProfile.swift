//
//  UserProfile.swift
//  CAFMField
//
//  Created by COBSC242-046 on 2026-04-03.
//

import SwiftUI

// MARK: - Shared Profile Sheet
// Used by Supervisor, Technician, and Tenant dashboards.
// Triggered when the user taps the profile avatar in their dashboard header.

struct UserProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showEditProfile = false
    @State private var showSignOutConfirm = false

    var user: AppUser? { authVM.currentUser }

    var body: some View {
        NavigationStack {
            List {

                // MARK: Avatar + Name Header
                Section {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(roleColor.opacity(0.15))
                                .frame(width: 72, height: 72)
                            Text(initials)
                                .font(.title2.bold())
                                .foregroundStyle(roleColor)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(user?.fullName ?? "—")
                                .font(.title3.bold())
                            Text(user?.email ?? "—")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(user?.role.rawValue.capitalized ?? "—")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 3)
                                .background(roleColor.opacity(0.12), in: Capsule())
                                .foregroundStyle(roleColor)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 10)
                }

                // MARK: Account Details
                Section("Account details") {
                    LabeledContent("First name", value: user?.firstName ?? "—")
                    LabeledContent("Last name",  value: user?.lastName  ?? "—")
                    LabeledContent("Phone",       value: user?.phone     ?? "—")
                    LabeledContent("Role",        value: user?.role.rawValue.capitalized ?? "—")

                    if let spec = user?.specialization {
                        LabeledContent("Specialization", value: spec)
                    }
                    if let cid = user?.companyId, !cid.isEmpty {
                        LabeledContent("Company ID", value: cid)
                    }
                }

                // MARK: Edit Profile
                Section {
                    Button {
                        showEditProfile = true
                    } label: {
                        Label("Edit profile", systemImage: "pencil")
                            .foregroundStyle(.primary)
                    }
                }

                // MARK: Sign Out
                Section {
                    Button(role: .destructive) {
                        showSignOutConfirm = true
                    } label: {
                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("My Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
                    .environmentObject(authVM)
            }
            .confirmationDialog(
                "Are you sure you want to sign out?",
                isPresented: $showSignOutConfirm,
                titleVisibility: .visible
            ) {
                Button("Sign out", role: .destructive) {
                    dismiss()
                    // Small delay so sheet dismisses cleanly before state change
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        authVM.signOut()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: Helpers
    private var initials: String {
        let f = user?.firstName.prefix(1) ?? ""
        let l = user?.lastName.prefix(1) ?? ""
        return "\(f)\(l)".uppercased()
    }

    private var roleColor: Color {
        switch user?.role {
        case .supervisor: return .orange
        case .technician: return .blue
        case .tenant:     return .purple
        case .none:       return .gray
        }
    }
}

// MARK: - Edit Profile View
// Shared edit form for all roles.
// Only edits fields common to every role (name, phone).
// Technicians also see specialization picker.

struct EditProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var firstName      = ""
    @State private var lastName       = ""
    @State private var phone          = ""
    @State private var specialization = "General"

    @State private var isSaving   = false
    @State private var showSuccess = false
    @State private var showError   = false
    @State private var errorMsg    = ""

    private let specializations = [
        "Electrical", "Plumbing", "HVAC",
        "Civil", "Carpentry", "Elevator", "General"
    ]

    var isTechnician: Bool { authVM.currentUser?.role == .technician }

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal information") {
                    TextField("First name", text: $firstName)
                    TextField("Last name",  text: $lastName)
                    TextField("Phone",      text: $phone)
                        .keyboardType(.phonePad)
                }

                if isTechnician {
                    Section("Specialization") {
                        Picker("Specialization", selection: $specialization) {
                            ForEach(specializations, id: \.self) { Text($0) }
                        }
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await saveProfile() }
                    }
                    .disabled(firstName.isEmpty || lastName.isEmpty || isSaving)
                }
            }
            .onAppear { prefillFields() }
            .loadingOverlay(isSaving)
            .alert("Saved", isPresented: $showSuccess) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your profile has been updated.")
            }
            .alert("Error", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMsg)
            }
        }
    }

    // MARK: - Helpers

    private func prefillFields() {
        firstName      = authVM.currentUser?.firstName      ?? ""
        lastName       = authVM.currentUser?.lastName       ?? ""
        phone          = authVM.currentUser?.phone          ?? ""
        specialization = authVM.currentUser?.specialization ?? "General"
    }

    private func saveProfile() async {
        guard let uid = authVM.currentUser?.id else { return }
        isSaving = true

        var data: [String: Any] = [
            "firstName": firstName,
            "lastName":  lastName,
            "phone":     phone
        ]
        if isTechnician {
            data["specialization"] = specialization
        }

        do {
            try await FirestoreService.shared.updateUserProfile(uid: uid, data: data)

            // Refresh local user object
            if let updated = try await FirestoreService.shared.getUser(uid: uid) {
                await MainActor.run { authVM.currentUser = updated }
            }
            showSuccess = true
        } catch {
            errorMsg = error.localizedDescription
            showError = true
        }
        isSaving = false
    }
}

// MARK: - Profile Avatar Button
// Reusable button used in each dashboard header.
// Tap opens UserProfileView as a sheet.

struct ProfileAvatarButton: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showProfile = false

    var body: some View {
        Button {
            showProfile = true
        } label: {
            ZStack {
                Circle()
                    .fill(roleColor.opacity(0.15))
                    .frame(width: 40, height: 40)
                Text(initials)
                    .font(.subheadline.bold())
                    .foregroundStyle(roleColor)
            }
        }
        .sheet(isPresented: $showProfile) {
            UserProfileView()
                .environmentObject(authVM)
        }
    }

    private var initials: String {
        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
        return "\(f)\(l)".uppercased()
    }

    private var roleColor: Color {
        switch authVM.currentUser?.role {
        case .supervisor: return .orange
        case .technician: return .blue
        case .tenant:     return .purple
        case .none:       return .gray
        }
    }
}

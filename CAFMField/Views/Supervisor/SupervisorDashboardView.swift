//
//import SwiftUI
//
//struct SupervisorDashboardView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 24) {
//                    // Welcome
//                    HStack {
//                        VStack(alignment: .leading, spacing: 4) {
//                            Text("Welcome back")
//                                .font(.subheadline)
//                                .foregroundStyle(.secondary)
//                            Text(authVM.currentUser?.fullName ?? "Supervisor")
//                                .font(.title2.bold())
//                        }
//                        Spacer()
//                        Image(systemName: "person.circle.fill")
//                            .font(.system(size: 40))
//                            .foregroundStyle(.secondary)
//                    }
//                    .padding(.horizontal)
//
//                    // Stats
//                    HStack(spacing: 12) {
//                        StatCard(title: "Pending\nRequests", value: vm.pendingCount, icon: "clock.fill", color: .orange)
//                        StatCard(title: "Active\nOrders", value: vm.activeCount, icon: "wrench.fill", color: .blue)
//                        StatCard(title: "Completed", value: vm.completedCount, icon: "checkmark.circle.fill", color: .green)
//                    }
//                    .padding(.horizontal)
//
//                    // Recent requests preview
//                    SectionHeader(title: "Recent requests")
//                    if vm.workRequests.prefix(5).isEmpty {
//                        EmptyStateView(icon: "doc.text", title: "No requests yet", subtitle: "Tenant requests will appear here")
//                    } else {
//                        LazyVStack(spacing: 8) {
//                            ForEach(vm.workRequests.prefix(5)) { req in
//                                WorkRequestRowView(request: req)
//                            }
//                        }
//                        .padding(.horizontal)
//                    }
//                }
//                .padding(.vertical)
//            }
//            .navigationTitle("Dashboard")
//            .refreshable {
//                await vm.loadDashboard()
//                await vm.loadWorkRequests()
//            }
//            .task {
//                await vm.loadDashboard()
//                await vm.loadWorkRequests()
//            }
//        }
//    }
//}
//
//struct WorkRequestRowView: View {
//    let request: WorkRequest
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 8) {
//            HStack {
//                Text(request.requestNumber)
//                    .font(.subheadline.weight(.semibold))
//                Spacer()
//                PriorityBadge(priority: request.priority)
//            }
//            Text(request.description)
//                .font(.subheadline)
//                .foregroundStyle(.secondary)
//                .lineLimit(2)
//            HStack {
//                if let name = request.assetName {
//                    Label(name, systemImage: "wrench.fill")
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                }
//                Spacer()
//                StatusBadge.forRequestStatus(request.status)
//            }
//        }
//        .padding(14)
//        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
//    }
//}


import SwiftUI

// MARK: - Supervisor Dashboard View
struct SupervisorDashboardView: View {
    @ObservedObject var vm: SupervisorViewModel
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // MARK: Header with profile avatar
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Welcome back")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(authVM.currentUser?.fullName ?? "Supervisor")
                                .font(.title2.bold())
                        }
                        Spacer()
                        // Tap to open profile sheet
                        ProfileAvatarButton()
                            .environmentObject(authVM)
                    }
                    .padding(.horizontal)

                    // MARK: Stats
                    HStack(spacing: 12) {
                        StatCard(
                            title: "Pending\nRequests",
                            value: vm.pendingCount,
                            icon: "clock.fill",
                            color: .orange
                        )
                        StatCard(
                            title: "Active\nOrders",
                            value: vm.activeCount,
                            icon: "wrench.fill",
                            color: .blue
                        )
                        StatCard(
                            title: "Completed",
                            value: vm.completedCount,
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                    }
                    .padding(.horizontal)

                    // MARK: Recent requests preview
                    SectionHeader(title: "Recent requests")

                    if vm.workRequests.prefix(5).isEmpty {
                        EmptyStateView(
                            icon: "doc.text",
                            title: "No requests yet",
                            subtitle: "Tenant requests will appear here"
                        )
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(vm.workRequests.prefix(5)) { req in
                                WorkRequestRowView(request: req)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Dashboard")
            .refreshable {
                await vm.loadDashboard()
                await vm.loadWorkRequests()
            }
            .task {
                await vm.loadDashboard()
                await vm.loadWorkRequests()
            }
        }
    }
}

// MARK: - Work Request Row (shared helper used in supervisor dashboard)
struct WorkRequestRowView: View {
    let request: WorkRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(request.requestNumber)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                PriorityBadge(priority: request.priority)
            }
            Text(request.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            HStack {
                if let name = request.assetName {
                    Label(name, systemImage: "wrench.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                StatusBadge.forRequestStatus(request.status)
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

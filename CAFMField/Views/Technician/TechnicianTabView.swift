//
//import SwiftUI
//
//struct TechnicianTabView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var vm = TechnicianViewModel()
//
//    var body: some View {
//        TabView {
//            TechnicianDashboardView(vm: vm)
//                .tabItem { Label("Home", systemImage: "house.fill") }
//
//            TechCreateAssetView(vm: vm)
//                .tabItem { Label("Assets", systemImage: "wrench.and.screwdriver") }
//
//            TechWorkOrderListView(vm: vm)
//                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
//
//            TechProfileView(vm: vm)
//                .tabItem { Label("Profile", systemImage: "person.fill") }
//        }
//    }
//}
//
//struct TechnicianDashboardView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 24) {
//                    HStack {
//                        VStack(alignment: .leading, spacing: 4) {
//                            Text("Welcome back")
//                                .font(.subheadline).foregroundStyle(.secondary)
//                            Text(authVM.currentUser?.fullName ?? "Technician")
//                                .font(.title2.bold())
//                        }
//                        Spacer()
//                    }
//                    .padding(.horizontal)
//
//                    HStack(spacing: 12) {
//                        StatCard(title: "Assigned", value: vm.assignedCount, icon: "tray.full.fill", color: .blue)
//                        StatCard(title: "In progress", value: vm.inProgressCount, icon: "wrench.fill", color: .orange)
//                        StatCard(title: "Completed", value: vm.completedCount, icon: "checkmark.circle.fill", color: .green)
//                    }
//                    .padding(.horizontal)
//
//                    SectionHeader(title: "Active work orders")
//                    let active = vm.workOrders.filter { $0.status == .ASSIGNED || $0.status == .IN_PROGRESS }
//                    if active.isEmpty {
//                        EmptyStateView(icon: "clipboard", title: "All clear", subtitle: "No active work orders")
//                    } else {
//                        LazyVStack(spacing: 8) {
//                            ForEach(active) { order in
//                                NavigationLink { TechWorkOrderDetailView(vm: vm, order: order) } label: {
//                                    TechOrderRowView(order: order)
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
//            .refreshable { await vm.loadDashboard(); await vm.loadWorkOrders() }
//            .task { await vm.loadDashboard(); await vm.loadWorkOrders() }
//        }
//    }
//}
//
//struct TechOrderRowView: View {
//    let order: WorkOrder
//    var body: some View {
//        VStack(alignment: .leading, spacing: 8) {
//            HStack {
//                Text(order.orderNumber).font(.subheadline.weight(.semibold))
//                Spacer()
//                StatusBadge.forOrderStatus(order.status)
//            }
//            Text(order.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
//            HStack {
//                Label(order.assetName, systemImage: "wrench.fill")
//                    .font(.caption).foregroundStyle(.secondary)
//                Spacer()
//                PriorityBadge(priority: order.priority)
//            }
//        }
//        .padding(14)
//        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
//    }
//}
//
//struct TechProfileView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    var body: some View {
//        NavigationStack {
//            List {
//                Section {
//                    HStack(spacing: 14) {
//                        Image(systemName: "person.crop.circle.fill")
//                            .font(.system(size: 50)).foregroundStyle(.blue)
//                        VStack(alignment: .leading) {
//                            Text(authVM.currentUser?.fullName ?? "").font(.headline)
//                            Text(authVM.currentUser?.email ?? "").font(.caption).foregroundStyle(.secondary)
//                            Text(authVM.currentUser?.specialization ?? "General")
//                                .font(.caption).foregroundStyle(.blue)
//                        }
//                    }
//                    .padding(.vertical, 4)
//                }
//                Section {
//                    Button(role: .destructive) { authVM.signOut() } label: {
//                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
//                    }
//                }
//            }
//            .navigationTitle("Profile")
//        }
//    }
//}



import SwiftUI

// MARK: - Technician Tab View
struct TechnicianTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = TechnicianViewModel()

    var body: some View {
        TabView {
            TechnicianDashboardView(vm: vm)
                .tabItem { Label("Home",   systemImage: "house.fill") }

            TechCreateAssetView(vm: vm)
                .tabItem { Label("Assets", systemImage: "wrench.and.screwdriver") }

            TechWorkOrderListView(vm: vm)
                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
        }
        // Note: Profile is accessed via the avatar button in the dashboard header,
        // not as a separate tab — keeps the tab bar clean.
    }
}

// MARK: - Technician Dashboard
struct TechnicianDashboardView: View {
    @ObservedObject var vm: TechnicianViewModel
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // MARK: Header with profile avatar
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Welcome back")
                                .font(.subheadline).foregroundStyle(.secondary)
                            Text(authVM.currentUser?.fullName ?? "Technician")
                                .font(.title2.bold())
                        }
                        Spacer()
                        // Tap avatar to open profile sheet
                        ProfileAvatarButton()
                            .environmentObject(authVM)
                    }
                    .padding(.horizontal)

                    // MARK: Stats
                    HStack(spacing: 12) {
                        StatCard(title: "Assigned",    value: vm.assignedCount,   icon: "tray.full.fill",      color: .blue)
                        StatCard(title: "In progress", value: vm.inProgressCount, icon: "wrench.fill",          color: .orange)
                        StatCard(title: "Completed",   value: vm.completedCount,  icon: "checkmark.circle.fill", color: .green)
                    }
                    .padding(.horizontal)

                    // MARK: Active orders preview
                    SectionHeader(title: "Active work orders")

                    let active = vm.workOrders.filter {
                        $0.status == .ASSIGNED || $0.status == .IN_PROGRESS
                    }

                    if active.isEmpty {
                        EmptyStateView(
                            icon: "clipboard",
                            title: "All clear",
                            subtitle: "No active work orders"
                        )
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(active) { order in
                                NavigationLink {
                                    TechWorkOrderDetailView(vm: vm, order: order)
                                } label: {
                                    TechOrderRowView(order: order)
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
            .refreshable {
                await vm.loadDashboard()
                await vm.loadWorkOrders()
            }
            .task {
                await vm.loadDashboard()
                await vm.loadWorkOrders()
            }
        }
    }
}

// MARK: - Tech Order Row
struct TechOrderRowView: View {
    let order: WorkOrder

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(order.orderNumber).font(.subheadline.weight(.semibold))
                Spacer()
                StatusBadge.forOrderStatus(order.status)
            }
            Text(order.description)
                .font(.caption).foregroundStyle(.secondary).lineLimit(2)
            HStack {
                Label(order.assetName, systemImage: "wrench.fill")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                PriorityBadge(priority: order.priority)
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

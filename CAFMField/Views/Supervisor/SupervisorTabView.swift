
import SwiftUI

struct SupervisorTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = SupervisorViewModel()

    var body: some View {
        TabView {
            SupervisorDashboardView(vm: vm)
                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }

            CompanyListView(vm: vm)
                .tabItem { Label("Companies", systemImage: "building.2.fill") }

            WorkRequestReviewListView(vm: vm)
                .tabItem { Label("Requests", systemImage: "doc.text.fill") }

            WorkOrderListView(vm: vm)
                .tabItem { Label("Orders", systemImage: "clipboard.fill") }

            SupervisorMoreView(vm: vm)
                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
        }
    }
}

struct SupervisorMoreView: View {
    @ObservedObject var vm: SupervisorViewModel
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Management") {
                    NavigationLink { ChecklistListView(vm: vm) } label: {
                        Label("Checklists", systemImage: "checklist")
                    }
                    NavigationLink { SparePartsReviewListView(vm: vm) } label: {
                        Label("Spare parts requests", systemImage: "shippingbox.fill")
                    }
                }
                Section("Users") {
                    NavigationLink { CreateTechnicianView(vm: vm) } label: {
                        Label("Register technician", systemImage: "person.badge.plus")
                    }
                    NavigationLink { CreateTenantView(vm: vm) } label: {
                        Label("Register tenant", systemImage: "person.crop.circle.badge.plus")
                    }
                }
                Section {
                    Button(role: .destructive) { authVM.signOut() } label: {
                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("More")
        }
    }
}

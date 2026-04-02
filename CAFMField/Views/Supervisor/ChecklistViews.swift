
import SwiftUI

struct ChecklistListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var showForm = false

    var body: some View {
        List {
            if vm.checklists.isEmpty {
                EmptyStateView(icon: "checklist", title: "No checklists", subtitle: "Create checklists to assign to work orders")
            }
            ForEach(vm.checklists) { cl in
                VStack(alignment: .leading, spacing: 8) {
                    Text(cl.name).font(.headline)
                    ForEach(cl.tasks.sorted(by: { $0.order < $1.order })) { task in
                        HStack(spacing: 8) {
                            Image(systemName: "circle")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(task.title)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.vertical, 4)
                .swipeActions {
                    Button(role: .destructive) {
                        Task { await vm.deleteChecklist(cl) }
                    } label: { Label("Delete", systemImage: "trash") }
                }
            }
        }
        .navigationTitle("Checklists")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showForm = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showForm) { ChecklistFormView(vm: vm) }
        .task { await vm.loadChecklists() }
    }
}

struct ChecklistFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var tasks: [String] = [""]

    var body: some View {
        NavigationStack {
            Form {
                Section("Checklist name") {
                    TextField("e.g. Plumbing repair checklist", text: $name)
                }
                Section("Tasks") {
                    ForEach(tasks.indices, id: \.self) { i in
                        HStack {
                            Text("\(i + 1).")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(width: 24)
                            TextField("Task description", text: $tasks[i])
                            if tasks.count > 1 {
                                Button { tasks.remove(at: i) } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Button { tasks.append("") } label: {
                        Label("Add task", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle("New checklist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let filtered = tasks.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                        Task { await vm.saveChecklist(name: name, taskTitles: filtered); dismiss() }
                    }
                    .disabled(name.isEmpty || tasks.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty })
                }
            }
        }
    }
}

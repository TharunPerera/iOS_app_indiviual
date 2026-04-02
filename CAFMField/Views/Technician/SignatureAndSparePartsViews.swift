
import SwiftUI
import PencilKit

// MARK: - PencilKit Signature View
struct SignatureView: View {
    let onSave: (UIImage, String, String?) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var canvasView = PKCanvasView()
    @State private var clientName = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Client info
                VStack(alignment: .leading, spacing: 8) {
                    Text("Client name")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    TextField("Full name", text: $clientName)
                        .padding(12)
                        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))

                    Text("Notes (optional)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    TextField("Additional notes", text: $notes)
                        .padding(12)
                        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal)

                // Signature canvas
                VStack(spacing: 8) {
                    Text("Sign below")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)

                    PencilKitCanvasView(canvasView: $canvasView)
                        .frame(height: 200)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(.secondary.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.horizontal)

                    // Signature line
                    Rectangle()
                        .fill(.secondary.opacity(0.4))
                        .frame(height: 1)
                        .padding(.horizontal, 60)
                        .offset(y: -30)
                }

                // Actions
                HStack(spacing: 16) {
                    Button {
                        canvasView.drawing = PKDrawing()
                    } label: {
                        Label("Clear", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        let image = canvasView.drawing.image(
                            from: canvasView.bounds,
                            scale: UIScreen.main.scale
                        )
                        onSave(image, clientName, notes.isEmpty ? nil : notes)
                        dismiss()
                    } label: {
                        Label("Save", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(clientName.isEmpty || canvasView.drawing.strokes.isEmpty)
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top)
            .navigationTitle("Client signature")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - PencilKit UIKit Wrapper
struct PencilKitCanvasView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
        canvasView.backgroundColor = .white
        canvasView.isOpaque = false
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}

// MARK: - Spare Part Request Form
struct SparePartRequestFormView: View {
    @ObservedObject var vm: TechnicianViewModel
    let order: WorkOrder
    @Environment(\.dismiss) private var dismiss

    @State private var itemName = ""
    @State private var quantity = 1
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Request details") {
                    LabeledContent("Work order", value: order.orderNumber)

                    TextField("Item name", text: $itemName)
                    Stepper("Quantity: \(quantity)", value: $quantity, in: 1...100)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }

                // Previous requests for this order
                Section("Previous requests") {
                    if vm.sparePartsRequests.isEmpty {
                        Text("No previous requests").foregroundStyle(.secondary).font(.caption)
                    }
                    ForEach(vm.sparePartsRequests) { req in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(req.itemName).font(.subheadline)
                                Text("Qty: \(req.quantity)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            StatusBadge(req.status, color: req.status == "PENDING" ? .orange : req.status == "APPROVED" ? .green : .red)
                        }
                    }
                }

                Section {
                    Button {
                        Task {
                            await vm.requestSparePart(workOrder: order, itemName: itemName, quantity: quantity, notes: notes.isEmpty ? nil : notes)
                            dismiss()
                        }
                    } label: {
                        Text("Submit request").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(itemName.isEmpty)
                }
            }
            .navigationTitle("Spare parts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .task {
                await vm.loadSparePartsRequests(workOrderId: order.id ?? "")
            }
            .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
        }
    }
}

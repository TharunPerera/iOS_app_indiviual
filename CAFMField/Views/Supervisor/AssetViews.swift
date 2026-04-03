


import SwiftUI
import CoreLocation

struct AssetListView: View {
    @ObservedObject var vm: SupervisorViewModel
    let contract: Contract

    var body: some View {
        List {
            if vm.assets.isEmpty {
                EmptyStateView(icon: "wrench.and.screwdriver", title: "No assets", subtitle: "Technicians will create assets on-site")
            }
            ForEach(vm.assets) { asset in
                NavigationLink {
                    SupervisorAssetDetailView(vm: vm, asset: asset)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(asset.name).font(.headline)
                            Spacer()
                            Text(asset.assetType)
                                .font(.caption.weight(.medium))
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(.blue.opacity(0.1), in: Capsule())
                                .foregroundStyle(.blue)
                        }
                        Text(asset.assetTag).font(.caption).foregroundStyle(.secondary)
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(.red)
                            Text(String(format: "%.4f, %.4f", asset.latitude, asset.longitude))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                            Spacer()
                            Text("By: \(asset.technicianName)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            if asset.boundaryCoordinates != nil {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.caption2)
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Assets")
        .task {
            await vm.loadAssets(contractId: contract.id)
        }
        .refreshable {
            await vm.loadAssets(contractId: contract.id)
        }
    }
}

struct SupervisorAssetDetailView: View {
    @ObservedObject var vm: SupervisorViewModel
    let asset: Asset
    @State private var showBoundaryEditor = false
    @State private var polygonPoints: [CLLocationCoordinate2D] = []
    @State private var existingBoundaryCoords: [CLLocationCoordinate2D] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        LabeledContent("Tag", value: asset.assetTag)
                        LabeledContent("Type", value: asset.assetType)
                        if let serial = asset.serialNumber { LabeledContent("Serial", value: serial) }
                        if let notes = asset.description { LabeledContent("Notes", value: notes) }
                        LabeledContent("Created by", value: asset.technicianName)
                        LabeledContent("Status", value: asset.status)
                    }
                } label: {
                    Label("Asset details", systemImage: "info.circle")
                }

                GroupBox {
                    AssetMapView(
                        coordinate: asset.coordinate,
                        polygonCoords: asset.polygonCoordinates,
                        title: asset.name
                    )
                    .frame(height: 250)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } label: {
                    Label("Location", systemImage: "map")
                }

                if let coords = asset.polygonCoordinates, !coords.isEmpty {
                    GroupBox {
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.green)
                            Text("Geofence boundary set (\(coords.count) points)")
                                .font(.subheadline)
                            Spacer()
                        }
                    }
                }

                Button {
                    if let existing = asset.polygonCoordinates {
                        existingBoundaryCoords = existing
                        polygonPoints = existing
                    } else {
                        existingBoundaryCoords = []
                        polygonPoints = []
                    }
                    showBoundaryEditor = true
                } label: {
                    Label(
                        asset.boundaryCoordinates == nil ? "Draw boundary" : "Edit boundary",
                        systemImage: "pencil.and.outline"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .navigationTitle(asset.name)
        .sheet(isPresented: $showBoundaryEditor) {
            NavigationStack {
                PolygonDrawingMapView(
                    assetCoordinate: asset.coordinate,
                    polygonPoints: $polygonPoints,
                    existingBoundary: existingBoundaryCoords.isEmpty ? nil : existingBoundaryCoords
                ) { coords in
                    let dictCoords = coords.map {
                        ["latitude": $0.latitude, "longitude": $0.longitude]
                    }
                    Task {
                        await vm.saveAssetBoundary(assetId: asset.id ?? "", coords: dictCoords)
                        showBoundaryEditor = false
                        await vm.loadAssets(contractId: asset.contractId)
                    }
                }
                .navigationTitle("Draw boundary")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showBoundaryEditor = false }
                    }
                }
            }
        }
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
    }
}

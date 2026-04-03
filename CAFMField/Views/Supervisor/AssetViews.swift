//
//import SwiftUI
//import CoreLocation
//
//struct AssetListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let contract: Contract
//
//    var body: some View {
//        List {
//            if vm.assets.isEmpty {
//                EmptyStateView(icon: "wrench.and.screwdriver", title: "No assets", subtitle: "Technicians will create assets on-site")
//            }
//            ForEach(vm.assets) { asset in
//                NavigationLink {
//                    SupervisorAssetDetailView(vm: vm, asset: asset)
//                } label: {
//                    VStack(alignment: .leading, spacing: 6) {
//                        HStack {
//                            Text(asset.assetName).font(.headline)
//                            Spacer()
//                            Text(asset.category)
//                                .font(.caption.weight(.medium))
//                                .padding(.horizontal, 8).padding(.vertical, 3)
//                                .background(.blue.opacity(0.1), in: Capsule())
//                                .foregroundStyle(.blue)
//                        }
//                        Text(asset.assetTag).font(.caption).foregroundStyle(.secondary)
//                        HStack(spacing: 4) {
//                            Image(systemName: "mappin.circle.fill")
//                                .foregroundStyle(.red)
//                            Text(String(format: "%.4f, %.4f", asset.latitude, asset.longitude))
//                                .font(.caption2)
//                                .foregroundStyle(.tertiary)
//                            Spacer()
//                            if asset.boundaryCoordinates != nil {
//                                Label("Boundary set", systemImage: "checkmark.seal.fill")
//                                    .font(.caption2)
//                                    .foregroundStyle(.green)
//                            }
//                        }
//                    }
//                    .padding(.vertical, 4)
//                }
//            }
//        }
//        .navigationTitle("Assets")
//        .task { await vm.loadAssets(contractId: contract.id) }
//        .refreshable { await vm.loadAssets(contractId: contract.id) }
//    }
//}
//
//struct SupervisorAssetDetailView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let asset: Asset
//    @State private var showBoundaryEditor = false
//    @State private var polygonPoints: [CLLocationCoordinate2D] = []
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 20) {
//                // Asset info
//                GroupBox {
//                    VStack(alignment: .leading, spacing: 10) {
//                        LabeledContent("Tag", value: asset.assetTag)
//                        LabeledContent("Category", value: asset.category)
//                        if let serial = asset.serialNumber { LabeledContent("Serial", value: serial) }
//                        if let notes = asset.notes { LabeledContent("Notes", value: notes) }
//                        LabeledContent("Status", value: asset.status)
//                    }
//                } label: {
//                    Label("Asset details", systemImage: "info.circle")
//                }
//
//                // Map preview
//                GroupBox {
//                    AssetMapView(
//                        coordinate: asset.coordinate,
//                        polygonCoords: asset.polygonCoordinates,
//                        title: asset.assetName
//                    )
//                    .frame(height: 250)
//                    .clipShape(RoundedRectangle(cornerRadius: 12))
//                } label: {
//                    Label("Location", systemImage: "map")
//                }
//
//                // Boundary status
//                if let coords = asset.polygonCoordinates, !coords.isEmpty {
//                    GroupBox {
//                        HStack {
//                            Image(systemName: "checkmark.seal.fill")
//                                .foregroundStyle(.green)
//                            Text("Geofence boundary set (\(coords.count) points)")
//                                .font(.subheadline)
//                            Spacer()
//                        }
//                    }
//                }
//
//                Button {
//                    polygonPoints = asset.polygonCoordinates ?? []
//                    showBoundaryEditor = true
//                } label: {
//                    Label(asset.boundaryCoordinates == nil ? "Draw boundary" : "Edit boundary", systemImage: "pencil.and.outline")
//                        .font(.headline)
//                        .frame(maxWidth: .infinity)
//                        .padding(.vertical, 14)
//                }
//                .buttonStyle(.borderedProminent)
//            }
//            .padding()
//        }
//        .navigationTitle(asset.assetName)
//        .sheet(isPresented: $showBoundaryEditor) {
//            NavigationStack {
//                PolygonDrawingMapView(
//                    assetCoordinate: asset.coordinate,
//                    polygonPoints: $polygonPoints
//                ) { coords in
//                    let dictCoords = coords.map { ["latitude": $0.latitude, "longitude": $0.longitude] }
//                    Task {
//                        await vm.saveAssetBoundary(assetId: asset.id ?? "", coords: dictCoords)
//                        showBoundaryEditor = false
//                    }
//                }
//                .navigationTitle("Draw boundary")
//                .navigationBarTitleDisplayMode(.inline)
//                .toolbar {
//                    ToolbarItem(placement: .cancellationAction) {
//                        Button("Cancel") { showBoundaryEditor = false }
//                    }
//                }
//            }
//        }
//        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
//    }
//}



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
                            Text(asset.assetName).font(.headline)
                            Spacer()
                            Text(asset.category)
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
                            if asset.boundaryCoordinates != nil {
                                Label("Boundary set", systemImage: "checkmark.seal.fill")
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
        .task { await vm.loadAssets(contractId: contract.id) }
        .refreshable { await vm.loadAssets(contractId: contract.id) }
    }
}

struct SupervisorAssetDetailView: View {
    @ObservedObject var vm: SupervisorViewModel
    let asset: Asset
    @State private var showBoundaryEditor = false
    @State private var polygonPoints: [CLLocationCoordinate2D] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Asset info card
                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        LabeledContent("Tag", value: asset.assetTag)
                        LabeledContent("Category", value: asset.category)
                        if let serial = asset.serialNumber { LabeledContent("Serial", value: serial) }
                        if let notes = asset.notes { LabeledContent("Notes", value: notes) }
                        LabeledContent("Status", value: asset.status)
                    }
                } label: {
                    Label("Asset details", systemImage: "info.circle")
                }

                // Map preview with existing boundary
                GroupBox {
                    AssetMapView(
                        coordinate: asset.coordinate,
                        polygonCoords: asset.polygonCoordinates,
                        title: asset.assetName
                    )
                    .frame(height: 250)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } label: {
                    Label("Location", systemImage: "map")
                }

                // Boundary status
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

                // Draw/Edit boundary button
                Button {
                    polygonPoints = asset.polygonCoordinates ?? []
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
        .navigationTitle(asset.assetName)
        .sheet(isPresented: $showBoundaryEditor) {
            NavigationStack {
                PolygonDrawingMapView(
                    assetCoordinate: asset.coordinate,
                    polygonPoints: $polygonPoints,
                    existingBoundary: asset.polygonCoordinates
                ) { coords in
                    let dictCoords = coords.map {
                        ["latitude": $0.latitude, "longitude": $0.longitude]
                    }
                    Task {
                        await vm.saveAssetBoundary(assetId: asset.id ?? "", coords: dictCoords)
                        showBoundaryEditor = false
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
    }
}

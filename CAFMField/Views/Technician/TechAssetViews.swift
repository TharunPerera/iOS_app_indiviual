//
//
//
//import SwiftUI
//import CoreLocation
//
//struct TechCreateAssetView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @StateObject private var locationService = LocationService.shared
//
//    @State private var name = ""
//    @State private var category = "Electrical"
//    @State private var serial = ""
//    @State private var notes = ""
//    @State private var selectedContractId = ""
//    @State private var createdAssetId: String?
//    @State private var showAssetDetail = false
//
//    var body: some View {
//        NavigationStack {
//            Form {
//                Section("Asset info") {
//                    TextField("Asset name", text: $name)
//                    Picker("Category", selection: $category) {
//                        // FIXED: Use AppConstants.assetCategories instead of Asset.categories
//                        ForEach(AppConstants.assetCategories, id: \.self) { Text($0) }
//                    }
//                    TextField("Serial number (optional)", text: $serial)
//                    TextField("Notes (optional)", text: $notes)
//                }
//
//                Section("Contract") {
//                    Picker("Contract", selection: $selectedContractId) {
//                        Text("Select...").tag("")
//                        ForEach(vm.contracts) { c in
//                            Text("\(c.contractName) — \(c.companyName)").tag(c.id ?? "")
//                        }
//                    }
//                }
//
//                // ═══════════════════════════════════════════════════════
//                // Location section with better fallback handling
//                // ═══════════════════════════════════════════════════════
//                Section("Location") {
//                    if let loc = locationService.currentLocation {
//                        HStack {
//                            Image(systemName: "mappin.circle.fill")
//                                .foregroundStyle(.red)
//                                .font(.title3)
//                            VStack(alignment: .leading, spacing: 2) {
//                                Text(String(format: "Lat: %.6f", loc.latitude))
//                                    .font(.caption.monospaced())
//                                Text(String(format: "Lng: %.6f", loc.longitude))
//                                    .font(.caption.monospaced())
//                            }
//                            Spacer()
//                            Image(systemName: "checkmark.circle.fill")
//                                .foregroundStyle(.green)
//                        }
//
//                        AssetMapView(coordinate: loc, title: "Current location")
//                            .frame(height: 180)
//                            .clipShape(RoundedRectangle(cornerRadius: 12))
//                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
//
//                        // Show warning if using fallback
//                        if let error = locationService.locationError {
//                            HStack(spacing: 8) {
//                                Image(systemName: "exclamationmark.triangle.fill")
//                                    .foregroundStyle(.orange)
//                                Text(error)
//                                    .font(.caption2)
//                                    .foregroundStyle(.orange)
//                            }
//                        }
//
//                    } else {
//                        HStack(spacing: 12) {
//                            ProgressView()
//                            VStack(alignment: .leading, spacing: 2) {
//                                Text("Getting location...")
//                                    .font(.subheadline)
//                                Text("If this takes too long, tap 'Use default location'")
//                                    .font(.caption2)
//                                    .foregroundStyle(.secondary)
//                            }
//                        }
//                    }
//
//                    HStack(spacing: 12) {
//                        Button {
//                            locationService.requestLocation()
//                        } label: {
//                            Label("Refresh GPS", systemImage: "location.fill")
//                        }
//
//                        Spacer()
//
//                        // Manual fallback button
//                        if locationService.currentLocation == nil {
//                            Button {
//                                // Force set Sri Lanka default
//                                locationService.currentLocation = LocationService.sriLankaDefault
//                            } label: {
//                                Label("Use default", systemImage: "mappin.and.ellipse")
//                                    .font(.caption)
//                            }
//                            .buttonStyle(.bordered)
//                            .controlSize(.small)
//                        }
//                    }
//                }
//
//                Section {
//                    Button {
//                        guard let loc = locationService.currentLocation,
//                              let contract = vm.contracts.first(where: { $0.id == selectedContractId }) else { return }
//                        Task {
//                            createdAssetId = await vm.createAsset(
//                                name: name, category: category,
//                                serial: serial.isEmpty ? nil : serial,
//                                notes: notes.isEmpty ? nil : notes,
//                                contractId: selectedContractId,
//                                contractName: contract.contractName,
//                                companyId: contract.companyId,
//                                companyName: contract.companyName,
//                                location: loc
//                            )
//                            if createdAssetId != nil {
//                                showAssetDetail = true
//                            }
//                        }
//                    } label: {
//                        Text("Create asset")
//                            .font(.headline)
//                            .frame(maxWidth: .infinity)
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .disabled(name.isEmpty || selectedContractId.isEmpty || locationService.currentLocation == nil)
//                }
//            }
//            .navigationTitle("Create asset")
//            .task {
//                await vm.loadContracts()
//                locationService.requestLocation()
//            }
//            .loadingOverlay(vm.isLoading)
//            .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
//            .sheet(isPresented: $showAssetDetail) {
//                if let id = createdAssetId {
//                    TechAssetDetailView(vm: vm, assetId: id)
//                }
//            }
//        }
//    }
//}
//
//// MARK: - Asset Detail with QR Code
//struct TechAssetDetailView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    let assetId: String
//    @State private var asset: Asset?
//    @State private var qrImage: UIImage?
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 20) {
//                    if let asset {
//                        GroupBox {
//                            VStack(alignment: .leading, spacing: 10) {
//                                // FIXED: asset.name instead of asset.assetName
//                                LabeledContent("Name", value: asset.name)
//                                LabeledContent("Tag", value: asset.assetTag)
//                                // FIXED: asset.assetType instead of asset.category
//                                LabeledContent("Category", value: asset.assetType)
//                                if let sn = asset.serialNumber { LabeledContent("Serial", value: sn) }
//                            }
//                        } label: { Label("Asset details", systemImage: "info.circle") }
//
//                        GroupBox {
//                            // FIXED: asset.name instead of asset.assetName
//                            AssetMapView(coordinate: asset.coordinate, title: asset.name)
//                                .frame(height: 200)
//                                .clipShape(RoundedRectangle(cornerRadius: 12))
//                        } label: { Label("Location", systemImage: "map") }
//
//                        // QR Code
//                        GroupBox {
//                            VStack(spacing: 16) {
//                                if let qr = qrImage {
//                                    Image(uiImage: qr)
//                                        .interpolation(.none)
//                                        .resizable()
//                                        .scaledToFit()
//                                        .frame(width: 200, height: 200)
//                                        .padding()
//                                        .background(.white, in: RoundedRectangle(cornerRadius: 12))
//
//                                    ShareLink(
//                                        item: Image(uiImage: qr),
//                                        preview: SharePreview("QR Code - \(asset.assetTag)", image: Image(uiImage: qr))
//                                    ) {
//                                        Label("Share QR code", systemImage: "square.and.arrow.up")
//                                            .frame(maxWidth: .infinity)
//                                    }
//                                    .buttonStyle(.bordered)
//                                } else {
//                                    Button {
//                                        qrImage = vm.generateQRCode(for: assetId)
//                                    } label: {
//                                        Label("Generate QR code", systemImage: "qrcode")
//                                            .font(.headline)
//                                            .frame(maxWidth: .infinity)
//                                            .padding(.vertical, 12)
//                                    }
//                                    .buttonStyle(.borderedProminent)
//                                }
//                            }
//                        } label: { Label("QR Code", systemImage: "qrcode") }
//
//                    } else {
//                        ProgressView("Loading asset...")
//                    }
//                }
//                .padding()
//            }
//            .navigationTitle("Asset detail")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
//            }
//            .task {
//                asset = try? await FirestoreService.shared.getAsset(id: assetId)
//                qrImage = vm.generateQRCode(for: assetId)
//            }
//        }
//    }
//}



import SwiftUI
import CoreLocation
import Photos

struct TechCreateAssetView: View {
    @ObservedObject var vm: TechnicianViewModel
    @StateObject private var locationService = LocationService.shared

    @State private var name = ""
    @State private var category = "Electrical"
    @State private var serial = ""
    @State private var notes = ""
    @State private var selectedContractId = ""
    @State private var createdAssetId: String?
    @State private var showAssetDetail = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Asset info") {
                    TextField("Asset name", text: $name)
                    Picker("Category", selection: $category) {
                        ForEach(AppConstants.assetCategories, id: \.self) { Text($0) }
                    }
                    TextField("Serial number (optional)", text: $serial)
                    TextField("Notes (optional)", text: $notes)
                }

                Section("Contract") {
                    Picker("Contract", selection: $selectedContractId) {
                        Text("Select...").tag("")
                        ForEach(vm.contracts) { c in
                            Text("\(c.contractName) — \(c.companyName)").tag(c.id ?? "")
                        }
                    }
                }

                Section("Location") {
                    if let loc = locationService.currentLocation {
                        HStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(.red)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(String(format: "Lat: %.6f", loc.latitude))
                                    .font(.caption.monospaced())
                                Text(String(format: "Lng: %.6f", loc.longitude))
                                    .font(.caption.monospaced())
                            }
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }

                        AssetMapView(coordinate: loc, title: "Current location")
                            .frame(height: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))

                        if let error = locationService.locationError {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.orange)
                                Text(error)
                                    .font(.caption2)
                                    .foregroundStyle(.orange)
                            }
                        }

                    } else {
                        HStack(spacing: 12) {
                            ProgressView()
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Getting location...")
                                    .font(.subheadline)
                                Text("If this takes too long, tap 'Use default location'")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    HStack(spacing: 12) {
                        Button {
                            locationService.requestLocation()
                        } label: {
                            Label("Refresh GPS", systemImage: "location.fill")
                        }

                        Spacer()

                        if locationService.currentLocation == nil {
                            Button {
                                locationService.currentLocation = LocationService.sriLankaDefault
                            } label: {
                                Label("Use default", systemImage: "mappin.and.ellipse")
                                    .font(.caption)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                }

                Section {
                    Button {
                        guard let loc = locationService.currentLocation,
                              let contract = vm.contracts.first(where: { $0.id == selectedContractId }) else { return }
                        Task {
                            createdAssetId = await vm.createAsset(
                                name: name, category: category,
                                serial: serial.isEmpty ? nil : serial,
                                notes: notes.isEmpty ? nil : notes,
                                contractId: selectedContractId,
                                contractName: contract.contractName,
                                companyId: contract.companyId,
                                companyName: contract.companyName,
                                location: loc
                            )
                            if createdAssetId != nil {
                                showAssetDetail = true
                            }
                        }
                    } label: {
                        Text("Create asset")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(name.isEmpty || selectedContractId.isEmpty || locationService.currentLocation == nil)
                }
            }
            .navigationTitle("Create asset")
            .task {
                await vm.loadContracts()
                locationService.requestLocation()
            }
            .loadingOverlay(vm.isLoading)
            .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
            .sheet(isPresented: $showAssetDetail) {
                if let id = createdAssetId {
                    TechAssetDetailView(vm: vm, assetId: id)
                }
            }
        }
    }
}

// MARK: - Asset Detail with QR Code
struct TechAssetDetailView: View {
    @ObservedObject var vm: TechnicianViewModel
    let assetId: String

    @State private var asset: Asset?
    @State private var qrImage: UIImage?
    @State private var qrSaveMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let asset {
                        // Asset Details
                        GroupBox {
                            VStack(alignment: .leading, spacing: 10) {
                                LabeledContent("Name", value: asset.name)
                                LabeledContent("Tag", value: asset.assetTag)
                                LabeledContent("Category", value: asset.assetType)
                                if let sn = asset.serialNumber {
                                    LabeledContent("Serial", value: sn)
                                }
                            }
                        } label: {
                            Label("Asset details", systemImage: "info.circle")
                        }

                        // Location Map
                        GroupBox {
                            AssetMapView(coordinate: asset.coordinate, title: asset.name)
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } label: {
                            Label("Location", systemImage: "map")
                        }

                        // QR Code
                        GroupBox {
                            VStack(spacing: 16) {
                                if let qr = qrImage {
                                    // QR Image display
                                    Image(uiImage: qr)
                                        .interpolation(.none)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 200, height: 200)
                                        .padding()
                                        .background(.white, in: RoundedRectangle(cornerRadius: 12))

                                    // Save to Photos button
                                    Button {
                                        saveQRCodeToPhotos(qr)
                                    } label: {
                                        Label("Save to Photos", systemImage: "square.and.arrow.down")
                                            .font(.headline)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                    }
                                    .buttonStyle(.borderedProminent)

                                    // Share button
                                    ShareLink(
                                        item: Image(uiImage: qr),
                                        preview: SharePreview(
                                            "QR Code - \(asset.assetTag)",
                                            image: Image(uiImage: qr)
                                        )
                                    ) {
                                        Label("Share QR code", systemImage: "square.and.arrow.up")
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                    }
                                    .buttonStyle(.bordered)

                                    // Save feedback message
                                    if let msg = qrSaveMessage {
                                        HStack(spacing: 6) {
                                            Image(systemName: msg.contains("✅") ? "checkmark.circle.fill" : "xmark.circle.fill")
                                                .foregroundStyle(msg.contains("✅") ? .green : .red)
                                            Text(msg)
                                                .font(.caption)
                                                .foregroundStyle(msg.contains("✅") ? .green : .red)
                                        }
                                        .padding(.top, 4)
                                    }

                                } else {
                                    Button {
                                        qrImage = vm.generateQRCode(for: assetId)
                                    } label: {
                                        Label("Generate QR code", systemImage: "qrcode")
                                            .font(.headline)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                    }
                                    .buttonStyle(.borderedProminent)
                                }
                            }
                        } label: {
                            Label("QR Code", systemImage: "qrcode")
                        }

                    } else {
                        ProgressView("Loading asset...")
                    }
                }
                .padding()
            }
            .navigationTitle("Asset detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                asset = try? await FirestoreService.shared.getAsset(id: assetId)
                qrImage = vm.generateQRCode(for: assetId)
            }
        }
    }

    // MARK: - Save QR Code to Photos
    private func saveQRCodeToPhotos(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                    qrSaveMessage = "✅ QR code saved to Photos"
                case .denied, .restricted:
                    qrSaveMessage = "❌ Allow photo access in Settings to save"
                case .notDetermined:
                    qrSaveMessage = "❌ Photo permission not granted"
                @unknown default:
                    qrSaveMessage = "❌ Could not save QR code"
                }
            }
        }
    }
}

//
//import Foundation
//import SwiftUI
//
//enum AppConstants {
//    static let appName = "CAFM Field"
//    static let appVersion = "1.0.0"
//
//    // Cloudinary - REPLACE with your actual values
//    static let cloudinaryCloudName = "YOUR_CLOUD_NAME"
//    static let cloudinaryUploadPreset = "cafm_unsigned"
//
//    // Default services list for contracts
//    static let availableServices = [
//        "Electrical Systems",
//        "Plumbing Systems",
//        "HVAC & Mechanical",
//        "Civil & Masonry",
//        "Carpentry & Joinery",
//        "Elevator Maintenance",
//        "Roofing Systems",
//        "Building Automation",
//        "Lighting Systems"
//    ]
//
//    // Asset categories
//    static let assetCategories = [
//        "Electrical", "Plumbing", "HVAC", "Civil",
//        "Carpentry", "Elevator", "Roofing", "Automation", "Lighting"
//    ]
//
//    // Technician specializations
//    static let specializations = [
//        "Electrical", "Plumbing", "HVAC", "Civil",
//        "Carpentry", "Elevator", "General"
//    ]
//
//    // Simulator test coordinates (Dubai)
//    static let defaultLatitude = 25.2048
//    static let defaultLongitude = 55.2708
//}
//
//// MARK: - App Color Theme (iOS system colors)
//extension Color {
//    static let appPrimary = Color.blue
//    static let appSecondary = Color(.systemGray5)
//    static let appAccent = Color.blue
//    static let appDestructive = Color.red
//    static let appSuccess = Color.green
//    static let appWarning = Color.orange
//
//    static func priorityColor(_ priority: RequestPriority) -> Color {
//        switch priority {
//        case .EMERGENCY: return .red
//        case .URGENT: return .orange
//        case .NORMAL: return .green
//        }
//    }
//
//    static func statusColor(_ status: OrderStatus) -> Color {
//        switch status {
//        case .ASSIGNED: return .blue
//        case .IN_PROGRESS: return .orange
//        case .ON_HOLD: return .purple
//        case .COMPLETED: return .green
//        case .CANCELLED: return .red
//        }
//    }
//
//    static func requestStatusColor(_ status: RequestStatus) -> Color {
//        switch status {
//        case .PENDING: return .orange
//        case .APPROVED: return .green
//        case .REJECTED: return .red
//        }
//    }
//}

import Foundation
import SwiftUI

enum AppConstants {
    static let appName = "CAFM Field"
    static let appVersion = "1.0.0"

    // Cloudinary - REPLACE with your actual values
    static let cloudinaryCloudName = "dlmcagkpd"
    static let cloudinaryUploadPreset = "cafm_unsigned"

    // Default services list for contracts
    static let availableServices = [
        "Electrical Systems",
        "Plumbing Systems",
        "HVAC & Mechanical",
        "Civil & Masonry",
        "Carpentry & Joinery",
        "Elevator Maintenance",
        "Roofing Systems",
        "Building Automation",
        "Lighting Systems"
    ]

    // Asset categories
    static let assetCategories = [
        "Electrical", "Plumbing", "HVAC", "Civil",
        "Carpentry", "Elevator", "Roofing", "Automation", "Lighting"
    ]

    // Technician specializations
    static let specializations = [
        "Electrical", "Plumbing", "HVAC", "Civil",
        "Carpentry", "Elevator", "General"
    ]

    // ═══════════════════════════════════════════════════════
    // FIX #3: Sri Lanka default coordinates
    // ═══════════════════════════════════════════════════════
    static let defaultLatitude = 6.9271    // Colombo, Sri Lanka
    static let defaultLongitude = 79.8612
}

// MARK: - App Color Theme (iOS system colors)
extension Color {
    static let appPrimary = Color.blue
    static let appSecondary = Color(.systemGray5)
    static let appAccent = Color.blue
    static let appDestructive = Color.red
    static let appSuccess = Color.green
    static let appWarning = Color.orange

    static func priorityColor(_ priority: RequestPriority) -> Color {
        switch priority {
        case .EMERGENCY: return .red
        case .URGENT: return .orange
        case .NORMAL: return .green
        }
    }

    static func statusColor(_ status: OrderStatus) -> Color {
        switch status {
        case .ASSIGNED: return .blue
        case .IN_PROGRESS: return .orange
        case .ON_HOLD: return .purple
        case .COMPLETED: return .green
        case .CANCELLED: return .red
        }
    }

    static func requestStatusColor(_ status: RequestStatus) -> Color {
        switch status {
        case .PENDING: return .orange
        case .APPROVED: return .green
        case .REJECTED: return .red
        }
    }
}

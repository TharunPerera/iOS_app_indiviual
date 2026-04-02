//
//import Foundation
//import FirebaseFirestore
//
//enum UserRole: String, Codable, CaseIterable {
//    case supervisor
//    case technician
//    case tenant
//}
//
//struct AppUser: Identifiable, Codable {
//    @DocumentID var id: String?
//    var email: String
//    var firstName: String
//    var lastName: String
//    var phone: String
//    var role: UserRole
//    var specialization: String?
//    var companyId: String?
//    var contractId: String?
//    var isAvailable: Bool
//    var fcmToken: String?
//    var isActive: Bool
//    @ServerTimestamp var createdAt: Timestamp?
//
//    var fullName: String { "\(firstName) \(lastName)" }
//
//    enum CodingKeys: String, CodingKey {
//        case id, email, firstName, lastName, phone, role
//        case specialization, companyId, contractId, isAvailable
//        case fcmToken, isActive, createdAt
//    }
//}


import Foundation
import FirebaseFirestore

enum UserRole: String, Codable, CaseIterable {
    case supervisor
    case technician
    case tenant
}

struct AppUser: Identifiable, Codable {
    @DocumentID var id: String?
    var email: String
    var firstName: String
    var lastName: String
    var phone: String
    var role: UserRole
    var specialization: String?
    var companyId: String?
    var contractId: String?
    var isAvailable: Bool
    var fcmToken: String?
    var isActive: Bool
    var createdAt: Timestamp?

    var fullName: String { "\(firstName) \(lastName)" }

    enum CodingKeys: String, CodingKey {
        case id, email, firstName, lastName, phone, role
        case specialization, companyId, contractId, isAvailable
        case fcmToken, isActive, createdAt
    }

    // Custom decoder that handles missing optional fields gracefully
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        _id = try container.decode(DocumentID<String>.self, forKey: .id)
        email = try container.decode(String.self, forKey: .email)
        firstName = try container.decode(String.self, forKey: .firstName)
        lastName = try container.decode(String.self, forKey: .lastName)
        phone = try container.decode(String.self, forKey: .phone)
        role = try container.decode(UserRole.self, forKey: .role)
        specialization = try container.decodeIfPresent(String.self, forKey: .specialization)
        companyId = try container.decodeIfPresent(String.self, forKey: .companyId)
        contractId = try container.decodeIfPresent(String.self, forKey: .contractId)
        isAvailable = try container.decodeIfPresent(Bool.self, forKey: .isAvailable) ?? true
        fcmToken = try container.decodeIfPresent(String.self, forKey: .fcmToken)
        isActive = try container.decodeIfPresent(Bool.self, forKey: .isActive) ?? true
        createdAt = try container.decodeIfPresent(Timestamp.self, forKey: .createdAt)
    }

    // Standard init for creating users in code
    init(email: String, firstName: String, lastName: String, phone: String,
         role: UserRole, specialization: String? = nil, companyId: String? = nil,
         contractId: String? = nil, isAvailable: Bool = true, isActive: Bool = true) {
        self.email = email
        self.firstName = firstName
        self.lastName = lastName
        self.phone = phone
        self.role = role
        self.specialization = specialization
        self.companyId = companyId
        self.contractId = contractId
        self.isAvailable = isAvailable
        self.isActive = isActive
    }
}

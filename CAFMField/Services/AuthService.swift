
import Foundation
import FirebaseAuth

class AuthService {
    static let shared = AuthService()
    private init() {}

    var currentUID: String? { Auth.auth().currentUser?.uid }

    func signIn(email: String, password: String) async throws -> String {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        return result.user.uid
    }

    func createUser(email: String, password: String) async throws -> String {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        return result.user.uid
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }

    func listenToAuthChanges(completion: @escaping (String?) -> Void) {
        Auth.auth().addStateDidChangeListener { _, user in
            completion(user?.uid)
        }
    }
}

//////
//////import Foundation
//////import FirebaseAuth
//////import SwiftUI
//////import Combine
//////
//////@MainActor
//////class AuthViewModel: ObservableObject {
//////    @Published var currentUser: AppUser?
//////    @Published var isLoading = true
//////    @Published var errorMessage: String?
//////    @Published var showError = false
//////
//////    // Stored credentials for Face ID re-login
//////    @AppStorage("savedEmail") private var savedEmail = ""
//////    @AppStorage("hasSavedCredentials") private var hasSavedCredentials = false
//////    private var savedPassword: String? {
//////        get { KeychainHelper.get(key: "cafm_password") }
//////        set { if let v = newValue { KeychainHelper.save(key: "cafm_password", value: v) } }
//////    }
//////
//////    init() {
//////        AuthService.shared.listenToAuthChanges { [weak self] uid in
//////            Task { await self?.handleAuthChange(uid: uid) }
//////        }
//////    }
//////
//////    private func handleAuthChange(uid: String?) async {
//////        guard let uid else {
//////            currentUser = nil
//////            isLoading = false
//////            return
//////        }
//////        do {
//////            currentUser = try await FirestoreService.shared.getUser(uid: uid)
//////        } catch {
//////            currentUser = nil
//////        }
//////        isLoading = false
//////    }
//////
//////    func signIn(email: String, password: String) async {
//////        isLoading = true
//////        errorMessage = nil
//////        do {
//////            let uid = try await AuthService.shared.signIn(email: email, password: password)
//////            currentUser = try await FirestoreService.shared.getUser(uid: uid)
//////            savedEmail = email
//////            savedPassword = password
//////            hasSavedCredentials = true
//////        } catch {
//////            setError(error.localizedDescription)
//////        }
//////        isLoading = false
//////    }
//////
//////    func signInWithBiometrics() async {
//////        guard hasSavedCredentials, let password = savedPassword, !savedEmail.isEmpty else {
//////            setError("No saved credentials. Please sign in with email first.")
//////            return
//////        }
//////        let success = await BiometricService.shared.authenticate()
//////        if success {
//////            await signIn(email: savedEmail, password: password)
//////        } else {
//////            setError("Biometric authentication failed.")
//////        }
//////    }
//////
//////    func signOut() {
//////        do {
//////            try AuthService.shared.signOut()
//////            currentUser = nil
//////        } catch {
//////            setError(error.localizedDescription)
//////        }
//////    }
//////
//////    var canUseBiometrics: Bool {
//////        hasSavedCredentials && BiometricService.shared.biometricType != .none
//////    }
//////
//////    private func setError(_ message: String) {
//////        errorMessage = message
//////        showError = true
//////    }
//////}
//////
//////// MARK: - Simple Keychain Helper
//////struct KeychainHelper {
//////    static func save(key: String, value: String) {
//////        let data = value.data(using: .utf8)!
//////        let query: [String: Any] = [
//////            kSecClass as String: kSecClassGenericPassword,
//////            kSecAttrAccount as String: key
//////        ]
//////        SecItemDelete(query as CFDictionary)
//////        var newItem = query
//////        newItem[kSecValueData as String] = data
//////        SecItemAdd(newItem as CFDictionary, nil)
//////    }
//////
//////    static func get(key: String) -> String? {
//////        let query: [String: Any] = [
//////            kSecClass as String: kSecClassGenericPassword,
//////            kSecAttrAccount as String: key,
//////            kSecReturnData as String: true,
//////            kSecMatchLimit as String: kSecMatchLimitOne
//////        ]
//////        var result: AnyObject?
//////        SecItemCopyMatching(query as CFDictionary, &result)
//////        guard let data = result as? Data else { return nil }
//////        return String(data: data, encoding: .utf8)
//////    }
//////}
////
////// AuthViewModel.swift - FIXED VERSION
////import Foundation
////import FirebaseAuth
////import SwiftUI
////import Combine
////
////@MainActor
////class AuthViewModel: ObservableObject {
////    @Published var currentUser: AppUser?
////    @Published var isLoading = true
////    @Published var errorMessage: String?
////    @Published var showError = false
////    
////    // Stored credentials for Face ID re-login
////    @AppStorage("savedEmail") private var savedEmail = ""
////    @AppStorage("hasSavedCredentials") private var hasSavedCredentials = false
////    
////    private var savedPassword: String? {
////        get { KeychainHelper.get(key: "cafm_password") }
////        set { if let v = newValue { KeychainHelper.save(key: "cafm_password", value: v) } }
////    }
////    
////    private var authStateListener: AuthStateDidChangeListenerHandle?
////    
////    init() {
////        // Set up auth state listener
////        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
////            Task { @MainActor in
////                await self?.handleAuthChange(uid: user?.uid)
////            }
////        }
////    }
////    
////    deinit {
////        if let listener = authStateListener {
////            Auth.auth().removeStateDidChangeListener(listener)
////        }
////    }
////    
////    private func handleAuthChange(uid: String?) async {
////        guard let uid else {
////            // User is signed out
////            currentUser = nil
////            isLoading = false
////            return
////        }
////        
////        do {
////            // Try to get the user document
////            let user = try await FirestoreService.shared.getUser(uid: uid)
////            if let user = user {
////                self.currentUser = user
////                print("✅ User loaded: \(user.email) with role: \(user.role)")
////            } else {
////                print("⚠️ User document not found for UID: \(uid)")
////                self.currentUser = nil
////            }
////        } catch {
////            print("❌ Error loading user: \(error.localizedDescription)")
////            self.currentUser = nil
////            self.errorMessage = "Failed to load user data"
////            self.showError = true
////        }
////        
////        isLoading = false
////    }
////    
////    func signIn(email: String, password: String) async {
////        isLoading = true
////        errorMessage = nil
////        
////        do {
////            let uid = try await AuthService.shared.signIn(email: email, password: password)
////            
////            // Wait a moment for the auth state to update
////            try await Task.sleep(nanoseconds: 500_000_000)
////            
////            // Get user document
////            let user = try await FirestoreService.shared.getUser(uid: uid)
////            
////            if let user = user {
////                self.currentUser = user
////                savedEmail = email
////                savedPassword = password
////                hasSavedCredentials = true
////                print("✅ Sign in successful: \(user.email)")
////            } else {
////                // User document doesn't exist - sign out
////                try? AuthService.shared.signOut()
////                setError("User account exists but no profile found. Please contact administrator.")
////            }
////        } catch {
////            setError(error.localizedDescription)
////        }
////        
////        isLoading = false
////    }
////    
////    func signInWithBiometrics() async {
////        guard hasSavedCredentials, let password = savedPassword, !savedEmail.isEmpty else {
////            setError("No saved credentials. Please sign in with email first.")
////            return
////        }
////        
////        let success = await BiometricService.shared.authenticate()
////        if success {
////            await signIn(email: savedEmail, password: password)
////        } else {
////            setError("Biometric authentication failed.")
////        }
////    }
////    
////    func signOut() {
////        do {
////            try AuthService.shared.signOut()
////            currentUser = nil
////            savedEmail = ""
////            savedPassword = nil
////            hasSavedCredentials = false
////        } catch {
////            setError(error.localizedDescription)
////        }
////    }
////    
////    var canUseBiometrics: Bool {
////        hasSavedCredentials && BiometricService.shared.biometricType != .none
////    }
////    
////    private func setError(_ message: String) {
////        errorMessage = message
////        showError = true
////        print("❌ Auth error: \(message)")
////    }
////}
////
////// MARK: - Simple Keychain Helper
////struct KeychainHelper {
////    static func save(key: String, value: String) {
////        let data = value.data(using: .utf8)!
////        let query: [String: Any] = [
////            kSecClass as String: kSecClassGenericPassword,
////            kSecAttrAccount as String: key
////        ]
////        SecItemDelete(query as CFDictionary)
////        var newItem = query
////        newItem[kSecValueData as String] = data
////        SecItemAdd(newItem as CFDictionary, nil)
////    }
////    
////    static func get(key: String) -> String? {
////        let query: [String: Any] = [
////            kSecClass as String: kSecClassGenericPassword,
////            kSecAttrAccount as String: key,
////            kSecReturnData as String: true,
////            kSecMatchLimit as String: kSecMatchLimitOne
////        ]
////        var result: AnyObject?
////        SecItemCopyMatching(query as CFDictionary, &result)
////        guard let data = result as? Data else { return nil }
////        return String(data: data, encoding: .utf8)
////    }
////}
//
//import Foundation
//import FirebaseAuth
//import SwiftUI
//import Combine
//
//@MainActor
//class AuthViewModel: ObservableObject {
//    @Published var currentUser: AppUser?
//    @Published var isLoading = true
//    @Published var errorMessage: String?
//    @Published var showError = false
//    
//    @AppStorage("savedEmail") private var savedEmail = ""
//    @AppStorage("hasSavedCredentials") private var hasSavedCredentials = false
//    
//    private var savedPassword: String? {
//        get { KeychainHelper.get(key: "cafm_password") }
//        set { if let v = newValue { KeychainHelper.save(key: "cafm_password", value: v) } }
//    }
//    
//    private var authStateListener: AuthStateDidChangeListenerHandle?
//    private var isSigningIn = false  // Prevents listener interference
//    
//    init() {
//        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
//            Task { @MainActor in
//                guard let self = self else { return }
//                // Skip if signIn() is actively running
//                if self.isSigningIn { return }
//                await self.handleAuthChange(uid: user?.uid)
//            }
//        }
//    }
//    
//    deinit {
//        if let listener = authStateListener {
//            Auth.auth().removeStateDidChangeListener(listener)
//        }
//    }
//    
//    private func handleAuthChange(uid: String?) async {
//        guard let uid else {
//            currentUser = nil
//            isLoading = false
//            return
//        }
//        do {
//            let user = try await FirestoreService.shared.getUser(uid: uid)
//            currentUser = user
//        } catch {
//            print("❌ handleAuthChange error: \(error)")
//            currentUser = nil
//        }
//        isLoading = false
//    }
//    
//    func signIn(email: String, password: String) async {
//        isLoading = true
//        isSigningIn = true  // Block the listener
//        errorMessage = nil
//        
//        do {
//            let uid = try await AuthService.shared.signIn(email: email, password: password)
//            
//            // Directly fetch user - no delay needed
//            let user = try await FirestoreService.shared.getUser(uid: uid)
//            
//            if let user = user {
//                self.currentUser = user
//                savedEmail = email
//                savedPassword = password
//                hasSavedCredentials = true
//                print("✅ Sign in successful: \(user.email) role: \(user.role)")
//            } else {
//                try? AuthService.shared.signOut()
//                setError("User profile not found. Check Xcode console for decode errors.")
//            }
//        } catch {
//            setError(error.localizedDescription)
//        }
//        
//        isSigningIn = false  // Re-enable the listener
//        isLoading = false
//    }
//    
//    func signInWithBiometrics() async {
//        guard hasSavedCredentials, let password = savedPassword, !savedEmail.isEmpty else {
//            setError("No saved credentials. Please sign in with email first.")
//            return
//        }
//        let success = await BiometricService.shared.authenticate()
//        if success {
//            await signIn(email: savedEmail, password: password)
//        } else {
//            setError("Biometric authentication failed.")
//        }
//    }
//    
//    func signOut() {
//        do {
//            try AuthService.shared.signOut()
//            currentUser = nil
//        } catch {
//            setError(error.localizedDescription)
//        }
//    }
//    
//    var canUseBiometrics: Bool {
//        hasSavedCredentials && BiometricService.shared.biometricType != .none
//    }
//    
//    private func setError(_ message: String) {
//        errorMessage = message
//        showError = true
//        print("❌ Auth error: \(message)")
//    }
//}
//
//// MARK: - Simple Keychain Helper
//struct KeychainHelper {
//    static func save(key: String, value: String) {
//        let data = value.data(using: .utf8)!
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key
//        ]
//        SecItemDelete(query as CFDictionary)
//        var newItem = query
//        newItem[kSecValueData as String] = data
//        SecItemAdd(newItem as CFDictionary, nil)
//    }
//    
//    static func get(key: String) -> String? {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key,
//            kSecReturnData as String: true,
//            kSecMatchLimit as String: kSecMatchLimitOne
//        ]
//        var result: AnyObject?
//        SecItemCopyMatching(query as CFDictionary, &result)
//        guard let data = result as? Data else { return nil }
//        return String(data: data, encoding: .utf8)
//    }
//}



import Foundation
import FirebaseAuth
import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var currentUser: AppUser?
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var showError = false
    
    // Static flag so SupervisorViewModel can block the listener during user creation
    static var isCreatingUser = false
    
    @AppStorage("savedEmail") private var savedEmail = ""
    @AppStorage("hasSavedCredentials") private var hasSavedCredentials = false
    
    private var savedPassword: String? {
        get { KeychainHelper.get(key: "cafm_password") }
        set { if let v = newValue { KeychainHelper.save(key: "cafm_password", value: v) } }
    }
    
    private var authStateListener: AuthStateDidChangeListenerHandle?
    private var isSigningIn = false
    
    init() {
        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                guard let self = self else { return }
                // Skip if signIn() or createUser is actively running
                if self.isSigningIn || AuthViewModel.isCreatingUser { return }
                await self.handleAuthChange(uid: user?.uid)
            }
        }
    }
    
    deinit {
        if let listener = authStateListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }
    
    private func handleAuthChange(uid: String?) async {
        guard let uid else {
            currentUser = nil
            isLoading = false
            return
        }
        do {
            let user = try await FirestoreService.shared.getUser(uid: uid)
            if let user = user {
                currentUser = user
                print("✅ Auth state: user loaded \(user.email) role: \(user.role)")
            } else {
                print("⚠️ Auth state: no user document for UID: \(uid)")
                currentUser = nil
            }
        } catch {
            print("❌ handleAuthChange error: \(error)")
            currentUser = nil
        }
        isLoading = false
    }
    
    func signIn(email: String, password: String) async {
        isLoading = true
        isSigningIn = true
        errorMessage = nil
        
        do {
            let uid = try await AuthService.shared.signIn(email: email, password: password)
            print("✅ Firebase Auth sign in OK, UID: \(uid)")
            
            let user = try await FirestoreService.shared.getUser(uid: uid)
            
            if let user = user {
                self.currentUser = user
                savedEmail = email
                savedPassword = password
                hasSavedCredentials = true
                print("✅ Sign in successful: \(user.email) role: \(user.role)")
            } else {
                try? AuthService.shared.signOut()
                setError("User profile not found. Check Xcode console for decode errors.")
            }
        } catch {
            setError(error.localizedDescription)
        }
        
        isSigningIn = false
        isLoading = false
    }
    
    func signInWithBiometrics() async {
        guard hasSavedCredentials, let password = savedPassword, !savedEmail.isEmpty else {
            setError("No saved credentials. Please sign in with email first.")
            return
        }
        let success = await BiometricService.shared.authenticate()
        if success {
            await signIn(email: savedEmail, password: password)
        } else {
            setError("Biometric authentication failed.")
        }
    }
    
    func signOut() {
        do {
            try AuthService.shared.signOut()
            currentUser = nil
        } catch {
            setError(error.localizedDescription)
        }
    }
    
    var canUseBiometrics: Bool {
        hasSavedCredentials && BiometricService.shared.biometricType != .none
    }
    
    private func setError(_ message: String) {
        errorMessage = message
        showError = true
        print("❌ Auth error: \(message)")
    }
}

// MARK: - Simple Keychain Helper
struct KeychainHelper {
    static func save(key: String, value: String) {
        let data = value.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
        var newItem = query
        newItem[kSecValueData as String] = data
        SecItemAdd(newItem as CFDictionary, nil)
    }
    
    static func get(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

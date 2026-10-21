import Foundation
import Security
import os

// Minimal Keychain wrapper for app secrets.
// SPEC.md section 3: kSecAttrAccessibleWhenUnlockedThisDeviceOnly.
// SPEC.md P8: deleteAll wipes every item in the app's Keychain space.

private let logger = Logger(subsystem: "app.settle", category: "keychain")

enum KeychainStore {

    static let service = "app.settle.keychain"

    static func set(_ data: Data, for key: String) throws {
        // Delete first to avoid duplication
        delete(key: key)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            logger.error("Keychain set failed: \(status)")
            throw KeychainError.unhandledError(status: status)
        }
    }

    static func get(key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)
    }

    /// P8: delete all Keychain items for this app.
    static func deleteAll() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
        ]
        let status = SecItemDelete(query as CFDictionary)
        logger.info("Keychain deleteAll: \(status == errSecSuccess || status == errSecItemNotFound ? "ok" : "status \(status)")")
    }

    enum KeychainError: Error {
        case unhandledError(status: OSStatus)
    }
}

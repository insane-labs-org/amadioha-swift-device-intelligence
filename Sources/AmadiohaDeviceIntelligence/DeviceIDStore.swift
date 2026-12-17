import Foundation
import Security
import CryptoKit

/// Persists a stable install UUID in the Keychain and returns a hashed device_id.
enum DeviceIDStore {
    private static let service = "io.amadioha.device-intelligence"
    private static let account = "install_device_uuid"
    private static let saltPrefix = "amadioha.device.v1"

    static func hashedDeviceId() -> String {
        let raw = loadOrCreateInstallUUID()
        return sha256Hex("\(saltPrefix):\(raw)")
    }

    private static func loadOrCreateInstallUUID() -> String {
        if let existing = readKeychain(), !existing.isEmpty {
            return existing
        }
        let created = UUID().uuidString
        writeKeychain(created)
        return created
    }

    private static func readKeychain() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private static func writeKeychain(_ value: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(query as CFDictionary)
        var add = query
        add[kSecValueData as String] = data
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(add as CFDictionary, nil)
    }

    private static func sha256Hex(_ string: String) -> String {
        let digest = SHA256.hash(data: Data(string.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}

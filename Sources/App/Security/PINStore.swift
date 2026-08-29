import CryptoKit
import Foundation
import Security

enum PINError: Error {
    case keychainFailure(OSStatus)
}

/// Parent PIN, stored as a salted SHA-256 hash in a service-scoped Keychain
/// item. Deliberately not device biometrics — the enrolled Face ID/Touch ID
/// on a child's iPad may be the child (spec §13).
///
/// V1 note: no Keychain access group, because only the main app ever reads
/// the PIN. A future shield-side PIN entry would require migrating this item
/// into a shared Keychain access group.
struct PINStore {
    private static let service = "com.kidkontrol.screensessions"
    private static let account = "parent-pin"

    private struct StoredPIN: Codable {
        let salt: Data
        let hash: Data
    }

    var isSet: Bool {
        Self.readPayload() != nil
    }

    func set(pin: String) throws {
        var saltBytes = [UInt8](repeating: 0, count: 16)
        let status = SecRandomCopyBytes(kSecRandomDefault, saltBytes.count, &saltBytes)
        guard status == errSecSuccess else { throw PINError.keychainFailure(status) }

        let salt = Data(saltBytes)
        let stored = StoredPIN(salt: salt, hash: Self.hash(pin: pin, salt: salt))
        let payload = try JSONEncoder().encode(stored)
        try Self.writePayload(payload)
    }

    func verify(pin: String) -> Bool {
        guard let payload = Self.readPayload(),
              let stored = try? JSONDecoder().decode(StoredPIN.self, from: payload) else {
            return false
        }
        return Self.hash(pin: pin, salt: stored.salt) == stored.hash
    }

    func clear() {
        SecItemDelete(Self.baseQuery() as CFDictionary)
    }

    // MARK: - Internals

    private static func hash(pin: String, salt: Data) -> Data {
        var input = salt
        input.append(Data(pin.utf8))
        return Data(SHA256.hash(data: input))
    }

    private static func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }

    private static func readPayload() -> Data? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    private static func writePayload(_ payload: Data) throws {
        SecItemDelete(baseQuery() as CFDictionary)

        var attributes = baseQuery()
        attributes[kSecValueData as String] = payload
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else { throw PINError.keychainFailure(status) }
    }
}
